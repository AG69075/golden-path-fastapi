# syntax=docker/dockerfile:1
FROM python:3.14-alpine@sha256:9d944bbbe74e157fd2489f44c5217fdf29c5edde90a11f1a99626570ae0ce193 AS base
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 PIP_DISABLE_PIP_VERSION_CHECK=1
RUN apk upgrade --no-cache
WORKDIR /app

FROM base AS test
COPY requirements-dev.txt .
RUN pip install --no-cache-dir --require-hashes -r requirements-dev.txt
COPY . .
RUN ruff check --no-cache . && ruff format --no-cache --check . && pytest -q

FROM base AS deps
COPY requirements.txt .
RUN python -m venv /venv \
 && /venv/bin/pip install --no-cache-dir --require-hashes -r requirements.txt \
 && /venv/bin/pip uninstall -y pip

FROM base AS runtime
ARG APP_NAME=golden-api
ENV APP_NAME=$APP_NAME
# Aucun outil d'installation dans l'image servie.
RUN pip uninstall -y pip
COPY --from=deps /venv /venv
# Dépend de l'étage de test : une image n'est jamais construite sans lui.
COPY --from=test /app/app ./app
USER 101
EXPOSE 8080
HEALTHCHECK --interval=10s --timeout=3s --retries=3 CMD wget -q -O /dev/null http://127.0.0.1:8080/health || exit 1
CMD ["/venv/bin/uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8080", "--no-server-header"]
