# Single container: FastAPI serves the API and the built dashboard.
# The demo-pack rasters (~190 MB, not in git) are used from data/demo_pack when
# present (scripts/demo_pack_archive.py fetch). A build from a clean checkout,
# such as Render's, fetches them from the GitHub release, hash-verified.

FROM node:24-slim AS web
WORKDIR /web
COPY frontend/package.json frontend/package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY frontend/ ./
RUN npm run build

FROM python:3.12-slim
ENV PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1 PORT=8080
WORKDIR /app
# rasterio's manylinux wheel links libexpat, which python:3.12-slim does not ship.
RUN apt-get update && apt-get install -y --no-install-recommends libexpat1 && rm -rf /var/lib/apt/lists/*
COPY backend/pyproject.toml backend/
COPY backend/src backend/src
RUN pip install --no-cache-dir ./backend
COPY data/demo_pack data/demo_pack
COPY scripts/demo_pack_archive.py scripts/demo_pack_archive.py
RUN python scripts/demo_pack_archive.py verify > /dev/null || (python scripts/demo_pack_archive.py fetch && rm -f data/demo_pack.tar.gz)
COPY --from=web /web/dist frontend/dist
ENV GEOINTX_PACK_DIR=/app/data/demo_pack \
    GEOINTX_VAR_DIR=/tmp/geointx \
    GEOINTX_FRONTEND_DIST=/app/frontend/dist
EXPOSE 8080
CMD ["python", "-c", "from geointx.api.app import main; main()"]
