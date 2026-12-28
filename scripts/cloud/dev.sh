#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
root=$PWD
py="$root/.cloud/venv/bin/python"
if [[ ! -x "$py" || ! -x frontend/node_modules/.bin/vite ]]; then
  echo '请先执行 bash scripts/cloud/setup.sh' >&2
  exit 1
fi

# Do not load a developer's .env or inherit a workstation database path.
export PYTHON_DOTENV_DISABLED=1 PYTHONDONTWRITEBYTECODE=1 APP_ENV=development
export STUDY_DATA_DIR="$root/.cloud/data" STUDY_MODEL_DIR="$root/.cloud/models"
export STUDY_SEMANTIC="${STUDY_SEMANTIC:-0}"
export SITE_ORIGIN="${SITE_ORIGIN:-http://127.0.0.1:5173}"
"$py" - <<'PY'
import socket
for port in (8000, 5173):
    with socket.socket() as sock:
        sock.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
        try:
            sock.bind(("127.0.0.1", port))
        except OSError as error:
            raise SystemExit(f"端口 {port} 不可用，{error}")
PY

api_pid=''
web_pid=''
cleanup() {
  for pid in "$web_pid" "$api_pid"; do
    if [[ -n "$pid" ]]; then kill "$pid" 2>/dev/null || true; fi
  done
  wait
}
trap cleanup EXIT
trap 'exit 130' INT
trap 'exit 143' TERM

wait_ready() {
  local pid=$1 url=$2
  for ((i=0; i<90; i++)); do
    kill -0 "$pid" 2>/dev/null || break
    if curl --noproxy '*' -fs --max-time 1 "$url" >/dev/null; then return 0; fi
    sleep 0.5
  done
  echo "服务未就绪，请检查日志 $url" >&2
  exit 1
}

(cd backend && exec "$py" -m uvicorn main:app --host 127.0.0.1 --port 8000) &
api_pid=$!
wait_ready "$api_pid" http://127.0.0.1:8000/api/health
(
  cd frontend
  # Only allow the exact preview hostname in addition to Vite's local defaults.
  __VITE_ADDITIONAL_SERVER_ALLOWED_HOSTS=$("$py" -c 'import os, urllib.parse; print(urllib.parse.urlsplit(os.environ["SITE_ORIGIN"]).hostname or "")')
  export __VITE_ADDITIONAL_SERVER_ALLOWED_HOSTS
  exec ./node_modules/.bin/vite --host 127.0.0.1 --port 5173 --strictPort
) &
web_pid=$!
wait_ready "$web_pid" http://127.0.0.1:5173/api/health
echo "前后端已就绪 $SITE_ORIGIN"
while kill -0 "$api_pid" 2>/dev/null && kill -0 "$web_pid" 2>/dev/null; do sleep 1; done
echo '服务意外停止，请检查日志' >&2
exit 1
