#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

DIST_DIR="$ROOT_DIR/dist"
PKG_ROOT="$DIST_DIR/filebrowser-kual-package-root"
PKG_ZIP="$DIST_DIR/filebrowser-kual-package.zip"

echo "[1/4] Cleaning dist directory..."
rm -rf "$DIST_DIR"
mkdir -p "$DIST_DIR"

echo "[2/4] Building Kindle binaries..."
"$ROOT_DIR/scripts/build-kindle.sh"

echo "[3/4] Assembling KUAL package..."
mkdir -p "$PKG_ROOT"
cp -a "$ROOT_DIR/filebrowser-kual" "$PKG_ROOT/"
cp -f "$DIST_DIR/filebrowser-kindle-hf" "$PKG_ROOT/filebrowser-kual/bin/filebrowser-kindle-hf"
cp -f "$DIST_DIR/filebrowser-kindle-sf" "$PKG_ROOT/filebrowser-kual/bin/filebrowser-kindle-sf"

# Remove runtime artifacts from package tree if present.
rm -rf "$PKG_ROOT/filebrowser-kual/bin/logs"
find "$PKG_ROOT/filebrowser-kual/bin" -maxdepth 1 -type f \( -name '*.pid' -o -name '*.db' \) -delete

(
  cd "$PKG_ROOT"
  zip -r "$PKG_ZIP" filebrowser-kual >/dev/null
)

echo "[4/4] Package ready:"
ls -lh "$PKG_ZIP"
unzip -l "$PKG_ZIP" | sed -n '1,200p'
