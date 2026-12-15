#!/usr/bin/env bash
# Aube : installeur pour Arch Linux
#
#   git clone https://github.com/aissa59330/aube && cd aube && ./install.sh
#
# Options :
#   --no-deps   ne pas installer les paquets
#   -y          ne rien demander
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
CFG="${XDG_CONFIG_HOME:-$HOME/.config}"
BIN="$HOME/.local/bin"
WALL="$HOME/Pictures/Wallpapers"
BACKUP="$CFG/epure-backup-$(date +%Y%m%d-%H%M%S)"
DEPS=1; YES=0
for a in "$@"; do case "$a" in --no-deps) DEPS=0 ;; -y|--yes) YES=1 ;; esac; done

say()  { printf '\033[1;34m::\033[0m %s\n' "$*"; }
ask()  { [ "$YES" = 1 ] && return 0; read -rp "$1 [O/n] " r; [[ ! "$r" =~ ^[nN] ]]; }

command -v pacman >/dev/null || { echo "Ce script est prévu pour Arch Linux (pacman)."; exit 1; }

PKGS=(
  hyprland hyprlock hypridle hyprpolkitagent xdg-desktop-portal-hyprland
  quickshell awww
  kitty nautilus starship
  grim slurp jq cliphist wl-clipboard brightnessctl playerctl wireplumber libnotify xdg-utils glib2
  power-profiles-daemon networkmanager bluez bluez-utils
  python python-pillow python-numpy
  inter-font ttf-jetbrains-mono ttf-jetbrains-mono-nerd noto-fonts noto-fonts-emoji
  papirus-icon-theme adwaita-icon-theme adwaita-cursors
)

if [ "$DEPS" = 1 ]; then
  say "Installation des paquets (sudo pacman)…"
  NC=(); [ "$YES" = 1 ] && NC=(--noconfirm)
  sudo pacman -S --needed "${NC[@]}" "${PKGS[@]}"
  if ask "Activer power-profiles-daemon et bluetooth ?"; then
    sudo systemctl enable --now power-profiles-daemon.service bluetooth.service || true
  fi
fi

say "Sauvegarde de l'existant dans $BACKUP"
mkdir -p "$BACKUP"
for p in quickshell/Epure hypr/hyprland.lua hypr/hypridle.conf hypr/hyprlock.conf kitty/kitty.conf starship.toml epure; do
  [ -e "$CFG/$p" ] && { mkdir -p "$BACKUP/$(dirname "$p")"; cp -a "$CFG/$p" "$BACKUP/$p"; }
done

say "Copie des fichiers"
mkdir -p "$CFG/quickshell" "$CFG/hypr" "$CFG/kitty" "$CFG/epure" "$BIN" "$WALL"
rm -rf "$CFG/quickshell/Epure"
cp -r "$HERE/config/quickshell/Epure" "$CFG/quickshell/Epure"
cp "$HERE/config/hypr/hyprland.lua" "$HERE/config/hypr/hypridle.conf" "$CFG/hypr/"
cp "$HERE/config/kitty/kitty.conf" "$CFG/kitty/"
cp "$HERE/config/starship.toml" "$CFG/starship.toml"
[ -f "$CFG/epure/hypr.lua" ] || cp "$HERE/config/epure/hypr.lua" "$CFG/epure/hypr.lua"
[ -f "$CFG/epure/mode" ]     || echo jour > "$CFG/epure/mode"
install -m755 "$HERE"/bin/* "$BIN/"
mkdir -p "$CFG/systemd/user" && cp "$HERE"/config/systemd/user/* "$CFG/systemd/user/"   # emploi du temps UPHF (non activé)
cp -n "$HERE"/wallpapers/*.png "$WALL/" 2>/dev/null || true

# couleurs kitty, GTK, écran de verrouillage
sh "$BIN/epure-theme" jour >/dev/null 2>&1 || true

say "Terminé !"
cat <<EOF

  • Déconnecte-toi puis choisis la session Hyprland.
  • Écrans : crée ~/.config/hypr/monitors.lua (sinon réglage auto).
  • Raccourcis : SUPER+Espace lanceur · SUPER+I réglages · SUPER+SHIFT+T jour/nuit
  • Ton ancienne config est dans : $BACKUP
EOF
