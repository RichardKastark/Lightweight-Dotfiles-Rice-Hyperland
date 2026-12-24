#!/usr/bin/env bash
# Wrapper for `wl-paste --type image --watch` to handle images exceeding cliphist's 5 MB hard limit.
# - Images <= 4.9 MB are stored untouched (zero overhead, lossless).
# - Images > 4.9 MB are re-encoded to high-quality JPEG so cliphist stores them cleanly instead of dropping them.

set -euo pipefail

MAX_BYTES=4900000
SKIP_FILE="${XDG_RUNTIME_DIR:-/tmp}/cliphist-skip-img"

# Avoid duplicate re-encoding when cliphist-rofi-img restores a JPEG/WebP as PNG
if [ -f "$SKIP_FILE" ]; then
    skip_ts="$(cat "$SKIP_FILE" 2>/dev/null || echo 0)"
    now_ts="$(date +%s)"
    rm -f "$SKIP_FILE"
    if [ $((now_ts - skip_ts)) -le 5 ]; then
        cat > /dev/null
        exit 0
    fi
fi

tmp_in="$(mktemp /tmp/cliphist-img-in.XXXXXX)"
tmp_out="$(mktemp /tmp/cliphist-img-out.XXXXXX)"
trap 'rm -f "$tmp_in" "$tmp_out"' EXIT

cat > "$tmp_in"
size="$(stat -c%s "$tmp_in" 2>/dev/null || echo 0)"

[ "$size" -eq 0 ] && exit 0

if [ "$size" -le "$MAX_BYTES" ]; then
    cliphist store < "$tmp_in"
    exit 0
fi

# Verify input is an image before calling ImageMagick
mime="$(file --mime-type -b "$tmp_in" 2>/dev/null || true)"
case "$mime" in
    image/*) ;;
    *) exit 0 ;;
esac

# First attempt: keep full resolution as high-quality JPEG (fast & compact)
if magick "$tmp_in" -strip -quality 90 "jpeg:$tmp_out" 2>/dev/null; then
    out_size="$(stat -c%s "$tmp_out" 2>/dev/null || echo 0)"
    if [ "$out_size" -gt 0 ] && [ "$out_size" -le "$MAX_BYTES" ]; then
        cliphist store < "$tmp_out"
        exit 0
    fi
fi

# Fallback for huge images: cap dimensions and compress slightly more
if magick "$tmp_in" -resize '2560x2560>' -strip -quality 82 "jpeg:$tmp_out" 2>/dev/null; then
    out_size="$(stat -c%s "$tmp_out" 2>/dev/null || echo 0)"
    if [ "$out_size" -gt 0 ] && [ "$out_size" -le "$MAX_BYTES" ]; then
        cliphist store < "$tmp_out"
        exit 0
    fi
fi

exit 0
