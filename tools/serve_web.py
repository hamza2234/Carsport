#!/usr/bin/env python3
"""Serve the exported Web build (godot/ArabicLettersRacing/build/web) on port 12000."""
import functools
import http.server
import os
import sys

ROOT = os.path.join(
    os.path.dirname(os.path.abspath(__file__)),
    "..", "godot", "ArabicLettersRacing", "build", "web",
)
PORT = int(sys.argv[1]) if len(sys.argv) > 1 else 12000
BIND = sys.argv[2] if len(sys.argv) > 2 else "0.0.0.0"


class Handler(http.server.SimpleHTTPRequestHandler):
    def end_headers(self):
        # The build is replaced in place on every export: never cache it.
        self.send_header("Cache-Control", "no-store, must-revalidate")
        super().end_headers()

    def log_message(self, fmt, *args):
        sys.stderr.write("%s %s\n" % (self.address_string(), fmt % args))


def main() -> None:
    if not os.path.isfile(os.path.join(ROOT, "index.html")):
        sys.exit("No web build in %s — export it first." % os.path.abspath(ROOT))
    handler = functools.partial(Handler, directory=ROOT)
    http.server.ThreadingHTTPServer((BIND, PORT), handler).serve_forever()


if __name__ == "__main__":
    main()
