# Base image is pinned by digest in both stages (keep them identical) so
# builds are reproducible; Dependabot proposes digest updates.

# Builder: compiles the few packages without wheels (uwsgi, pylibmc).
# Everything else -- rasterio included, which bundles its own GDAL -- ships
# manylinux wheels for both amd64 and arm64, so no GDAL dev packages are
# needed on either architecture.
FROM python:3.13-slim-trixie@sha256:608ead88b4be5e5f73e861b3fc7cc07076c9565a907051140a252e4d7be36534 AS builder
RUN set -e && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
    gcc \
    libmemcached-dev \
    zlib1g-dev && \
    rm -rf /var/lib/apt/lists/*

COPY requirements.txt /requirements.txt
RUN pip config set global.disable-pip-version-check true && \
    pip wheel --require-hashes --wheel-dir=/root/wheels -r /requirements.txt

# The actual container.
FROM python:3.13-slim-trixie@sha256:608ead88b4be5e5f73e861b3fc7cc07076c9565a907051140a252e4d7be36534
RUN set -e && \
    apt-get update && \
    apt-get install -y --no-install-recommends \
    inotify-tools \
    nano \
    nginx \
    memcached \
    libmemcached11t64 \
    supervisor && \
    rm -rf /var/lib/apt/lists/*

# Hashes were verified when the builder downloaded these; uwsgi/pylibmc are
# built locally so their wheel hashes cannot match the lockfile's sdist
# hashes. Install exactly the wheel set the builder produced.
COPY --from=builder /root/wheels /root/wheels
RUN pip install \
    --no-index \
    --no-deps \
    --no-cache-dir \
    --disable-pip-version-check \
    /root/wheels/*.whl && \
    rm -rf /root/.cache/pip/* && \
    rm -rf /root/wheels

WORKDIR /app
COPY . /app/

RUN echo > /etc/nginx/sites-available/default && \
    cp /app/docker/nginx.conf /etc/nginx/conf.d/nginx.conf && \
    cp /app/docker/supervisord.conf /etc/supervisor/conf.d/supervisord.conf && \
    sed -i 's/\r$//' /app/docker/run.sh && \
    chmod +x /app/docker/run.sh

CMD ["sh", "/app/docker/run.sh"]
EXPOSE 5000

ENV CURL_CA_BUNDLE=/etc/ssl/certs/ca-certificates.crt
ENV GDAL_DISABLE_READDIR_ON_OPEN=TRUE
ENV GDAL_NUM_THREADS=ALL_CPUS
ENV GDAL_CACHEMAX=512
