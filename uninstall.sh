#!/usr/bin/env bash
# Aube uninstaller: removes the files installed by install.sh and can restore your last backup.
#
# Options:
#   -y, --yes       do not ask anything (restores the last backup if there is one)
#   --purge-deps    also offer to remove the packages installed by Aube (listed first, asked separately)
set -euo pipefail

CFG="${XDG_CONFIG_HOME:-$HOME/.config}"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}"
BIN="$HOME/.local/bin"
YES=0; PURGE=0
for a in "$@"; do
  case "$a" in
    -y|--yes) YES=1 ;;
    --purge-deps) PURGE=1 ;;
    -h|--help) sed -n '2,6p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
    *) echo "Unknown option: $a (see --help)"; exit 1 ;;
  esac
done

say() { printf '\033[1;34m::\033[0m %s\n' "$*"; }
ask() { [ "$YES" = 1 ] && return 0; read -rp "$1 [y/N] " r; [[ "$r" =~ ^[yYoO] ]]; }

FILES=(
  "$CFG/quickshell/Aube" "$CFG/aube" "$CACHE/aube"
  "$CFG/hypr/hyprland.lua" "$CFG/hypr/hypridle.conf" "$CFG/hypr/hyprlock.conf"
  "$CFG/kitty/kitty.conf" "$CFG/kitty/monarch-theme.conf" "$CFG/starship.toml"
  "$CFG/systemd/user/aube-edt.service" "$CFG/systemd/user/aube-edt.timer"
)
SCRIPTS=(aube-airpods aube-lyrics aube-tasks aube-level aube-alttab aube-dpms aube-edt aube-lock aube-lock-status aube-snap aube-suspend aube-theme aube-unminimize
         mountains-wallpaper.py nvidia-run)

echo "This removes Aube's files:"
for f in "${FILES[@]}"; do if [ -e "$f" ]; then echo "  $f"; fi; done
echo "  $BIN/{$(IFS=,; echo "${SCRIPTS[*]}")}"
echo "Your wallpapers in ~/Pictures/Wallpapers are kept."
ask "Continue?" || { echo "Nothing changed."; exit 0; }

systemctl --user disable --now aube-edt.timer >/dev/null 2>&1 || true
for f in "${FILES[@]}"; do rm -rf -- "$f"; done
for s in "${SCRIPTS[@]}"; do rm -f -- "$BIN/$s"; done
systemctl --user daemon-reload >/dev/null 2>&1 || true
if command -v secret-tool >/dev/null && secret-tool lookup service aube-cas >/dev/null 2>&1; then
  # kept with -y: only removed when you say so
  if [ "$YES" = 0 ] && ask "Also forget the timetable password saved in the keyring?"; then secret-tool clear service aube-cas || true; fi
fi

# last backup made by install.sh
last="$(find "$CFG" -maxdepth 1 -type d -name 'aube-backup-*' 2>/dev/null | sort | tail -1 || true)"
if [ -n "$last" ] && ask "Restore your previous config from $last?"; then
  say "Restoring $last"
  cp -a "$last"/. "$CFG"/
  # a backup of the old Epure name is not restored as Aube
  rm -rf "$CFG/quickshell/Aube" "$CFG/aube"
fi

if [ "$PURGE" = 1 ]; then
  PKGS=(quickshell awww hyprlock hypridle hyprpolkitagent cliphist starship inter-font ttf-jetbrains-mono-nerd papirus-icon-theme)
  echo "Packages Aube installed that you may not need anymore:"
  printf '  %s\n' "${PKGS[@]}"
  echo "(Hyprland, kitty, NetworkManager and other system packages are left alone.)"
  if ask "Remove these packages with pacman?"; then
    # shellcheck disable=SC2046
    sudo pacman -Rns $(pacman -Qq "${PKGS[@]}" 2>/dev/null) || true
  fi
fi

say "Aube is uninstalled. Log out to leave the session."
