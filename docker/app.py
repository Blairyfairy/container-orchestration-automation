import json
import os
import socket
from http.server import BaseHTTPRequestHandler, HTTPServer

PORT = int(os.getenv("APP_PORT", "8080"))
VERSION = os.getenv("APP_VERSION", "1.0.0")

class Handler(BaseHTTPRequestHandler):
    def send_json(self, status, payload):
        body = json.dumps(payload, indent=2).encode()
        self.send_response(status)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/health":
            self.send_json(200, {
                "status": "healthy",
                "version": VERSION
            })
            return

        self.send_json(200, {
            "service": "container-automation",
            "version": VERSION,
            "hostname": socket.gethostname(),
            "path": self.path,
            "runtime": "python"
        })

    def log_message(self, fmt, *args):
        print(json.dumps({
            "event": "http_request",
            "client": self.address_string(),
            "message": fmt % args
        }), flush=True)

if __name__ == "__main__":
    print(json.dumps({
        "event": "startup",
        "port": PORT,
        "version": VERSION
    }), flush=True)

    HTTPServer(("0.0.0.0", PORT), Handler).serve_forever()
