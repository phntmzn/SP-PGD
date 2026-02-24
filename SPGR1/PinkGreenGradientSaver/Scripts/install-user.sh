#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUTPUT_BUNDLE="$ROOT_DIR/build/PinkGreenGradientSaver.saver"
INSTALL_DIR="$HOME/Library/Screen Savers"

"$ROOT_DIR/Scripts/build.sh"

mkdir -p "$INSTALL_DIR"
rm -rf "$INSTALL_DIR/PinkGreenGradientSaver.saver"
cp -R "$OUTPUT_BUNDLE" "$INSTALL_DIR/"

if command -v codesign >/dev/null 2>&1; then
  codesign --force --deep --sign - "$INSTALL_DIR/PinkGreenGradientSaver.saver" >/dev/null 2>&1 || true
fi

echo "Installed to: $INSTALL_DIR/PinkGreenGradientSaver.saver"
echo "Open System Settings -> Screen Saver and choose PinkGreenGradientSaver."
