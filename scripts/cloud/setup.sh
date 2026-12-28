#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."

# npm ci replaces node_modules. Only initialize a dedicated checkout.
if [[ -e backend/.env || -e .venv || -e .env ]]; then
  echo '检测到本地开发环境，请在独立的云端检出目录运行。' >&2
  exit 1
fi

python="python$(cat scripts/cloud/.python-version)"
node_version=$(cat scripts/cloud/.nvmrc)
command -v "$python" >/dev/null || { echo "需要 $python" >&2; exit 1; }
node -e 'const [major,minor]=process.versions.node.split(".").map(Number);
  if (major!==22 || minor<18) process.exit(1)' || {
  echo "请使用 Node.js $node_version（支持 22.18 及以上的 22.x）" >&2
  exit 1
}
command -v npm >/dev/null
if ! command -v ffmpeg >/dev/null || ! command -v ffprobe >/dev/null; then
  command -v apt-get >/dev/null || { echo '请先安装 FFmpeg 和 ffprobe' >&2; exit 1; }
  elevate=()
  if (( EUID != 0 )); then elevate=(sudo -n); fi
  "${elevate[@]}" apt-get update
  "${elevate[@]}" apt-get install -y --no-install-recommends ffmpeg
fi

"$python" -m venv .cloud/venv
py=.cloud/venv/bin/python
"$py" -m pip install --disable-pip-version-check -q -r backend/requirements.txt -r scripts/cloud/requirements.lock
"$py" -m pip check
"$py" -c 'import sqlite3, fastapi, fastembed, yt_dlp, argon2; sqlite3.connect(":memory:").execute("CREATE VIRTUAL TABLE docs USING fts5(text)")'
(cd frontend && npm ci --include=dev --no-audit --no-fund)
echo '初始化完成。启动命令为 bash scripts/cloud/dev.sh'
