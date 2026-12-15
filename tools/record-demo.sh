#!/usr/bin/env bash
# Records screenshots/demo.gif for the README.
#
#   tools/record-demo.sh [seconds]     (default 15)
#
# Needs: wf-recorder, ffmpeg (sudo pacman -S wf-recorder ffmpeg)
# Before: close private windows. The script switches to an empty workspace and turns on
# "do not disturb" so no notification shows up, then puts both back at the end.
# While it records: open kitty (SUPER+Enter), the launcher (SUPER+Space), the control
# center (SUPER+N), then switch day/night (SUPER+SHIFT+T).
set -euo pipefail

SECS="${1:-15}"
HERE="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$HERE/screenshots/demo.gif"
TMP="$(mktemp -d)"
trap 'rm -rf -- "$TMP"' EXIT

for c in wf-recorder ffmpeg hyprctl jq; do
  command -v "$c" >/dev/null || { echo "Missing: $c (sudo pacman -S wf-recorder ffmpeg jq)"; exit 1; }
done

ws_before="$(hyprctl activeworkspace -j | jq -r .id)"
dnd_before="$(jq -r '.dnd // false' "${XDG_CONFIG_HOME:-$HOME/.config}/aube/settings.json" 2>/dev/null || echo false)"
empty="$(( $(hyprctl workspaces -j | jq '[.[].id] | max') + 1 ))"
mon="$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name')"

restore() {
  hyprctl dispatch workspace "$ws_before" >/dev/null || true
  [ "$dnd_before" = true ] || qs -c Aube ipc call config set dnd false >/dev/null 2>&1 || true
}
trap 'restore; rm -rf -- "$TMP"' EXIT

qs -c Aube ipc call config set dnd true >/dev/null 2>&1 || true
hyprctl dispatch workspace "$empty" >/dev/null
echo "Recording $mon for $SECS s in 3…"; sleep 1; echo "2…"; sleep 1; echo "1…"; sleep 1
timeout --signal=INT "$SECS" wf-recorder -o "$mon" -f "$TMP/raw.mp4" >/dev/null 2>&1 || true
restore

echo "Making the GIF…"
F="fps=15,scale=1280:-1:flags=lanczos"
ffmpeg -loglevel error -y -i "$TMP/raw.mp4" -vf "$F,palettegen=stats_mode=diff" "$TMP/pal.png"
ffmpeg -loglevel error -y -i "$TMP/raw.mp4" -i "$TMP/pal.png" -lavfi "$F[x];[x][1:v]paletteuse=dither=bayer:bayer_scale=5" "$OUT"
size=$(( $(stat -c %s "$OUT") / 1024 / 1024 ))
echo "Saved $OUT (${size} MB)"
[ "$size" -lt 8 ] || echo "Over 8 MB: record fewer seconds, or lower fps / scale in this script."
