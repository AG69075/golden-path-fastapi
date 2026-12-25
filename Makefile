IMAGE ?= golden-api:local
APP_NAME ?= golden-api
PORT ?= 8080
export IMAGE APP_NAME PORT

GITLEAKS := ghcr.io/gitleaks/gitleaks:v8.30.1@sha256:c00b6bd0aeb3071cbcb79009cb16a60dd9e0a7c60e2be9ab65d25e6bc8abbb7f
OSV := ghcr.io/google/osv-scanner:v2.8.1@sha256:d643fe87a1690564aad3675d994a2b602b03ac8284f54ee832b2222d0c0c2612
TRIVY := ghcr.io/aquasecurity/trivy:0.76.1@sha256:790fd66d1697395d8693d1acaa1ea702406a20f109b6fc7bac8db623eca6c06c

.PHONY: analyze test build up down smoke scan

analyze test: ## dans Docker, sans Python installé
	docker build --target test .

build:
	docker compose build golden-api

up:
	docker compose up -d --wait golden-api

down:
	docker compose --profile smoke down

smoke: up
	docker compose --profile smoke run --rm --build smoke

scan:
	docker run --rm -v "$(CURDIR):/src:ro" $(GITLEAKS) dir /src --config /src/.gitleaks.toml --redact
	docker run --rm -v "$(CURDIR):/src:ro" $(OSV) scan source --lockfile=/src/requirements.txt --lockfile=/src/requirements-dev.txt
	mkdir -p build && docker save $(IMAGE) -o build/image.tar
	docker run --rm -v "$(CURDIR)/build:/in:ro" -v trivy-cache:/root/.cache/trivy $(TRIVY) image --input /in/image.tar --severity HIGH,CRITICAL --ignore-unfixed --exit-code 1

lock: ## régénère les versions épinglées avec leurs empreintes
	docker run --rm -v "$(CURDIR):/src" -w /src python:3.14-alpine@sha256:9d944bbbe74e157fd2489f44c5217fdf29c5edde90a11f1a99626570ae0ce193 sh -c "pip install -q pip-tools && pip-compile -q --upgrade --generate-hashes --strip-extras -o requirements.txt requirements.in && pip-compile -q --upgrade --generate-hashes --strip-extras --allow-unsafe -o requirements-dev.txt requirements-dev.in"
