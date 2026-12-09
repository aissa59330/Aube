# Épure

Un bureau calme pour **Arch Linux + Hyprland**, fait avec Quickshell.
Barre fine flottante, lanceur, centre de contrôle, réglages graphiques et bascule automatique **jour / nuit**.

| Jour | Nuit |
|---|---|
| ![Bureau jour](screenshots/jour-bureau.png) | ![Bureau nuit](screenshots/nuit-bureau.png) |
| ![Lanceur jour](screenshots/jour-lanceur.png) | ![Lanceur nuit](screenshots/nuit-lanceur.png) |
| ![Centre de contrôle jour](screenshots/jour-centre-controle.png) | ![Centre de contrôle nuit](screenshots/nuit-centre-controle.png) |
| ![Réglages jour](screenshots/jour-reglages.png) | ![Réglages nuit](screenshots/nuit-reglages.png) |

## Installation

```bash
git clone https://github.com/aissa59330/epure.git
cd epure
./install.sh
```

Le script installe les paquets (`pacman`), sauvegarde ta config actuelle dans `~/.config/epure-backup-<date>`, puis copie le thème.
Déconnecte-toi et ouvre une session **Hyprland**.

## Raccourcis

| Touche | Action |
|---|---|
| `SUPER + Espace` / `SUPER + D` | Lanceur (applis, calcul, `/` fichiers) |
| `SUPER + V` | Presse-papiers |
| `SUPER + I` | Réglages |
| `SUPER + SHIFT + T` | Jour / nuit |
| `SUPER + Z` | Ancrer la fenêtre |
| `SUPER + O` | Mode concentration |
| `SUPER + Q` / `SUPER + Entrée` | Terminal (kitty) |
| `ALT + TAB` | Fenêtre précédente |

## Contenu

```
config/quickshell/Epure   le shell (barre, lanceur, notifs, réglages…)
config/hypr               hyprland.lua, hypridle.conf
config/epure              réglages par défaut
config/kitty, starship    terminal et invite
bin/                      scripts epure-* (thème, verrouillage, snap…)
wallpapers/               montagnes jour / nuit
```

## Prérequis

- Arch Linux à jour (Hyprland ≥ 0.56 avec config **Lua**, Quickshell ≥ 0.3)
- Écrans : mets ta config dans `~/.config/hypr/monitors.lua` (optionnel)
