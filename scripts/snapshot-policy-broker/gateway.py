"""Relay bounded claims to the private signer without App or vault credentials."""
from http.server import BaseHTTPRequestHandler, HTTPServer
import json
import socket

MAX_FRAME = 8192


class Gateway(BaseHTTPRequestHandler):
    timeout = 5

    def log_message(self, *_):
        pass

    def reply(self, status, value):
        data = json.dumps(value).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.send_header("Cache-Control", "no-store")
        self.end_headers()
        self.wfile.write(data)

    def do_POST(self):
        values = self.headers.get_all("Authorization", [])
        if (self.path != "/v1/policy-token" or len(values) != 1
                or not values[0].startswith("Bearer ") or not values[0].isascii()
                or len(values[0]) > MAX_FRAME):
            self.reply(403, {})
            return
        try:
            with socket.socket(socket.AF_UNIX, socket.SOCK_STREAM) as channel:
                channel.settimeout(55)
                channel.connect("/run/verjson-policy-signer.sock")
                channel.sendall(values[0][7:].encode() + b"\n")
                with channel.makefile("rb") as reply:
                    response = reply.readline(MAX_FRAME + 1)
                if len(response) > MAX_FRAME:
                    raise ValueError("signer response too large")
                payload = json.loads(response)
                if payload["status"] not in (200, 403, 502, 503):
                    raise ValueError("unexpected signer response")
        except (OSError, ValueError, KeyError, TypeError):
            self.reply(502, {})
            return
        self.reply(payload["status"], payload["body"])


if __name__ == "__main__":
    HTTPServer(("127.0.0.1", 8989), Gateway).serve_forever()
