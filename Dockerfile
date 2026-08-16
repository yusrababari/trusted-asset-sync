# Stage 1: Build React Dashboard Frontend
FROM node:22-alpine AS frontend-builder
WORKDIR /app/frontend

COPY frontend/package*.json ./
RUN npm ci --silent

COPY frontend/ ./
RUN npm run build

# Stage 2: Python Application Runner
FROM python:3.11-slim AS runner
WORKDIR /app

ENV PYTHONDONTWRITEBYTECODE=1 \
    PYTHONUNBUFFERED=1 \
    PORT=8000 \
    HOST=0.0.0.0

# Copy project files and source
COPY pyproject.toml README.md ./
COPY src/ /app/src/
COPY data/ /app/data/

# Install build tools and the package using pip (no external 'uv' tool required)
RUN apt-get update \
    && apt-get install -y --no-install-recommends build-essential gcc libssl-dev libffi-dev \
    && python -m pip install --upgrade pip setuptools wheel \
    && python -m pip install --no-cache-dir . \
    && apt-get remove -y build-essential gcc libssl-dev libffi-dev \
    && apt-get autoremove -y \
    && rm -rf /var/lib/apt/lists/*

# Copy built frontend assets
COPY --from=frontend-builder /app/frontend/dist /app/frontend/dist

# Create and switch to non-root user
RUN useradd -u 1000 -m appuser && chown -R appuser:appuser /app
USER appuser

EXPOSE 8000

CMD ["uvicorn", "faultline.app:app", "--host", "0.0.0.0", "--port", "8000"]
