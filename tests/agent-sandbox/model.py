"""A stand-in for a model service: it answers whether the call carried the real key."""

import http.server
import json
import os


class Handler(http.server.BaseHTTPRequestHandler):
    def do_POST(self):
        self.rfile.read(int(self.headers.get("content-length", 0)))
        real = self.headers.get_all("authorization") == [f"Bearer {os.environ['MODEL_KEY']}"]
        body = json.dumps({"real_key": real}).encode()
        self.send_response(200 if real else 401)
        self.send_header("content-length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    do_GET = do_POST

    def log_message(self, *args):
        """Write no request log."""


http.server.ThreadingHTTPServer(("", 8080), Handler).serve_forever()
