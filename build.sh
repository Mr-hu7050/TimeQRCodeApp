#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")" && pwd)"
APP_DIR="$ROOT_DIR/build/AI 时间助手.app"
CONTENTS_DIR="$APP_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
BIN_DIR="$ROOT_DIR/build/bin"
MODULE_CACHE_DIR="$ROOT_DIR/build/ModuleCache"
SDK_PATH="$(xcrun --sdk macosx --show-sdk-path)"
DEPLOYMENT_TARGET="13.0"
SOURCE_FILE="$ROOT_DIR/Sources/TimeQRCodeApp/main.swift"
ARM64_BINARY="$BIN_DIR/TimeQRCodeApp-arm64"
X86_64_BINARY="$BIN_DIR/TimeQRCodeApp-x86_64"
APP_BINARY="$MACOS_DIR/TimeQRCodeApp"
CODESIGN_IDENTITY="${CODESIGN_IDENTITY:--}"

export MACOSX_DEPLOYMENT_TARGET="$DEPLOYMENT_TARGET"

rm -rf "$APP_DIR" "$BIN_DIR"
mkdir -p "$MACOS_DIR" "$MODULE_CACHE_DIR/arm64" "$MODULE_CACHE_DIR/x86_64" "$BIN_DIR"

cp "$ROOT_DIR/Info.plist" "$CONTENTS_DIR/Info.plist"

xcrun swiftc \
  -sdk "$SDK_PATH" \
  -target "arm64-apple-macos$DEPLOYMENT_TARGET" \
  -module-cache-path "$MODULE_CACHE_DIR/arm64" \
  -framework Cocoa \
  -framework CoreImage \
  "$SOURCE_FILE" \
  -o "$ARM64_BINARY"

xcrun swiftc \
  -sdk "$SDK_PATH" \
  -target "x86_64-apple-macos$DEPLOYMENT_TARGET" \
  -module-cache-path "$MODULE_CACHE_DIR/x86_64" \
  -framework Cocoa \
  -framework CoreImage \
  "$SOURCE_FILE" \
  -o "$X86_64_BINARY"

xcrun lipo -create "$ARM64_BINARY" "$X86_64_BINARY" -output "$APP_BINARY"
chmod +x "$APP_BINARY"

codesign --force --deep --options runtime --sign "$CODESIGN_IDENTITY" "$APP_DIR"

echo "Built: $APP_DIR"
