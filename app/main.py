"""API de départ : remplacez ces routes par les vôtres."""

import os

from fastapi import FastAPI, Request, Response
from pydantic import BaseModel, Field

APP_NAME = os.getenv("APP_NAME", "golden-api")

# /docs et /redoc chargent leur interface depuis un CDN : désactivés.
# La description de l'API reste lisible sur /openapi.json.
app = FastAPI(title=APP_NAME, docs_url=None, redoc_url=None)


@app.middleware("http")
async def security_headers(request: Request, call_next) -> Response:
    response = await call_next(request)
    response.headers["X-Content-Type-Options"] = "nosniff"
    response.headers["Content-Security-Policy"] = "default-src 'none'; frame-ancestors 'none'"
    response.headers["Cache-Control"] = "no-store"
    return response


@app.get("/")
def root() -> dict[str, str]:
    """Doit répondre 200 : le Golden Path s'en sert pour savoir si l'API est en ligne."""
    return {"application": APP_NAME, "status": "en ligne", "schema": "/openapi.json"}


@app.get("/health")
def health() -> dict[str, bool]:
    return {"ok": True}


class Greeting(BaseModel):
    name: str = Field(min_length=1, max_length=50)


@app.post("/hello")
def hello(greeting: Greeting) -> dict[str, str]:
    return {"message": f"Bonjour {greeting.name}"}
