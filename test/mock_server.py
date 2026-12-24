import json
import sys
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer


class Handler(BaseHTTPRequestHandler):
    protocol_version = "HTTP/1.1"

    def log_message(self, format, *args):
        pass

    def reply(self, status, body, content_type="application/json"):
        if isinstance(body, (dict, list)):
            body = json.dumps(body).encode()
        elif isinstance(body, str):
            body = body.encode()
        self.send_response(status)
        self.send_header("Content-Type", content_type)
        self.send_header("Content-Length", str(len(body)))
        self.end_headers()
        self.wfile.write(body)

    def do_GET(self):
        if self.path == "/file/bot123456:ABC-DEF/photos/mock.jpg":
            self.reply(200, b"mock-file-bytes", "image/jpeg")
            return
        self.reply(404, {"ok": False, "error_code": 404,
                         "description": "Not Found"})

    def do_POST(self):
        length = int(self.headers.get("Content-Length") or 0)
        body = self.rfile.read(length) if length else b""
        if self.path.endswith("/getMe"):
            self.reply(200, {"ok": True, "result": {
                "id": 123456, "is_bot": True,
                "first_name": "GooseGram Mock",
                "username": "GooseGramMockBot",
                "can_join_groups": True,
            }})
            return
        if self.path.endswith("/sendMessage"):
            payload = json.loads(body or b"{}")
            if payload.get("chat_id") == 404404:
                self.reply(400, {"ok": False, "error_code": 400,
                                 "description": "Bad Request: chat not found"})
                return
            self.reply(200, {"ok": True, "result": {
                "message_id": 77, "date": 1700000000,
                "chat": {"id": payload.get("chat_id"), "type": "private"},
                "text": payload.get("text", ""),
            }})
            return
        if self.path.endswith("/sendPhoto"):
            content_type = self.headers.get("Content-Type") or ""
            if "multipart/form-data" not in content_type:
                self.reply(400, {"ok": False, "error_code": 400,
                                 "description": "expected multipart"})
                return
            if b'filename="gambar.jpg"' not in body or b"fake-jpeg-bytes" not in body:
                self.reply(400, {"ok": False, "error_code": 400,
                                 "description": "upload body incomplete"})
                return
            self.reply(200, {"ok": True, "result": {
                "message_id": 78, "date": 1700000000,
                "chat": {"id": 42, "type": "private"},
                "photo": [{"file_id": "mock-photo",
                           "file_unique_id": "mp1",
                           "width": 10, "height": 10}],
            }})
            return
        if self.path.endswith("/getFile"):
            self.reply(200, {"ok": True, "result": {
                "file_id": "mock-file", "file_unique_id": "mf1",
                "file_size": 15, "file_path": "photos/mock.jpg",
            }})
            return
        self.reply(404, {"ok": False, "error_code": 404,
                         "description": "Not Found"})


if __name__ == "__main__":
    port = int(sys.argv[1]) if len(sys.argv) > 1 else 18080
    server = ThreadingHTTPServer(("127.0.0.1", port), Handler)
    print("ready", flush=True)
    server.serve_forever()
