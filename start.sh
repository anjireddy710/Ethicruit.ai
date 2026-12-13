#!/bin/bash
# Start Ethicruit on this computer: ./start.sh   (press Ctrl+C to stop)
# Use another port with: PORT=8502 ./start.sh
set -e
cd "$(dirname "$0")"

PORT="${PORT:-8501}"
URL="http://localhost:$PORT"

if curl -fs "http://127.0.0.1:$PORT/_stcore/health" >/dev/null 2>&1; then
  echo "Already running at $URL"
  [ -t 1 ] && command -v open >/dev/null && open "$URL"
  exit 0
fi

# Install dependencies on the first run, or when requirements.txt changes.
if [ ! -x .venv/bin/python ]; then
  echo "First run: creating the virtual environment..."
  python3 -m venv .venv
fi
if [ ! -f .venv/.installed ] || [ requirements.txt -nt .venv/.installed ]; then
  echo "Installing dependencies..."
  .venv/bin/python -m pip install -q -r requirements.txt
  touch .venv/.installed
fi

if [ ! -f .streamlit/secrets.toml ] && [ -z "$ALLOWED_EMAILS" ]; then
  echo "Note: nobody can sign in yet. Copy .streamlit/secrets.toml.example to .streamlit/secrets.toml and set ALLOWED_EMAILS."
fi

# Opens the browser when run from a terminal.
HEADLESS=true
[ -t 1 ] && HEADLESS=false

echo "Starting Ethicruit at $URL (Ctrl+C to stop)"
exec .venv/bin/python -m streamlit run recruitbot.py \
  --server.address localhost --server.port "$PORT" --server.headless "$HEADLESS" \
  --server.showEmailPrompt false
