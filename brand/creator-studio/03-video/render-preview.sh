#!/usr/bin/env bash
# Local M2 preview — still 15 + hueman-mark.svg, silence, caption burn-in.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
STILL="$ROOT/06-generated/round-3/15-ad-still-uniform-noon.png"
MARK_SVG="$ROOT/04-identity/logo/hueman-mark.svg"
HERE="$(cd "$(dirname "$0")" && pwd)"
BUILD="$HERE/media/build"
OUT_MP4="$HERE/media/m2-uniform-noon-preview.mp4"
SWAP_PNG="$HERE/media/m2-swap-test-5s.png"

W=1080
H=1080
FPS=30
SEG=2.5

mkdir -p "$BUILD"

# Halves of square still (1254×1254).
magick "$STILL" -crop 627x1254+0+0 +repage -resize "${W}x${H}!" "$BUILD/left.png"
magick "$STILL" -crop 627x1254+627+0 +repage -resize "${W}x${H}!" "$BUILD/right.png"
magick "$BUILD/left.png" -modulate 82,100,100 "$BUILD/left-dim.png"

rsvg-convert -w 140 -h 140 "$MARK_SVG" -o "$BUILD/mark.png"
rsvg-convert -w 720 -h 140 "$HERE/media/build-arc.svg" -o "$BUILD/arc.png"

FONT="/System/Library/Fonts/HelveticaNeue.ttc"
DB="#102542"
SAND="#F87060"
PAPER="#FBF7F1"

caption_bar() {
  local in="$1" out="$2" cap="$3"
  magick "$in" \
    \( -size "${W}x120" "xc:${DB}" \) -gravity south -composite \
    -gravity south -fill "$PAPER" -font "$FONT" -pointsize 34 \
    -annotate +0+42 "$cap" \
    "$out"
}

hero_type() {
  local in="$1" out="$2" line="$3" size="${4:-48}"
  magick "$in" \
    -gravity north -fill "$PAPER" -font "$FONT" -pointsize "$size" \
    -annotate +0+80 "$line" \
    "$out"
}

# Beat 1
magick "$BUILD/left.png" \
  -gravity north -fill "$PAPER" -font "$FONT" -pointsize 44 \
  -annotate +0+72 "Your day has colours." \
  -annotate +0+124 "Your screen forgot." \
  "$BUILD/b1-tmp.png"
caption_bar "$BUILD/b1-tmp.png" "$BUILD/beat1.png" "Your day has colours. Your screen forgot."

# Beat 2
hero_type "$BUILD/left-dim.png" "$BUILD/b2-tmp.png" "Uniform light" 56
caption_bar "$BUILD/b2-tmp.png" "$BUILD/beat2.png" "The panel stays noon while the room goes dark."

# Beat 3 — blend toward warm right + arc
magick "$BUILD/left-dim.png" "$BUILD/right.png" -compose blend -define compose:args=35 -composite \
  \( "$BUILD/arc.png" -background none \) -gravity north -geometry +0+48 -composite \
  -gravity north -fill "$SAND" -font "$FONT" -pointsize 56 -annotate +0+200 "Your hours" \
  "$BUILD/b3-tmp.png"
caption_bar "$BUILD/b3-tmp.png" "$BUILD/beat3.png" "Cool through the day. Warm through wind-down. Dim for sleep."

# Mid-frame swap test (~5.0s = start of beat 3)
cp "$BUILD/beat3.png" "$SWAP_PNG"

# Beat 4 — warm hold + mark + title
magick "$BUILD/right.png" \
  \( -size "${W}x100" "xc:${DB}" \) -gravity south -composite \
  \( "$BUILD/mark.png" -background none \) -gravity northeast -geometry +48+48 -composite \
  -gravity north -fill "$DB" -font "$FONT" -pointsize 52 -annotate +0+72 "Hueman Bar" \
  "$BUILD/b4-tmp.png"
caption_bar "$BUILD/b4-tmp.png" "$BUILD/beat4.png" "Set your hours. Every monitor. Your hours."

make_seg() {
  local img="$1" tag="$2"
  ffmpeg -y -hide_banner -loglevel error \
    -loop 1 -t "$SEG" -i "$img" \
    -f lavfi -t "$SEG" -i anullsrc=channel_layout=stereo:sample_rate=48000 \
    -vf "scale=${W}:${H}:flags=lanczos,format=yuv420p" \
    -c:v libx264 -preset medium -crf 20 -pix_fmt yuv420p \
    -c:a aac -b:a 128k -shortest \
    "$BUILD/${tag}.mp4"
}

make_seg "$BUILD/beat1.png" seg1
make_seg "$BUILD/beat2.png" seg2
make_seg "$BUILD/beat3.png" seg3
make_seg "$BUILD/beat4.png" seg4

printf "file '%s'\nfile '%s'\nfile '%s'\nfile '%s'\n" \
  "$BUILD/seg1.mp4" "$BUILD/seg2.mp4" "$BUILD/seg3.mp4" "$BUILD/seg4.mp4" \
  > "$BUILD/concat.txt"

ffmpeg -y -hide_banner -loglevel error \
  -f concat -safe 0 -i "$BUILD/concat.txt" \
  -c copy "$OUT_MP4"

echo "Wrote $OUT_MP4"