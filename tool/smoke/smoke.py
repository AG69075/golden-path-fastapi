"""Vérifie l'image démarrée, telle qu'elle sera déployée."""

import json
import os
from urllib.request import Request, urlopen

TARGET = os.environ["TARGET"]


def call(path: str, body: dict | None = None):
    request = Request(  # noqa: S310
        TARGET + path,
        data=json.dumps(body).encode() if body else None,
        headers={"Content-Type": "application/json"},
    )
    with urlopen(request, timeout=10) as response:  # noqa: S310
        return response.status, response.headers, json.load(response)


status, headers, root = call("/")
assert status == 200 and root["status"] == "en ligne", root
assert headers["X-Content-Type-Options"] == "nosniff"
assert headers["Server"] is None
assert call("/hello", {"name": "smoke"})[2]["message"] == "Bonjour smoke"
print("smoke OK")
