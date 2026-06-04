#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_DIR="$ROOT_DIR/build/AI 时间助手.app"
ZIP_PATH="$ROOT_DIR/build/AI 时间助手.zip"

if [[ ! -d "$APP_DIR" ]]; then
  "$ROOT_DIR/build.sh"
fi

rm -f "$ZIP_PATH"
ditto -c -k --keepParent "$APP_DIR" "$ZIP_PATH"

echo "Packaged: $ZIP_PATH"
