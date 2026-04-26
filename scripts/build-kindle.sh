#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT_DIR"

mkdir -p dist
mkdir -p "${GOCACHE:-/tmp/go-build-cache}" "${GOMODCACHE:-/tmp/go-mod-cache}"

echo "[1/2] Building filebrowser for Kindle armhf (GOARM=7)..."
GOCACHE="${GOCACHE:-/tmp/go-build-cache}" \
GOMODCACHE="${GOMODCACHE:-/tmp/go-mod-cache}" \
GOOS=linux GOARCH=arm GOARM=7 CGO_ENABLED=0 \
go build -trimpath -ldflags="-s -w" -o dist/filebrowser-kindle-hf .

echo "[2/2] Building filebrowser for Kindle armel (GOARM=6)..."
GOCACHE="${GOCACHE:-/tmp/go-build-cache}" \
GOMODCACHE="${GOMODCACHE:-/tmp/go-mod-cache}" \
GOOS=linux GOARCH=arm GOARM=6 CGO_ENABLED=0 \
go build -trimpath -ldflags="-s -w" -o dist/filebrowser-kindle-sf .

echo "Done:"
echo "  dist/filebrowser-kindle-hf"
echo "  dist/filebrowser-kindle-sf"
