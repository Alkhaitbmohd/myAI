#!/usr/bin/env bash
# Odysseus - portable one-command bootstrap (Linux; macOS users: see start-macos.sh).
#
# Brings a fresh clone to a running workspace with a local model:
#   1. venv + dependencies + first-time setup (interactive admin prompt).
#   2. Pulls the default local model through Ollama (if installed).
#   3. Starts the server.
#
# Usage:
#   ./bootstrap.sh
#   MODEL=llama3.1:8b PORT=7000 ./bootstrap.sh
set -euo pipefail
cd "$(dirname "$0")"

MODEL="${MODEL:-llama3.1:8b}"
PORT="${PORT:-7000}"
BIND="${BIND:-127.0.0.1}"

step() { printf '\n==> %s\n' "$1"; }

step "Checking for Python 3.11+"
PY=""
for cand in python3.13 python3.12 python3.11 python3; do
  if command -v "$cand" >/dev/null 2>&1 \
     && "$cand" -c 'import sys; sys.exit(0 if sys.version_info >= (3, 11) else 1)'; then
    PY="$cand"; break
  fi
done
if [ -z "$PY" ]; then
  echo "ERROR: Python 3.11+ not found. Install it and re-run." >&2
  exit 1
fi
echo "Using $("$PY" --version) at $(command -v "$PY")"

step "Creating virtual environment (venv)"
[ -d venv ] || "$PY" -m venv venv

step "Installing dependencies (first run can take a few minutes)"
./venv/bin/pip install --upgrade pip --quiet
./venv/bin/pip install -r requirements.txt

step "Running first-time setup"
./venv/bin/python setup.py

step "Local model via Ollama: $MODEL"
if command -v ollama >/dev/null 2>&1; then
  ollama pull "$MODEL" || {
    echo "WARNING: 'ollama pull' failed - is the Ollama service running?" >&2
    echo "         Start it ('ollama serve'), then pull manually: ollama pull $MODEL" >&2
  }
else
  echo "NOTE: Ollama not found - skipping local model download."
  echo "      Install it from https://ollama.com/download, then run: ollama pull $MODEL"
  echo "      The app still runs without it; add API/remote providers in Settings."
fi

step "Starting Odysseus at http://$BIND:$PORT (Ctrl+C to stop)"
exec ./venv/bin/python -m uvicorn app:app --host "$BIND" --port "$PORT"
