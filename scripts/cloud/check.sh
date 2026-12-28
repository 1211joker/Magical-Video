#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/../.."
export PYTHON_DOTENV_DISABLED=1 PYTHONDONTWRITEBYTECODE=1 STUDY_SEMANTIC=0
unset OPENAI_API_KEY DEEPSEEK_API_KEY OPENCODE_GO_API_KEY SITE_ORIGIN APP_ENV
export STUDY_DATA_DIR="$PWD/.cloud/test-data" STUDY_MODEL_DIR="$PWD/.cloud/test-models"
(cd backend && ../.cloud/venv/bin/python -m unittest discover -s tests)
(cd frontend && npm run build)
