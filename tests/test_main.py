from fastapi.testclient import TestClient

from app.main import app

client = TestClient(app)


def test_root_answers_200_without_redirect():
    response = client.get("/", follow_redirects=False)
    assert response.status_code == 200
    assert response.json()["status"] == "en ligne"


def test_health_and_security_headers():
    response = client.get("/health")
    assert response.json() == {"ok": True}
    assert response.headers["x-content-type-options"] == "nosniff"
    assert "default-src 'none'" in response.headers["content-security-policy"]


def test_hello_validates_its_input():
    assert client.post("/hello", json={"name": "Ada"}).json() == {"message": "Bonjour Ada"}
    assert client.post("/hello", json={"name": ""}).status_code == 422


def test_docs_are_disabled():
    assert client.get("/docs").status_code == 404
    assert client.get("/openapi.json").status_code == 200
