<div align="center">

# 🌄 Aube

**Un bureau calme qui suit le soleil.**
*Hyprland · Quickshell · Arch Linux*

<br>

[![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=archlinux&logoColor=white)](https://archlinux.org)
[![Hyprland](https://img.shields.io/badge/Hyprland-0.56+-5b6ee1?style=for-the-badge&logo=hyprland&logoColor=white)](https://hypr.land)
[![Quickshell](https://img.shields.io/badge/Quickshell-0.3+-8ea2ff?style=for-the-badge&logo=qt&logoColor=white)](https://quickshell.org)
<br>
[![Stars](https://img.shields.io/github/stars/aissa59330/aube?style=for-the-badge&color=c46fb0&labelColor=141824)](https://github.com/aissa59330/aube/stargazers)
[![Dernier commit](https://img.shields.io/github/last-commit/aissa59330/aube?style=for-the-badge&color=5b6ee1&labelColor=141824&label=mis%20%C3%A0%20jour)](https://github.com/aissa59330/aube/commits/main)
[![Taille](https://img.shields.io/github/repo-size/aissa59330/aube?style=for-the-badge&color=8ea2ff&labelColor=141824&label=taille)](https://github.com/aissa59330/aube)
[![Licence MIT](https://img.shields.io/badge/licence-MIT-86d3a3?style=for-the-badge&labelColor=141824)](LICENSE)

<br>

![Aube, jour et nuit](screenshots/banniere.png)

[**Installation**](#2-installation) · [**Galerie**](#-galerie) · [**Raccourcis**](#4-raccourcis-clavier) · [**Personnalisation**](#6-personnalisation) · [**Dépannage**](#9-dépannage)

</div>

---

## ✨ Fonctionnalités

- 🌗 **Jour / nuit automatique** : à 8 h et 19 h, tout le bureau change (barre, fond, terminal, applis GTK, verrouillage)
- 🫧 **Barre fine flottante** avec flou, bureaux, horloge, Wi-Fi, Bluetooth, son et batterie
- 🔍 **Lanceur** : applis, calculatrice intégrée et recherche de fichiers
- 📋 **Presse-papiers** avec historique
- 🎛️ **Centre de contrôle** : Wi-Fi, Bluetooth, ne pas déranger, lumière nocturne, profils d'énergie, son, luminosité
- ⚙️ **Réglages graphiques** : accent, police, fond, barre, animations, verrouillage, échelle d'écran… sans toucher un fichier
- 🎨 **6 couleurs d'accent** : Pervenche, Lagon, Sauge, Ambre, Rose, Graphite
- 🪟 **Ancrage des fenêtres**, vue d'ensemble des bureaux, ALT+TAB
- 🎯 **Mode concentration** avec rappels de pause, heure de fin et résumé de séance
- 🎬 **Scènes en un clic** : Cours, Jeu, Soir (un second clic remet tout comme avant)
- ⏱️ **Minuteur** à côté de l'heure (clic droit sur l'heure)
- 📅 **Emploi du temps** dans la barre : prochain cours, salle, temps restant du cours
- 🎮 **Carte NVIDIA automatique** pour les applis gourmandes (portables hybrides)
- 🔒 **Écran de verrouillage** assorti au thème
- 🔋 **Mode éco** automatique sur batterie
- 🌀 **Animations à ressort** douces

## 📸 Galerie

| Jour | Nuit |
|---|---|
| ![Bureau jour](screenshots/jour-bureau.png) | ![Bureau nuit](screenshots/nuit-bureau.png) |
| ![Lanceur jour](screenshots/jour-lanceur.png) | ![Lanceur nuit](screenshots/nuit-lanceur.png) |
| ![Centre de contrôle jour](screenshots/jour-centre-controle.png) | ![Centre de contrôle nuit](screenshots/nuit-centre-controle.png) |
| ![Réglages jour](screenshots/jour-reglages.png) | ![Réglages nuit](screenshots/nuit-reglages.png) |

---

## Sommaire

1. [Prérequis](#1-prérequis)
2. [Installation](#2-installation)
3. [Premier démarrage](#3-premier-démarrage)
4. [Raccourcis clavier](#4-raccourcis-clavier)
5. [Utilisation](#5-utilisation)
6. [Personnalisation](#6-personnalisation)
7. [Mise à jour](#7-mise-à-jour)
8. [Désinstaller / revenir en arrière](#8-désinstaller--revenir-en-arrière)
9. [Dépannage](#9-dépannage)
10. [Contenu du dépôt](#10-contenu-du-dépôt)

---

## 1. Prérequis

- **Arch Linux** à jour (`sudo pacman -Syu`)
- Un utilisateur normal avec `sudo`
- `git` : `sudo pacman -S --needed git`
- Clavier **AZERTY** par défaut (voir [Clavier QWERTY](#clavier-qwerty))

Versions minimales : **Hyprland 0.56** (config en Lua) et **Quickshell 0.3**. Les deux sont dans les dépôts officiels.

## 2. Installation

```bash
git clone https://github.com/aissa59330/aube.git
cd aube
./install.sh
```

| Option | Effet |
|---|---|
| `-y` | ne pose aucune question |
| `--no-deps` | ne touche pas aux paquets (copie seulement le thème) |

### Ce que fait le script

1. Installe les paquets nécessaires avec `pacman` (Hyprland, Quickshell, kitty, polices…)
2. Propose d'activer `power-profiles-daemon` et `bluetooth`
3. **Sauvegarde** ta config actuelle dans `~/.config/epure-backup-<date>/`
4. Copie le thème :

| Élément | Destination |
|---|---|
| Shell Quickshell | `~/.config/quickshell/Epure/` |
| Hyprland | `~/.config/hypr/hyprland.lua`, `hypridle.conf` |
| Réglages | `~/.config/epure/` (jamais écrasés s'ils existent) |
| Terminal / invite | `~/.config/kitty/kitty.conf`, `~/.config/starship.toml` |
| Scripts | `~/.local/bin/epure-*`, `mac-*` |
| Fonds d'écran | `~/Pictures/Wallpapers/` |

> Le nom interne du thème est `Epure` (commande `qs -c Epure`, scripts `epure-*`). C'est normal.

## 3. Premier démarrage

1. Déconnecte-toi.
2. Dans ton gestionnaire de connexion, choisis la session **Hyprland**.
   Sans gestionnaire de connexion : tape `Hyprland` dans le TTY après t'être connecté.
3. La barre apparaît en haut. Appuie sur `SUPER + I` pour ouvrir les **Réglages**.

Pour l'invite starship dans le terminal, ajoute à la fin de `~/.bashrc` :

```bash
eval "$(starship init bash)"
```

## 4. Raccourcis clavier

`SUPER` = touche Windows.

### Shell

| Touche | Action |
|---|---|
| `SUPER + Espace` / `SUPER + D` / `SUPER + R` | Lanceur |
| `SUPER + V` | Presse-papiers |
| `SUPER + N` | Centre de contrôle |
| `SUPER + I` | Réglages |
| `SUPER + TAB` | Vue d'ensemble des bureaux |
| `SUPER + SHIFT + T` | Basculer jour / nuit |
| `SUPER + O` | Mode concentration |
| `SUPER + L` | Verrouiller l'écran |

### Fenêtres

| Touche | Action |
|---|---|
| `SUPER + Q` / `SUPER + Entrée` | Terminal (kitty) |
| `SUPER + E` | Fichiers (Nautilus) |
| `SUPER + C` | Fermer la fenêtre |
| `SUPER + F` | Agrandir |
| `SUPER + SHIFT + F` | Plein écran |
| `SUPER + SHIFT + V` | Fenêtre flottante |
| `SUPER + M` / `SUPER + SHIFT + M` | Réduire / ramener |
| `SUPER + Z` | Ancrer la fenêtre (menu) |
| `SUPER + CTRL + flèches` | Ancrer à gauche / droite / haut / bas |
| `SUPER + flèches` | Changer de fenêtre |
| `ALT + TAB` | Fenêtre précédente |
| `SUPER + clic gauche / droit` | Déplacer / redimensionner |

### Bureaux

| Touche | Action |
|---|---|
| `SUPER + & é " ' ( - è _ ç à` | Aller au bureau 1 à 10 |
| `SUPER + SHIFT + (même touche)` | Envoyer la fenêtre sur ce bureau |
| `SUPER + S` | Bureau caché « magic » |
| `SUPER + molette` | Bureau suivant / précédent |

### Divers

| Touche | Action |
|---|---|
| `Impr` | Capture d'une zone |
| `SHIFT + Impr` | Capture de l'écran |
| `SUPER + SHIFT + ALT + Q` | Quitter Hyprland |

Captures enregistrées dans `~/Pictures/Screenshots/`.

## 5. Utilisation

- **Lanceur** : tape le nom d'une appli, un calcul (`12*8`) ou `/` pour chercher un fichier.
- **Jour / nuit** : automatique à 8 h et 19 h. Dans Réglages › Apparence tu peux forcer *Jour* ou *Nuit*.
  Le changement s'applique à la barre, au fond d'écran, à kitty, aux applis GTK et à l'écran de verrouillage.
- **Minuteur** : clic droit sur l'heure. Dans la barre, clic milieu = pause, molette = ± 1 min.
- **Emploi du temps** : colle un lien iCal dans Réglages › Barre et notifications, ou télécharge le `.ics` de ton ENT
  (`Edt*.ics` dans Téléchargements est repris tout seul).
  Étudiant UPHF : `bin/epure-edt` le télécharge chaque matin. Identifiant dans `~/.config/epure/edt-user`,
  mot de passe dans le trousseau (`secret-tool store --label="CAS UPHF" service epure-cas`), puis
  `systemctl --user enable --now epure-edt.timer`.
- **Mise en veille** : écran assombri à 4 min 30, verrouillé à 5 min, éteint à 5 min 30, veille à 15 min (sur batterie seulement).

## 6. Personnalisation

Presque tout se règle dans la fenêtre **Réglages** (`SUPER + I`) : couleur d'accent, police, fond d'écran, barre, animations, écran de verrouillage, mise à l'échelle…
Ces choix sont enregistrés dans `~/.config/epure/settings.json` et `~/.config/epure/hypr.lua`.

### Écrans

Mets ta config d'écrans dans `~/.config/hypr/monitors.lua`, par exemple :

```lua
hl.monitor({ output = "eDP-1",    mode = "1920x1080@60", position = "0x0",    scale = 1 })
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60", position = "1920x0", scale = 1 })
```

Liste tes écrans avec `hyprctl monitors`. Sans ce fichier, Hyprland choisit tout seul.

### Clavier QWERTY

1. Dans Réglages › Clavier et souris, choisis la disposition `us` (ou remplace `kb_layout = "fr"` dans `~/.config/epure/hypr.lua`).
2. Dans `~/.config/hypr/hyprland.lua`, remplace la liste `local azerty = { ... }` par :

```lua
local azerty = { "1", "2", "3", "4", "5", "6", "7", "8", "9", "0" }
```

### Fond d'écran

Choisis-le dans Réglages › Apparence. Sinon, les fonds `mountains-jour.png` / `mountains-nuit.png` sont utilisés.

### Applis par défaut

En haut de `~/.config/hypr/hyprland.lua` :

```lua
local terminal    = "kitty"
local fileManager = "nautilus"
```

## 7. Mise à jour

```bash
cd aube
git pull
./install.sh --no-deps
```

Tes réglages (`~/.config/epure/`) sont conservés.

## 8. Désinstaller / revenir en arrière

Ta config d'avant est dans `~/.config/epure-backup-<date>/`. Pour la remettre :

```bash
B=~/.config/epure-backup-<date>     # remplace <date>
cp -r "$B"/. ~/.config/
```

Pour supprimer le thème :

```bash
rm -rf ~/.config/quickshell/Epure ~/.config/epure
rm -f ~/.local/bin/epure-* ~/.local/bin/mac-dpms ~/.local/bin/mac-suspend ~/.local/bin/mac-unminimize ~/.local/bin/mountains-wallpaper.py
```

## 9. Dépannage

| Problème | Solution |
|---|---|
| Pas de barre | Lance `qs -c Epure` dans un terminal et lis l'erreur |
| Erreur de config Hyprland | Vérifie ta version : `hyprctl version` (≥ 0.56) |
| Pas de fond d'écran | `epure-theme wall` |
| Jour / nuit bloqué | `epure-theme sync` |
| Wi-Fi absent du centre de contrôle | `sudo systemctl enable --now NetworkManager` |
| Profils d'énergie absents | `sudo systemctl enable --now power-profiles-daemon` |
| Écran de verrouillage vide | `epure-lock` pour le régénérer |
| `epure-theme` introuvable | Ajoute `~/.local/bin` à ton `PATH` |

## 10. Contenu du dépôt

```
install.sh                 installeur
config/quickshell/Epure    le shell (barre, lanceur, notifs, réglages…)
config/hypr                hyprland.lua, hypridle.conf
config/epure               réglages par défaut
config/kitty               terminal
config/starship.toml       invite du terminal
bin/                       scripts (thème jour/nuit, verrouillage, ancrage…)
wallpapers/                montagnes jour / nuit
screenshots/               captures du README
```

## 🙏 Remerciements

- [Hyprland](https://hypr.land) : le compositeur
- [Quickshell](https://quickshell.org) : le shell en QML
- [awww](https://github.com/LGFae/swww) : les transitions de fond d'écran
- [Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme) et [Inter](https://rsms.me/inter/) : icônes et police

---

<div align="center">

Si Aube te plaît, laisse une ⭐ !

</div>

<div align="center">

Distribué sous licence [MIT](LICENSE) : libre à toi de l'utiliser, le modifier et le partager.

</div>
