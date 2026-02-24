#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT_DIR="$ROOT_DIR/build"
PRODUCT_NAME="PinkGreenGradientSaver"
BUNDLE_NAME="$PRODUCT_NAME.saver"
BUNDLE_DIR="$OUT_DIR/$BUNDLE_NAME"
CONTENTS_DIR="$BUNDLE_DIR/Contents"
MACOS_DIR="$CONTENTS_DIR/MacOS"
ARCH="$(uname -m)"

rm -rf "$BUNDLE_DIR"
mkdir -p "$MACOS_DIR"

swiftc \
  "$ROOT_DIR/Sources/PinkGreenGradientSaverView.swift" \
  -module-name "$PRODUCT_NAME" \
  -parse-as-library \
  -target "${ARCH}-apple-macos13.0" \
  -framework AppKit \
  -framework ScreenSaver \
  -Xlinker -bundle \
  -o "$MACOS_DIR/$PRODUCT_NAME"

cp "$ROOT_DIR/Info.plist" "$CONTENTS_DIR/Info.plist"

echo "Built $BUNDLE_DIR"
