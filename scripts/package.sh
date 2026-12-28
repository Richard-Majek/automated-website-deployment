#!/usr/bin/env bash
# Local CI fixture packaging only; this does not upload or deploy.
set -euo pipefail
cd "$(dirname "$0")/.."
BUILD_NUMBER="${BUILD_NUMBER:-1}"
[[ "$BUILD_NUMBER" =~ ^[0-9]+$ ]]
mkdir -p dist
archive="website-demo-${BUILD_NUMBER}.tar.gz"
tar -czf "dist/$archive" -C examples/site index.html styles.css app.js
(
    cd dist
    sha256sum "$archive" > "$archive.sha256"
    sha256sum -c "$archive.sha256"
)
python3 scripts/validate-package.py "dist/$archive" "$(cut -d' ' -f1 "dist/$archive.sha256")"
