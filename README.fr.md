<div align="center">

[🇬🇧 English](README.md) | 🇫🇷 **Français**

# 🌄 Aube

**Un bureau calme qui suit le soleil.**

*Nécessite Hyprland 0.56+ (config en Lua) et Quickshell 0.3+ — Arch Linux*

<br>

[![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=archlinux&logoColor=white)](https://archlinux.org)
[![Hyprland](https://img.shields.io/badge/Hyprland-0.56+-5b6ee1?style=for-the-badge&logo=hyprland&logoColor=white)](https://hypr.land)
[![Quickshell](https://img.shields.io/badge/Quickshell-0.3+-8ea2ff?style=for-the-badge&logo=qt&logoColor=white)](https://quickshell.org)
<br>
[![Stars](https://img.shields.io/github/stars/aissa59330/Aube?style=for-the-badge&color=c46fb0&labelColor=141824)](https://github.com/aissa59330/Aube/stargazers)
[![Dernier commit](https://img.shields.io/github/last-commit/aissa59330/Aube?style=for-the-badge&color=5b6ee1&labelColor=141824&label=mis%20%C3%A0%20jour)](https://github.com/aissa59330/Aube/commits/main)
[![Licence MIT](https://img.shields.io/badge/licence-MIT-86d3a3?style=for-the-badge&labelColor=141824)](LICENSE)

<br>

<!-- DÉMO : screenshots/demo.gif — 10 à 15 s, 1280 px de large, moins de 8 Mo.
     Montre : ouverture de kitty, du lanceur et du centre de contrôle, puis la bascule jour → nuit.
     À régénérer avec tools/record-demo.sh. -->
![Aube en action](screenshots/demo.gif)

![Aube, jour et nuit](screenshots/banniere.png)

[**Installation**](#2-installation) · [**AirPods**](#-airpods-comme-sur-mac) · [**Galerie**](#-galerie) · [**Raccourcis**](#4-raccourcis-clavier) · [**Personnalisation**](#6-personnalisation) · [**Désinstaller**](#8-désinstaller) · [**Dépannage**](#9-dépannage)

</div>

---

## ✨ Fonctionnalités

- 🎧 **AirPods comme sur Mac** : batterie de chaque écouteur et du boîtier, contrôle du bruit (réduction, adaptatif, transparence), icône du bon modèle
- 🔊 **Menu Son** dans la barre : volume, choix de la sortie, et niveau sonore du casque en dB avec la zone dangereuse (comme sur iPhone)
- 🎤 **Paroles synchronisées** dans la barre : double-clic sur la musique pour remplacer le titre par les paroles, mot par mot (via [LRCLIB](https://lrclib.net), en cache)
- 🌗 **Jour / nuit automatique** : à 8 h et 19 h, tout le bureau change (barre, fond, terminal, applis GTK, verrouillage)
- 🫧 **Barre fine flottante** avec flou, bureaux, horloge, Wi-Fi, Bluetooth, son et batterie
- 🔍 **Lanceur** : applis, calculatrice intégrée et recherche de fichiers
- 📋 **Presse-papiers** avec historique
- 🎛️ **Centre de contrôle** : Wi-Fi, Bluetooth, ne pas déranger, lumière nocturne, profils d'énergie, son, luminosité
- ⚙️ **Réglages graphiques** avec recherche : accent, police, fond, barre, animations, verrouillage, échelle d'écran…
- 🌍 **Interface en français ou en anglais** (selon le système, ou au choix)
- 🎨 **6 couleurs d'accent** : Pervenche, Lagon, Sauge, Ambre, Rose, Graphite
- 🪟 **Ancrage des fenêtres**, vue d'ensemble des bureaux, ALT+TAB
- 🎯 **Mode concentration** avec rappels de pause, heure de fin et résumé de séance
- 🎬 **Scènes en un clic** : Cours, Jeu, Soir (un second clic remet tout comme avant)
- ⏱️ **Minuteur** à côté de l'heure (clic droit sur l'heure)
- 📅 **Emploi du temps** dans la barre (lien iCal) : prochain cours, salle, temps restant
- 🎮 **Carte NVIDIA automatique** pour les applis gourmandes (portables hybrides)
- 🔒 **Écran de verrouillage** assorti au thème
- 🔋 **Mode éco** automatique sur batterie
- 📊 **Gestionnaire des tâches** dans les Réglages, comme sur Windows : courbes processeur et mémoire, applis et processus en arrière-plan, Fin de tâche
- 🌀 **Animations à ressort** douces

## 🎧 AirPods, comme sur Mac

Clique sur l'icône de son dans la barre : tes AirPods apparaissent en flottant doucement, avec la batterie de chaque écouteur.
Passe de la **réduction de bruit** à l'**adaptatif**, à la **transparence** ou à **désactivé** en un clic.

<div align="center">

![Menu AirPods, jour et nuit](screenshots/airpods-menu.png)

</div>

- 🔋 **Batterie exacte** des écouteurs gauche et droit, et du boîtier quand un écouteur est dedans (la dernière valeur est retenue)
- 🔇 **Contrôle du bruit** synchronisé dans les deux sens : un appui sur la tige et le menu suit
- 🎨 **La bonne icône** pour AirPods, AirPods Pro et AirPods Max, même renommés : barre, pastille de volume et listes Bluetooth
- ⌨️ **Prêt pour un raccourci** : `qs -c Aube ipc call airpods cycle` passe de la réduction à la transparence

| Pastille de volume et barre, jour | Nuit |
|---|---|
| ![Pastille de volume AirPods, jour](screenshots/jour-airpods-osd.png) | ![Pastille de volume AirPods, nuit](screenshots/nuit-airpods-osd.png) |

<sub>Rien à installer : `aube-airpods` parle aux AirPods avec le protocole d'accessoire d'Apple, comme un iPhone (protocole documenté par le projet <a href="https://github.com/librepods-org/librepods">LibrePods</a>).</sub>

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
8. [Désinstaller](#8-désinstaller)
9. [Dépannage](#9-dépannage)
10. [Contenu du dépôt](#10-contenu-du-dépôt)

---

## 1. Prérequis

- **Arch Linux** à jour (`sudo pacman -Syu`)
- Un utilisateur normal avec `sudo`
- `git` : `sudo pacman -S --needed git`

Versions minimales : **Hyprland 0.56** (config en Lua) et **Quickshell 0.3**. Les deux sont dans les dépôts officiels ; l'installeur vérifie les versions.

## 2. Installation

```bash
git clone https://github.com/aissa59330/Aube.git
cd Aube
./install.sh
```

| Option | Effet |
|---|---|
| `-y` | ne pose aucune question |
| `--no-deps` | ne touche pas aux paquets (copie seulement le thème) |
| `--azerty` / `--qwerty` | force la disposition du clavier (sinon détectée) |

### Ce que fait le script

1. Installe les paquets nécessaires avec `pacman` (Hyprland, Quickshell, kitty, polices…)
2. Vérifie les versions de Hyprland et Quickshell
3. Détecte ton clavier (AZERTY ou QWERTY) pour les raccourcis des bureaux
4. **Sauvegarde** ta config actuelle dans `~/.config/aube-backup-<date>/`
5. Copie le thème :

| Élément | Destination |
|---|---|
| Shell Quickshell | `~/.config/quickshell/Aube/` |
| Hyprland | `~/.config/hypr/hyprland.lua`, `hypridle.conf` |
| Réglages | `~/.config/aube/` (jamais écrasés s'ils existent) |
| Terminal / invite | `~/.config/kitty/kitty.conf`, `~/.config/starship.toml` |
| Scripts | `~/.local/bin/aube-*` |
| Fonds d'écran | `~/Pictures/Wallpapers/` |

> Tu avais l'ancienne version « Epure » ? L'installeur déplace tes réglages vers `~/.config/aube` et supprime les anciens scripts.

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
| AZERTY : `SUPER + & é " ' ( - è _ ç à` | Aller au bureau 1 à 10 |
| QWERTY : `SUPER + 1 … 0` | Aller au bureau 1 à 10 |
| `SUPER + SHIFT + (même touche)` | Envoyer la fenêtre sur ce bureau |
| `SUPER + S` | Bureau caché « magic » |
| `SUPER + molette` | Bureau suivant / précédent |

Les touches suivent la disposition choisie dans Réglages › Clavier et souris, sans redémarrer.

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
- **Langue** : Réglages › Apparence › Langue (Auto, Français, English).
- **Minuteur** : clic droit sur l'heure. Dans la barre, clic milieu = pause, molette = ± 1 min.
- **Emploi du temps** : colle un lien iCal dans Réglages › Barre et notifications, ou télécharge le `.ics` de ton école
  (`Edt*.ics` dans Téléchargements est repris tout seul).
  Étudiant UPHF : choisis « UPHF » dans la même page et entre ton identifiant ENT ; le mot de passe est rangé chiffré
  dans le trousseau du système (jamais dans un fichier) et l'emploi du temps se met à jour chaque matin.
- **Mise en veille** : écran assombri à 4 min 30, verrouillé à 5 min, éteint à 5 min 30, veille à 15 min (sur batterie seulement).

## 6. Personnalisation

Presque tout se règle dans la fenêtre **Réglages** (`SUPER + I`, `Ctrl+F` pour chercher) : couleur d'accent, police, fond d'écran, barre, animations, écran de verrouillage, mise à l'échelle…
Ces choix sont enregistrés dans `~/.config/aube/settings.json` et `~/.config/aube/hypr.lua`.

### Écrans

Mets ta config d'écrans dans `~/.config/hypr/monitors.lua`, par exemple :

```lua
hl.monitor({ output = "eDP-1",    mode = "1920x1080@60", position = "0x0",    scale = 1 })
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60", position = "1920x0", scale = 1 })
```

Liste tes écrans avec `hyprctl monitors`. Sans ce fichier, Hyprland choisit tout seul.

### Clavier

Réglages › Clavier et souris › Disposition (FR, US, BE, CH, CA). Les raccourcis des bureaux suivent automatiquement.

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
cd Aube
git pull
./install.sh --no-deps
```

Tes réglages (`~/.config/aube/`) sont conservés.

## 8. Désinstaller

```bash
./uninstall.sh
```

Le script supprime les fichiers du thème et propose de remettre ta dernière sauvegarde (`~/.config/aube-backup-<date>/`).
`-y` pour ne rien demander, `--purge-deps` pour proposer aussi de retirer les paquets installés par Aube.

## 9. Dépannage

| Problème | Solution |
|---|---|
| Pas de barre | Lance `qs -c Aube` dans un terminal et lis l'erreur |
| Erreur de config Hyprland | Vérifie ta version : `hyprctl version` (≥ 0.56) |
| Pas de fond d'écran | `aube-theme wall` |
| Jour / nuit bloqué | `aube-theme sync` |
| Wi-Fi absent du centre de contrôle | `sudo systemctl enable --now NetworkManager` |
| Profils d'énergie absents | `sudo systemctl enable --now power-profiles-daemon` |
| Écran de verrouillage vide | `aube-lock` pour le régénérer |
| `aube-theme` introuvable | Ajoute `~/.local/bin` à ton `PATH` |

Un bug ? [Ouvre une issue](https://github.com/aissa59330/Aube/issues/new/choose) avec `hyprctl version`, `qs --version` et la sortie de `qs -c Aube`.

## 10. Contenu du dépôt

```
install.sh / uninstall.sh  installer, désinstaller
config/quickshell/Aube     le shell (barre, lanceur, notifs, réglages…)
config/hypr                hyprland.lua, hypridle.conf
config/aube                réglages par défaut
config/kitty               terminal
config/starship.toml       invite du terminal
bin/                       scripts (thème jour/nuit, verrouillage, ancrage…)
tools/record-demo.sh       enregistre la démo animée du README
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

Distribué sous licence [MIT](LICENSE) : libre à toi de l'utiliser, le modifier et le partager.

</div>
