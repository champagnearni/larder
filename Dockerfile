FROM python:3.12-slim

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    LARDER_HOST=0.0.0.0 \
    LARDER_PORT=8000 \
    LARDER_DATA=/app/data \
    LARDER_ENABLE_SCHEDULER=true \
    PLAYWRIGHT_BROWSERS_PATH=/ms-playwright

WORKDIR /app

COPY requirements.txt .
RUN apt-get update \
    && apt-get install -y --no-install-recommends libatomic1 curl \
    && curl -fsSLO https://github.com/aptible/supercronic/releases/download/v0.2.33/supercronic-linux-amd64 \
    && install -m 0755 supercronic-linux-amd64 /usr/local/bin/supercronic \
    && rm supercronic-linux-amd64 \
    && rm -rf /var/lib/apt/lists/* \
    && pip install --no-cache-dir -r requirements.txt \
    && playwright install --with-deps chromium

COPY . .

RUN sed -i '1s/^\xef\xbb\xbf//' /app/docker/entrypoint.sh /app/docker/crontab \
    && sed -i 's/\r$//' /app/docker/entrypoint.sh /app/docker/crontab \
    && chmod +x /app/docker/entrypoint.sh \
    && mkdir -p /app/data

EXPOSE 8000

ENTRYPOINT ["bash", "/app/docker/entrypoint.sh"]
