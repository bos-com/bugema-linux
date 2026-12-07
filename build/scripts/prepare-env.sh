#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

mkdir -p "$BUILD_ROOT/staging" "$BUILD_ROOT/output"

bash "$SCRIPT_DIR/build-profile.sh"
bash "$SCRIPT_DIR/validate-build.sh"
