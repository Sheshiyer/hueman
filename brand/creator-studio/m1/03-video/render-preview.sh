#!/usr/bin/env bash
# Local M1 preview — direction study 07 + hueman-mark.svg, silence, caption burn-in.
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"
STILL="$ROOT/06-generated/round-2/07-direction-study-a.png"
MARK_SVG="$ROOT/04-identity/logo/hueman-mark.svg"
HERE="$(cd "$(dirname "$0")" && pwd)"
MEDIA="$HERE/media"
BUILD="$MEDIA/build"
OUT_MP4="$MEDIA/m1-arc-advance-preview.mp4"
SWAP_PNG="$MEDIA/m1-swap-test-4s.png"

W=1080
H=1080
FPS=30
SEG=2.0

mkdir -p "$BUILD"

magick "$STILL" -resize "${W}x${H}!" "$BUILD/base.png"
magick "$BUILD/base.png" -modulate 95,98,100 "$BUILD/plate-day.png"
magick "$BUILD/base.png" -modulate 88,102,100 "$BUILD/plate-wind.png"
magick "$BUILD/base.png" -modulate 72,95,100 "$BUILD/plate-sleep.png"
magick "$BUILD/base.png" -modulate 90,100,100 "$BUILD/plate-lock.png"

rsvg-convert -w 140 -h 140 "$MARK_SVG" -o "$BUILD/mark.png"
rsvg-convert -w 720 -h 140 "$MEDIA/arc-day.svg" -o "$BUILD/arc-day.png"
rsvg-convert -w 720 -h 140 "$MEDIA/arc-wind.svg" -o "$BUILD/arc-wind.png"
rsvg-convert -w 720 -h 140 "$MEDIA/arc-sleep.svg" -o "$BUILD/arc-sleep.png"
rsvg-convert -w 720 -h 140 "$MEDIA/arc-full.svg" -o "$BUILD/arc-full.png"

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

phase_hero() {
  local in="$1" arc="$2" out="$3" label="$4" accent="${5:-0}"
  local fill="$PAPER"
  if [[ "$accent" == "1" ]]; then fill="$SAND"; fi
  magick "$in" \
    \( "$arc" -background none \) -gravity north -geometry +0+520 -composite \
    -gravity north -fill "$fill" -font "$FONT" -pointsize 64 -annotate +0+420 "$label" \
    "$out"
}

phase_hero "$BUILD/plate-day.png" "$BUILD/arc-day.png" "$BUILD/b1-tmp.png" "Day" 1
caption_bar "$BUILD/b1-tmp.png" "$BUILD/beat1.png" "Cool through the day."

phase_hero "$BUILD/plate-wind.png" "$BUILD/arc-wind.png" "$BUILD/b2-tmp.png" "Wind-down" 1
caption_bar "$BUILD/b2-tmp.png" "$BUILD/beat2.png" "Warm through wind-down."

phase_hero "$BUILD/plate-sleep.png" "$BUILD/arc-sleep.png" "$BUILD/b3-tmp.png" "Sleep" 1
caption_bar "$BUILD/b3-tmp.png" "$BUILD/beat3.png" "Dim for sleep."

cp "$BUILD/beat3.png" "$SWAP_PNG"

magick "$BUILD/plate-lock.png" \
  \( "$BUILD/arc-full.png" -background none \) -gravity north -geometry +0+480 -composite \
  \( "$BUILD/mark.png" -background none \) -gravity northeast -geometry +48+48 -composite \
  -gravity north -fill "$DB" -font "$FONT" -pointsize 52 -annotate +0+380 "Hueman Bar" \
  "$BUILD/b4-tmp.png"
caption_bar "$BUILD/b4-tmp.png" "$BUILD/beat4.png" "Set your hours. Hueman follows them."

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