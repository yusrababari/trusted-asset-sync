#!/usr/bin/env bash
set -euo pipefail

# Simple helper to create a venv, install dependencies, and run the API server
ROOT_DIR=$(cd "$(dirname "$0")" && pwd)
cd "$ROOT_DIR"

python -m venv .venv
# shellcheck disable=SC1091
. .venv/bin/activate
python -m pip install -U pip
python -m pip install -e .

# Start the backend with uvicorn
exec python -m uvicorn faultline.app:app --host 0.0.0.0 --port 8000
