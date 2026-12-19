#!/usr/bin/env python3
"""Serve the Android APK plus an Arabic download page on port 12001."""
import functools
import http.server
import os
import sys

APK_DIR = os.path.join(
    os.path.dirname(os.path.abspath(__file__)),
    "..", "godot", "ArabicLettersRacing", "build", "android",
)
APK_NAME = os.environ.get("APK_NAME", "arabic-letters-racing.apk")
APK_VERSION = os.environ.get("APK_VERSION", "1.0")
PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 12001
BIND = sys.argv[2] if len(sys.argv) > 2 else "0.0.0.0"

PAGE = """<!doctype html>
<html lang="ar" dir="rtl"><head><meta charset="utf-8">
<meta name="viewport" content="width=device-width,initial-scale=1">
<title>سباق الحروف العربية — تحميل التطبيق</title>
<style>
body{{margin:0;min-height:100vh;display:grid;place-items:center;background:#0b1020;color:#f2f5ff;
font-family:system-ui,"Segoe UI",Tahoma,sans-serif}}
.card{{background:#161d33;border:1px solid #2a3557;border-radius:20px;padding:32px;max-width:520px;
text-align:center;box-shadow:0 20px 60px rgba(0,0,0,.45)}}
h1{{margin:0 0 8px;font-size:26px}}
p{{color:#a9b4d0;line-height:1.7;margin:8px 0}}
a.btn{{display:inline-block;margin:20px 0 8px;padding:16px 28px;border-radius:14px;text-decoration:none;
background:linear-gradient(135deg,#ff8a3d,#ff4d6d);color:#fff;font-weight:700;font-size:18px}}
small{{color:#7c88a8;display:block;margin-top:14px;line-height:1.6}}
</style></head><body><div class="card">
<h1>سباق الحروف العربية</h1>
<p>تطبيق الأندرويد — الإصدار {version}</p>
<a class="btn" href="{apk}" download>تحميل التطبيق (APK)</a>
<p><small>{size} ميجا · أندرويد 5.0 وأحدث<br>
بعد التحميل اسمح بـ«تثبيت من مصادر غير معروفة».</small></p>
</div></body></html>
"""


class Handler(http.server.SimpleHTTPRequestHandler):
    def do_GET(self):
        if self.path in ("/", "/index.html"):
            path = os.path.join(APK_DIR, APK_NAME)
            size = round(os.path.getsize(path) / 1048576) if os.path.exists(path) else 0
            body = PAGE.format(apk="/" + APK_NAME, size=size, version=APK_VERSION).encode()
            self.send_response(200)
            self.send_header("Content-Type", "text/html; charset=utf-8")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)
            return
        super().do_GET()

    def end_headers(self):
        self.send_header("Cache-Control", "no-store, must-revalidate")
        super().end_headers()

    def log_message(self, fmt, *args):
        sys.stderr.write("%s %s\n" % (self.address_string(), fmt % args))


def main() -> None:
    src = os.path.join(APK_DIR, "ArabicLettersRacing.apk")
    dst = os.path.join(APK_DIR, APK_NAME)
    if os.path.exists(src) and not os.path.exists(dst):
        os.link(src, dst)
    if not os.path.exists(dst):
        sys.exit("No APK in %s — build or download it first." % os.path.abspath(APK_DIR))
    handler = functools.partial(Handler, directory=APK_DIR)
    http.server.ThreadingHTTPServer((BIND, PORT), handler).serve_forever()


if __name__ == "__main__":
    main()
