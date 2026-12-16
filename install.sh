#!/usr/bin/env bash
# Aube installer for Arch Linux
#
#   git clone https://github.com/aissa59330/Aube && cd aube && ./install.sh
#
# Options:
#   --no-deps   do not install packages
#   -y, --yes   do not ask anything
#   --azerty    French AZERTY keyboard (default: detected)
#   --qwerty    US QWERTY keyboard (default: detected)
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}"
BIN="$HOME/.local/bin"
WALL="$HOME/Pictures/Wallpapers"
BACKUP="$CFG/aube-backup-$(date +%Y%m%d-%H%M%S)"
MIN_HYPR="0.56"
MIN_QS="0.3"
DEPS=1; YES=0; LAYOUT=""
for a in "$@"; do
  case "$a" in
    --no-deps) DEPS=0 ;;
    -y|--yes) YES=1 ;;
    --azerty) LAYOUT=fr ;;
    --qwerty) LAYOUT=us ;;
    -h|--help) sed -n '2,10p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Unknown option: $a (see --help)"; exit 1 ;;
  esac
done

say()  { printf '\033[1;34m::\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m!!\033[0m %s\n' "$*"; }
ask()  { [ "$YES" = 1 ] && return 0; read -rp "$1 [Y/n] " r; [[ ! "$r" =~ ^[nN] ]]; }
# version_ge 0.56.2 0.56 → true
version_ge() { [ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -1)" = "$2" ]; }

command -v pacman >/dev/null || { echo "This installer is made for Arch Linux (pacman)."; exit 1; }

PKGS=(
  hyprland hyprlock hypridle hyprpolkitagent xdg-desktop-portal-hyprland
  quickshell awww
  kitty nautilus starship
  grim slurp jq cliphist wl-clipboard brightnessctl playerctl wireplumber libnotify xdg-utils glib2
  power-profiles-daemon networkmanager bluez bluez-utils libsecret
  python python-pillow python-numpy python-dbus python-gobject
  inter-font ttf-jetbrains-mono ttf-jetbrains-mono-nerd noto-fonts noto-fonts-emoji
  papirus-icon-theme adwaita-icon-theme adwaita-cursors
)

# ── packages ──
if [ "$DEPS" = 1 ]; then
  say "Installing packages (sudo pacman)…"
  NC=(); [ "$YES" = 1 ] && NC=(--noconfirm)
  sudo pacman -S --needed "${NC[@]}" "${PKGS[@]}"
  if ask "Enable power-profiles-daemon and bluetooth?"; then
    sudo systemctl enable --now power-profiles-daemon.service bluetooth.service || true
  fi
fi

# ── minimum versions ──
hv="$( (Hyprland --version 2>/dev/null || hyprctl version 2>/dev/null) | grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -1 || true)"
qv="$( (qs --version 2>/dev/null || true) | grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | head -1 || true)"
if [ -z "$hv" ]; then warn "Hyprland not found: install it first (or run without --no-deps)."
elif ! version_ge "$hv" "$MIN_HYPR"; then
  warn "Hyprland $hv is too old: Aube needs $MIN_HYPR or newer (Lua config). Update with: sudo pacman -Syu"; exit 1
fi
if [ -z "$qv" ]; then warn "Quickshell not found: install it first (or run without --no-deps)."
elif ! version_ge "$qv" "$MIN_QS"; then
  warn "Quickshell $qv is too old: Aube needs $MIN_QS or newer. Update with: sudo pacman -Syu"; exit 1
fi

# ── keyboard layout: fr (AZERTY), be, ch, ca, us… ──
if [ -z "$LAYOUT" ]; then
  LAYOUT="$(localectl status 2>/dev/null | sed -n 's/.*X11 Layout: *\([a-z]*\).*/\1/p' | head -1 || true)"
  [ -n "$LAYOUT" ] || LAYOUT="${XKB_DEFAULT_LAYOUT:-}"
  LAYOUT="${LAYOUT%%,*}"
  case "$LAYOUT" in fr|be|ch|ca|us) ;; "") LAYOUT=us ;; *) LAYOUT=us ;; esac
  if [ "$YES" = 0 ]; then
    read -rp "Keyboard layout: fr (AZERTY) or us (QWERTY)? [$LAYOUT] " r
    case "$r" in fr|azerty|AZERTY) LAYOUT=fr ;; us|qwerty|QWERTY) LAYOUT=us ;; esac
  fi
fi

# ── backup ──
say "Backing up your current files to $BACKUP"
mkdir -p "$BACKUP"
for p in quickshell/Aube quickshell/Epure hypr/hyprland.lua hypr/hypridle.conf hypr/hyprlock.conf kitty/kitty.conf starship.toml aube epure; do
  if [ -e "$CFG/$p" ]; then mkdir -p "$BACKUP/$(dirname "$p")"; cp -a "$CFG/$p" "$BACKUP/$p"; fi
done

# ── migration from the old name (Epure) ──
if [ -d "$CFG/epure" ] && [ ! -d "$CFG/aube" ]; then
  say "Moving your settings from ~/.config/epure to ~/.config/aube"
  mv "$CFG/epure" "$CFG/aube"
  for f in "$CFG/aube"/*.lua; do if [ -f "$f" ]; then sed -i 's/epure/aube/g' "$f"; fi; done
fi
if [ -d "$CACHE/epure" ] && [ ! -d "$CACHE/aube" ]; then mv "$CACHE/epure" "$CACHE/aube"; fi
rm -rf "$CFG/quickshell/Epure"
old_timer=0
if systemctl --user is-enabled epure-edt.timer >/dev/null 2>&1; then
  old_timer=1; systemctl --user disable --now epure-edt.timer >/dev/null 2>&1 || true
fi
rm -f "$CFG/systemd/user/epure-edt.service" "$CFG/systemd/user/epure-edt.timer"
# timetable password: copied to the new keyring entry, never shown
if command -v secret-tool >/dev/null && ! secret-tool lookup service aube-cas >/dev/null 2>&1 \
   && secret-tool lookup service epure-cas >/dev/null 2>&1; then
  secret-tool lookup service epure-cas | secret-tool store --label="CAS UPHF (Aube)" service aube-cas && \
    secret-tool clear service epure-cas || true
fi

# ── files ──
say "Copying files"
mkdir -p "$CFG/quickshell" "$CFG/hypr" "$CFG/kitty" "$CFG/aube" "$CFG/systemd/user" "$BIN" "$WALL"
rm -rf "$CFG/quickshell/Aube"
cp -r "$HERE/config/quickshell/Aube" "$CFG/quickshell/Aube"
cp "$HERE/config/hypr/hyprland.lua" "$HERE/config/hypr/hypridle.conf" "$CFG/hypr/"
cp "$HERE/config/kitty/kitty.conf" "$CFG/kitty/"
cp "$HERE/config/starship.toml" "$CFG/starship.toml"
if [ ! -f "$CFG/aube/hypr.lua" ]; then
  sed -e "s/kb_layout = \"fr\"/kb_layout = \"$LAYOUT\"/" -e "s/rows\[\"fr\"\]/rows[\"$LAYOUT\"]/" \
    "$HERE/config/aube/hypr.lua" > "$CFG/aube/hypr.lua"
fi
# older settings file without the workspace keys: add them, for the layout it already uses
if ! grep -q '^local rows = {' "$CFG/aube/hypr.lua"; then
  cur="$(sed -n 's/.*kb_layout = "\([a-z]*\)".*/\1/p' "$CFG/aube/hypr.lua" | head -1)"
  sed -n '/^local rows = {/,$p' "$HERE/config/aube/hypr.lua" | sed "s/rows\[\"fr\"\]/rows[\"${cur:-$LAYOUT}\"]/" >> "$CFG/aube/hypr.lua"
fi
[ -f "$CFG/aube/settings.json" ] || printf '{\n    "kbLayout": "%s"\n}\n' "$LAYOUT" > "$CFG/aube/settings.json"
[ -f "$CFG/aube/mode" ] || echo jour > "$CFG/aube/mode"
install -m755 "$HERE"/bin/* "$BIN/"
# old script names
rm -f "$BIN"/epure-* "$BIN/mac-dpms" "$BIN/mac-suspend" "$BIN/mac-unminimize"
# optional timetable download (UPHF): installed, not enabled
cp "$HERE"/config/systemd/user/* "$CFG/systemd/user/"
systemctl --user daemon-reload >/dev/null 2>&1 || true
[ "$old_timer" = 1 ] && systemctl --user enable --now aube-edt.timer >/dev/null 2>&1 || true
cp -n "$HERE"/wallpapers/*.png "$WALL/" 2>/dev/null || true

# kitty, GTK and lock screen colors
sh "$BIN/aube-theme" jour >/dev/null 2>&1 || true

say "Done!"
cat <<EOF

  Hyprland   ${hv:-not found}      Quickshell  ${qv:-not found}
  Keyboard   $LAYOUT
  Backup     $BACKUP

  • Log out, then pick the Hyprland session.
  • Screens: create ~/.config/hypr/monitors.lua (otherwise automatic).
  • Shortcuts: SUPER+Space launcher · SUPER+I settings · SUPER+SHIFT+T day/night
  • Uninstall: ./uninstall.sh
EOF
case ":$PATH:" in *":$BIN:"*) ;; *) echo "  • Add $BIN to your PATH to run the aube-* commands yourself." ;; esac
