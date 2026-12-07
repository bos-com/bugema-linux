#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
STAGING_DIR="$BUILD_ROOT/staging"
OUTPUT_DIR="$BUILD_ROOT/output"

required_files=(
    "$STAGING_DIR/etc/bugema-linux/release.conf"
    "$STAGING_DIR/usr/local/share/bugema-linux/README.txt"
    "$OUTPUT_DIR/manifest.txt"
    "$OUTPUT_DIR/SHA256SUMS"
)

for file in "${required_files[@]}"; do
    if [[ ! -s "$file" ]]; then
        echo "Validation failed: missing or empty file -> $file" >&2
        exit 1
    fi
done

(
    cd "$OUTPUT_DIR"
    sha256sum -c SHA256SUMS
)

echo "Validation passed: all artefacts and checksums are intact."
