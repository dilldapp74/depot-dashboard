#!/usr/bin/env python3
"""Lokale Vorschau der App auf http://localhost:8765 (nur dieser Rechner).

Liefert ausschließlich die Dateien aus DATEIEN aus – nie beliebige Pfade,
sonst wären z. B. die Geheimnisse in .secrets/ abrufbar.
"""
import os
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer

ORDNER = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
DATEIEN = {
    "/", "/index.html", "/config.js", "/api.js", "/automat.js", "/spiel.js", "/sw.js", "/manifest.webmanifest",
    "/icons/icon-192.png", "/icons/icon-512.png", "/icons/icon-maskable-512.png",
    "/icons/favicon-32.png", "/icons/apple-touch-icon.png",
}


class Vorschau(SimpleHTTPRequestHandler):
    def send_head(self):  # gilt für GET und HEAD
        if self.path.split("?")[0] not in DATEIEN:
            self.send_error(404)
            return None
        return super().send_head()


if __name__ == "__main__":
    print("Vorschau: http://localhost:8765")
    ThreadingHTTPServer(("127.0.0.1", 8765), lambda *a: Vorschau(*a, directory=ORDNER)).serve_forever()
