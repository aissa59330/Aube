#!/usr/bin/env bash
# Records screenshots/demo.gif for the README, hands-free.
#
#   tools/record-demo.sh
#
# Needs: wf-recorder, ffmpeg, jq (sudo pacman -S --needed wf-recorder ffmpeg jq), Aube running.
# Your user name is hidden (prompt and control center).
# It moves to an empty workspace, switches the interface to English, turns on "do not disturb", hides the timetable from the bar,
# then plays: kitty → launcher → control center → day/night switch. Everything is put back after.
# Clear your notifications first if you don't want them in the control center shot.
set -euo pipefail

HERE="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$HERE/screenshots/demo.gif"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}/aube/settings.json"
TMP="$(mktemp -d)"

for c in wf-recorder ffmpeg hyprctl jq qs; do
  command -v "$c" >/dev/null || { echo "Missing: $c (sudo pacman -S --needed wf-recorder ffmpeg jq)"; exit 1; }
done

ipc() { qs -c Aube ipc call "$@" >/dev/null 2>&1 || true; }
setting() { jq -c --arg k "$1" '.[$k] // empty' "$CFG" 2>/dev/null || true; }
focus_ws() { hyprctl dispatch "hl.dsp.focus({ workspace = $1 })" >/dev/null; }

ws_before="$(hyprctl activeworkspace -j | jq -r .id)"
empty="$(( $(hyprctl workspaces -j | jq '[.[].id | select(. > 0)] | max') + 1 ))"
mon="$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name')"
dnd_before="$(setting dnd)"; name_before="$(setting displayName)"; lang_before="$(setting lang)"; edt_before="$(setting barEdt)"; timer_before="$(setting edtTimer)"
theme_toggled=0; kitty_pid=""; rec_pid=""

restore() {
  if [ -n "$rec_pid" ]; then kill -INT "$rec_pid" 2>/dev/null || true; fi
  if [ -n "$kitty_pid" ]; then kill "$kitty_pid" 2>/dev/null || true; fi
  if [ "$theme_toggled" = 1 ]; then sh "$HOME/.local/bin/aube-theme" toggle >/dev/null 2>&1 || true; fi
  ipc config set dnd "${dnd_before:-false}"
  ipc config set displayName "${name_before:-\"\"}"
  ipc config set lang "${lang_before:-\"auto\"}"
  ipc config set barEdt "${edt_before:-true}"
  ipc config set edtTimer "${timer_before:-true}"
  focus_ws "$ws_before" || true
  rm -rf -- "$TMP"
}
trap restore EXIT

ipc config set dnd true
ipc config set displayName '"aube"'   # keep your user name out of the video
ipc config set lang '"en"'   # README is in English
ipc config set barEdt false
ipc config set edtTimer false
focus_ws "$empty"
sleep 1

echo "Recording $mon…"
wf-recorder -o "$mon" -f "$TMP/raw.mp4" >/dev/null 2>&1 &
rec_pid=$!
sleep 1.5
# prompt without the user name
# shellcheck disable=SC2016
sed 's/\$username//' "${XDG_CONFIG_HOME:-$HOME/.config}/starship.toml" > "$TMP/starship.toml" 2>/dev/null || true
STARSHIP_CONFIG="$TMP/starship.toml" setsid kitty --directory "$HOME" >/dev/null 2>&1 &
kitty_pid=$!
sleep 2.5
ipc launcher toggle;  sleep 1.2
ipc launcher search "fire"; sleep 1.8
ipc launcher toggle;  sleep 0.8
ipc cc toggle;        sleep 2.8
ipc cc toggle;        sleep 0.6
kill "$kitty_pid" 2>/dev/null || true; kitty_pid=""; sleep 1.2
sh "$HOME/.local/bin/aube-theme" toggle >/dev/null 2>&1
theme_toggled=1
sleep 3.5
kill -INT "$rec_pid"; wait "$rec_pid" 2>/dev/null || true; rec_pid=""

echo "Making the GIF…"
F="fps=15,scale=1280:-1:flags=lanczos"
ffmpeg -loglevel error -y -i "$TMP/raw.mp4" -vf "$F,palettegen=stats_mode=diff" "$TMP/pal.png"
ffmpeg -loglevel error -y -i "$TMP/raw.mp4" -i "$TMP/pal.png" -lavfi "${F}[x];[x][1:v]paletteuse=dither=bayer:bayer_scale=5" "$OUT"
size=$(( $(stat -c %s "$OUT") / 1024 ))
echo "Saved $OUT (${size} KB)"
[ "$size" -lt 8192 ] || echo "Over 8 MB: lower fps or scale in this script."
