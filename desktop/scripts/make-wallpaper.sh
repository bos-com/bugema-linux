#!/bin/bash
# Builds the Bugema Linux wallpaper (1920x1080) from the university logo.
# Usage: make-wallpaper.sh [logo-file] [output-file]   (run from the repo root)
set -e
LOGO="${1:-desktop/bugema-branding/bugema-logo.jpg}"
OUT="${2:-desktop/bugema-wallpapers/bugema-wallpaper-1920x1080.png}"
IM=$(command -v magick || command -v convert)
FONT="DejaVu-Sans-Bold"
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# 1. Background: deep blue gradient
$IM -size 1920x1080 gradient:'#123a7a-#061633' "$TMP/bg.png"

# 2. Logo: upscale 2x and place on a white rounded card (hides the white JPEG background)
$IM "$LOGO" -filter Lanczos -resize 200% -bordercolor white -border 40 "$TMP/logo2x.png"
W=$($IM "$TMP/logo2x.png" -format %w info:); H=$($IM "$TMP/logo2x.png" -format %h info:)
$IM -size ${W}x${H} xc:none -fill white -draw "roundrectangle 0,0 $((W-1)),$((H-1)) 28,28" "$TMP/mask.png"
$IM "$TMP/logo2x.png" "$TMP/mask.png" -alpha off -compose CopyOpacity -composite "$TMP/card.png"

# 3. Compose: card above centre, text below
$IM "$TMP/bg.png" "$TMP/card.png" -gravity center -geometry +0-100 -composite \
  -font "$FONT" -fill white -pointsize 84 -gravity center -annotate +0+200 "Bugema Linux" \
  -pointsize 34 -fill '#f2c14e' -annotate +0+280 "Excellence in Service" \
  -pointsize 24 -fill '#b9c7e6' -annotate +0+470 "Bugema Open Source Community  |  Bugema University, Uganda" \
  "$OUT"

echo "Created $OUT"
