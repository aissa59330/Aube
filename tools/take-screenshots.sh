#!/usr/bin/env bash
# Retakes the README screenshots, hands-free.
#
#   tools/take-screenshots.sh
#
# Needs: grim, jq, python-pillow, Aube running. Connect your AirPods first for the AirPods shots.
# Your user name, timetable and notifications are kept out of the pictures; the interface is switched
# to English (the README is in English). Everything is put back after.
set -euo pipefail

HERE="$(cd "$(dirname "$0")/.." && pwd)"
OUT="$HERE/screenshots"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}/aube/settings.json"
TMP="$(mktemp -d)"

for c in grim hyprctl jq qs python3; do
  command -v "$c" >/dev/null || { echo "Missing: $c"; exit 1; }
done

ipc() { qs -c Aube ipc call "$@" 2>/dev/null || true; }
setting() { jq -c --arg k "$1" '.[$k] // empty' "$CFG" 2>/dev/null || true; }
focus_ws() { hyprctl dispatch "hl.dsp.focus({ workspace = $1 })" >/dev/null; }

ws_before="$(hyprctl activeworkspace -j | jq -r .id)"
empty="$(( $(hyprctl workspaces -j | jq '[.[].id | select(. > 0)] | max') + 1 ))"
mon="$(hyprctl monitors -j | jq -r '.[] | select(.focused) | .name')"
dnd_before="$(setting dnd)"; name_before="$(setting displayName)"; lang_before="$(setting lang)"
edt_before="$(setting barEdt)"; timer_before="$(setting edtTimer)"

restore() {
  ipc popup toggle "" >/dev/null
  sh "$HOME/.local/bin/aube-theme" sync >/dev/null 2>&1 || true
  ipc config set dnd "${dnd_before:-false}" >/dev/null
  ipc config set displayName "${name_before:-\"\"}" >/dev/null
  ipc config set lang "${lang_before:-\"auto\"}" >/dev/null
  ipc config set barEdt "${edt_before:-true}" >/dev/null
  ipc config set edtTimer "${timer_before:-true}" >/dev/null
  focus_ws "$ws_before" || true
  rm -rf -- "$TMP"
}
trap restore EXIT

ipc config set dnd true >/dev/null
ipc config set displayName '"aube"' >/dev/null
ipc config set lang '"en"' >/dev/null
ipc config set barEdt false >/dev/null
ipc config set edtTimer false >/dev/null
focus_ws "$empty"
sleep 1.5

shot() { grim -o "$mon" "$TMP/$1.png"; }
pods="$(ipc airpods get)"

for m in jour nuit; do
  sh "$HOME/.local/bin/aube-theme" "$m" >/dev/null 2>&1; sleep 3
  shot "$m-bureau"
  ipc launcher toggle >/dev/null; sleep 1.2; shot "$m-lanceur"; ipc launcher toggle >/dev/null; sleep 0.6
  ipc cc toggle >/dev/null; sleep 1.6; shot "$m-centre-controle"; ipc cc toggle >/dev/null; sleep 0.6
  ipc settings open apparence >/dev/null; sleep 1.6; shot "$m-reglages"; ipc settings close >/dev/null; sleep 0.6
  ipc popup toggle sound >/dev/null; sleep 2; shot "$m-son"; ipc popup toggle sound >/dev/null; sleep 0.6
  if [ -n "$pods" ]; then
    # pastille de volume : on monte puis redescend de 1 %
    wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%+; sleep 0.7; shot "$m-osd"; wpctl set-volume @DEFAULT_AUDIO_SINK@ 1%-; sleep 1.6
  fi
done

echo "Cropping…"
python3 -I - "$TMP" "$OUT" "${pods:+1}" <<'EOF'
import sys
from PIL import Image
tmp, out, pods = sys.argv[1], sys.argv[2], sys.argv[3] == "1" if len(sys.argv) > 3 else False
for m in ("jour", "nuit"):
    for n in ("bureau", "lanceur", "reglages"):
        Image.open(f"{tmp}/{m}-{n}.png").save(f"{out}/{m}-{n}.png", optimize=True)
    im = Image.open(f"{tmp}/{m}-centre-controle.png")
    # juste sous les curseurs (les notifications et le lecteur restent hors champ)
    im.crop((0, 0, im.width, int(im.height * 0.615))).save(f"{out}/{m}-centre-controle.png", optimize=True)
if pods:
    # menu Son avec les AirPods, jour et nuit côte à côte
    crops = []
    for m in ("jour", "nuit"):
        im = Image.open(f"{tmp}/{m}-son.png")
        w = im.width
        crops.append(im.crop((w - 520, 0, w, 1000)))
    both = Image.new("RGB", (1040, 1000))
    both.paste(crops[0], (0, 0)); both.paste(crops[1], (520, 0))
    both.save(f"{out}/airpods-menu.png", optimize=True)
    # pastille de volume + barre (icône AirPods et batterie)
    for m in ("jour", "nuit"):
        im = Image.open(f"{tmp}/{m}-osd.png")
        im.crop((560, 0, im.width, 120)).save(f"{out}/{m}-airpods-osd.png", optimize=True)
EOF
echo "Saved to $OUT"
