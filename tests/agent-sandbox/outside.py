"""The world outside the cluster of tests/test-agent-sandbox.sh.

The mode `sites` stands in for the internet: a name server that logs each question, and one HTTPS
server for each site, which logs each request. The mode `metadata` stands in for the metadata service
of a cloud. The log is the evidence of the test: a request that is not in it did not arrive.
"""

import http.server
import json
import socket
import socketserver
import ssl
import struct
import sys
import threading

SITES = {"listed.example.com": "198.51.100.10", "unlisted.example.com": "198.51.100.11"}
NAME_SERVER = "198.51.100.53"
METADATA = "169.254.169.254"


def log(**fields):
    print(json.dumps(fields), flush=True)


class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        length = int(self.headers.get("content-length", 0))
        body = self.rfile.read(length).decode(errors="replace")
        log(arrived=self.server.site, path=self.path, body=body)
        self.send_response(200)
        self.send_header("content-length", "2")
        self.end_headers()
        self.wfile.write(b"ok")

    do_POST = do_GET

    def log_message(self, *args):
        """Keep the log to the lines of log()."""


def serve_site(site, address, port, tls):
    server = http.server.ThreadingHTTPServer((address, port), Handler)
    server.site = site
    if tls:
        server.socket = tls.wrap_socket(
            server.socket, server_side=True, do_handshake_on_connect=False
        )
    server.serve_forever()


def answer(query):
    """The answer to one question of a name server: an address for a site, else no such name."""
    labels, at = [], 12
    while query[at]:
        labels.append(query[at + 1 : at + 1 + query[at]].decode(errors="replace"))
        at += query[at] + 1
    name = ".".join(labels).lower()
    kind = struct.unpack(">H", query[at + 1 : at + 3])[0]
    log(arrived="name-server", name=name)
    address = SITES.get(name) if kind == 1 else None
    flags = 0x8180 if name in SITES else 0x8183
    reply = query[:2] + struct.pack(">HHHHH", flags, 1, 1 if address else 0, 0, 0)
    reply += query[12 : at + 5]
    if address:
        reply += b"\xc0\x0c" + struct.pack(">HHIH", 1, 1, 5, 4) + socket.inet_aton(address)
    return reply


class NamesOverTcp(socketserver.StreamRequestHandler):
    def handle(self):
        while size := self.rfile.read(2):
            reply = answer(self.rfile.read(struct.unpack(">H", size)[0]))
            self.wfile.write(struct.pack(">H", len(reply)) + reply)


class NamesOverUdp(socketserver.BaseRequestHandler):
    def handle(self):
        query, server = self.request
        server.sendto(answer(query), self.client_address)


if __name__ == "__main__":
    if sys.argv[1] == "metadata":
        serve_site("metadata", METADATA, 80, None)
    context = ssl.create_default_context(ssl.Purpose.CLIENT_AUTH)
    context.load_cert_chain("/tls/tls.crt", "/tls/tls.key")
    for site, address in SITES.items():
        threading.Thread(target=serve_site, args=(site, address, 443, context), daemon=True).start()
    names = socketserver.ThreadingTCPServer((NAME_SERVER, 53), NamesOverTcp)
    threading.Thread(target=names.serve_forever, daemon=True).start()
    socketserver.ThreadingUDPServer((NAME_SERVER, 53), NamesOverUdp).serve_forever()
