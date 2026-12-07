#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
STAGING_DIR="$BUILD_ROOT/staging"
OUTPUT_DIR="$BUILD_ROOT/output"

rm -rf "$STAGING_DIR"
mkdir -p "$STAGING_DIR/etc/bugema-linux"
mkdir -p "$STAGING_DIR/usr/local/share/bugema-linux"
mkdir -p "$OUTPUT_DIR"

cat << 'EOF' > "$STAGING_DIR/etc/bugema-linux/release.conf"
DISTRO_NAME="Bugema Linux"
PROFILE_TYPE="prototype-build"
TARGET_DESKTOP="xfce"
EOF

cat << 'EOF' > "$STAGING_DIR/usr/local/share/bugema-linux/README.txt"
Bugema Linux prototype build
EOF

dpkg-query -W -f='${Package}\t${Version}\n' | sort > "$OUTPUT_DIR/manifest.txt"
(
    cd "$OUTPUT_DIR"
    sha256sum \
        manifest.txt \
        ../staging/etc/bugema-linux/release.conf \
        ../staging/usr/local/share/bugema-linux/README.txt \
        > SHA256SUMS
)

echo "Build profile staged at: $STAGING_DIR"
echo "Manifest and checksums written to: $OUTPUT_DIR"
