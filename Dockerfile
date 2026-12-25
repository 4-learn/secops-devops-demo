# kev-api：multi-stage＋非 root（Docker 課第 13、15 格）
FROM python:3.12 AS builder
RUN python -m venv /venv
COPY requirements.txt .
RUN /venv/bin/pip install --no-cache-dir -r requirements.txt

FROM python:3.12-slim
RUN useradd --uid 10001 --no-create-home app
WORKDIR /srv
COPY --from=builder /venv /venv
COPY app ./app
ENV PATH=/venv/bin:$PATH
ARG APP_VERSION=dev
ENV APP_VERSION=$APP_VERSION
USER app
EXPOSE 8000
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
