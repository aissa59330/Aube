<div align="center">

🇬🇧 **English** | [🇫🇷 Français](README.fr.md)

# 🌄 Aube

**A calm desktop that follows the sun.**

*Requires Hyprland 0.56+ (Lua config) and Quickshell 0.3+ — Arch Linux*

<br>

[![Arch Linux](https://img.shields.io/badge/Arch_Linux-1793D1?style=for-the-badge&logo=archlinux&logoColor=white)](https://archlinux.org)
[![Hyprland](https://img.shields.io/badge/Hyprland-0.56+-5b6ee1?style=for-the-badge&logo=hyprland&logoColor=white)](https://hypr.land)
[![Quickshell](https://img.shields.io/badge/Quickshell-0.3+-8ea2ff?style=for-the-badge&logo=qt&logoColor=white)](https://quickshell.org)
<br>
[![Stars](https://img.shields.io/github/stars/aissa59330/Aube?style=for-the-badge&color=c46fb0&labelColor=141824)](https://github.com/aissa59330/Aube/stargazers)
[![Last commit](https://img.shields.io/github/last-commit/aissa59330/Aube?style=for-the-badge&color=5b6ee1&labelColor=141824)](https://github.com/aissa59330/Aube/commits/main)
[![MIT License](https://img.shields.io/badge/license-MIT-86d3a3?style=for-the-badge&labelColor=141824)](LICENSE)

<br>

<!-- DEMO: screenshots/demo.gif — 10 to 15 s, 1280 px wide, under 8 MB.
     Show: kitty, the launcher and the control center opening, then the day → night switch.
     Regenerate it with tools/record-demo.sh. -->
![Aube in action](screenshots/demo.gif)

![Aube, day and night](screenshots/banniere.png)

[**Install**](#2-install) · [**AirPods**](#-airpods-like-on-a-mac) · [**Gallery**](#-gallery) · [**Shortcuts**](#4-keyboard-shortcuts) · [**Customize**](#6-customize) · [**Uninstall**](#8-uninstall) · [**Troubleshooting**](#9-troubleshooting)

</div>

---

## ✨ Features

- 🎧 **AirPods like on a Mac**: battery of each earbud and the case, noise control (noise cancellation, adaptive, transparency), model-accurate icons
- 🔊 **Sound menu** in the bar: volume, output picker, and a headphone level meter in dB with the danger zone (like on iPhone)
- 🎤 **Synced lyrics** in the bar: double-click the song to swap its title for the lyrics, word by word (from [LRCLIB](https://lrclib.net), cached)
- 🌗 **Automatic day / night**: at 8 am and 7 pm the whole desktop switches (bar, wallpaper, terminal, GTK apps, lock screen)
- 🫧 **Slim floating bar** with blur, workspaces, clock, Wi-Fi, Bluetooth, sound and battery
- 🔍 **Launcher**: apps, built-in calculator and file search
- 📋 **Clipboard** with history
- 🎛️ **Control center**: Wi-Fi, Bluetooth, do not disturb, night light, power profiles, sound, brightness
- ⚙️ **Settings app** with search: accent, font, wallpaper, bar, animations, lock screen, display scaling… no file to edit
- 🌍 **English or French interface** (follows your system, or pick one)
- 🎨 **6 accent colors**: Periwinkle, Lagoon, Sage, Amber, Rose, Graphite
- 🪟 **Window snapping**, workspace overview, ALT+TAB
- 🎯 **Focus mode** with break reminders, end time and a session summary
- 🎬 **One-click scenes**: Class, Gaming, Evening (click again to undo everything)
- ⏱️ **Timer** next to the clock (right-click the clock)
- 📅 **Timetable** in the bar from any iCal link: next class, room, time left
- 🎮 **Automatic NVIDIA offload** for heavy apps on hybrid laptops
- 🔒 **Lock screen** that matches the theme
- 🔋 **Automatic eco mode** on battery
- 📊 **Task manager** in Settings, like on Windows: CPU and memory graphs, apps and background processes, End task
- 🌀 **Soft spring animations**

## 🎧 AirPods, like on a Mac

Click the sound icon in the bar: your AirPods appear, gently floating, with the battery of each earbud.
Switch between **noise cancellation**, **adaptive**, **transparency** and **off** in one click.

<div align="center">

![AirPods menu, day and night](screenshots/airpods-menu.png)

</div>

- 🔋 **Exact battery** of the left and right earbuds, and of the case when an earbud is inside (the last value is remembered)
- 🔇 **Noise control** synced both ways: press the stem and the menu follows
- 🎨 **The right icon** for AirPods, AirPods Pro and AirPods Max, even if you renamed them, in the bar, the volume popup and the Bluetooth lists
- ⌨️ **Shortcut-ready**: `qs -c Aube ipc call airpods cycle` toggles noise cancellation ↔ transparency

| Volume popup and bar, day | Night |
|---|---|
| ![AirPods volume popup, day](screenshots/jour-airpods-osd.png) | ![AirPods volume popup, night](screenshots/nuit-airpods-osd.png) |

<sub>Nothing to install: `aube-airpods` talks to the AirPods with Apple's accessory protocol, like an iPhone does (protocol documented by the <a href="https://github.com/librepods-org/librepods">LibrePods</a> project).</sub>

## 📸 Gallery

| Day | Night |
|---|---|
| ![Desktop, day](screenshots/jour-bureau.png) | ![Desktop, night](screenshots/nuit-bureau.png) |
| ![Launcher, day](screenshots/jour-lanceur.png) | ![Launcher, night](screenshots/nuit-lanceur.png) |
| ![Control center, day](screenshots/jour-centre-controle.png) | ![Control center, night](screenshots/nuit-centre-controle.png) |
| ![Settings, day](screenshots/jour-reglages.png) | ![Settings, night](screenshots/nuit-reglages.png) |

---

## Contents

1. [Requirements](#1-requirements)
2. [Install](#2-install)
3. [First start](#3-first-start)
4. [Keyboard shortcuts](#4-keyboard-shortcuts)
5. [Everyday use](#5-everyday-use)
6. [Customize](#6-customize)
7. [Update](#7-update)
8. [Uninstall](#8-uninstall)
9. [Troubleshooting](#9-troubleshooting)
10. [What's in the repo](#10-whats-in-the-repo)

---

## 1. Requirements

- An up-to-date **Arch Linux** (`sudo pacman -Syu`)
- A regular user with `sudo`
- `git`: `sudo pacman -S --needed git`

Minimum versions: **Hyprland 0.56** (Lua config) and **Quickshell 0.3**. Both are in the official repos, and the installer checks them.

## 2. Install

```bash
git clone https://github.com/aissa59330/Aube.git
cd Aube
./install.sh
```

| Option | What it does |
|---|---|
| `-y` | asks no questions |
| `--no-deps` | leaves packages alone (only copies the theme) |
| `--azerty` / `--qwerty` | forces the keyboard layout (detected otherwise) |

### What the script does

1. Installs the packages it needs with `pacman` (Hyprland, Quickshell, kitty, fonts…)
2. Checks the Hyprland and Quickshell versions
3. Detects your keyboard (AZERTY or QWERTY) for the workspace shortcuts
4. **Backs up** your current config to `~/.config/aube-backup-<date>/`
5. Copies the theme:

| What | Where |
|---|---|
| Quickshell shell | `~/.config/quickshell/Aube/` |
| Hyprland | `~/.config/hypr/hyprland.lua`, `hypridle.conf` |
| Settings | `~/.config/aube/` (never overwritten if they exist) |
| Terminal / prompt | `~/.config/kitty/kitty.conf`, `~/.config/starship.toml` |
| Scripts | `~/.local/bin/aube-*` |
| Wallpapers | `~/Pictures/Wallpapers/` |

## 3. First start

1. Log out.
2. In your login manager, pick the **Hyprland** session.
   No login manager? Type `Hyprland` in the TTY after logging in.
3. The bar shows up at the top. Press `SUPER + I` to open **Settings**.

For the starship prompt in the terminal, add this at the end of `~/.bashrc`:

```bash
eval "$(starship init bash)"
```

## 4. Keyboard shortcuts

`SUPER` = the Windows key.

### Shell

| Keys | Action |
|---|---|
| `SUPER + Space` / `SUPER + D` / `SUPER + R` | Launcher |
| `SUPER + V` | Clipboard |
| `SUPER + N` | Control center |
| `SUPER + I` | Settings |
| `SUPER + TAB` | Workspace overview |
| `SUPER + SHIFT + T` | Toggle day / night |
| `SUPER + O` | Focus mode |
| `SUPER + L` | Lock screen |

### Windows

| Keys | Action |
|---|---|
| `SUPER + Q` / `SUPER + Enter` | Terminal (kitty) |
| `SUPER + E` | Files (Nautilus) |
| `SUPER + C` | Close window |
| `SUPER + F` | Maximize |
| `SUPER + SHIFT + F` | Full screen |
| `SUPER + SHIFT + V` | Floating window |
| `SUPER + M` / `SUPER + SHIFT + M` | Minimize / bring back |
| `SUPER + Z` | Snap window (menu) |
| `SUPER + CTRL + arrows` | Snap left / right / top / bottom |
| `SUPER + arrows` | Move focus |
| `ALT + TAB` | Previous window |
| `SUPER + left / right click` | Move / resize |

### Workspaces

| Keys | Action |
|---|---|
| QWERTY: `SUPER + 1 … 0` | Go to workspace 1 to 10 |
| AZERTY: `SUPER + & é " ' ( - è _ ç à` | Go to workspace 1 to 10 |
| `SUPER + SHIFT + (same key)` | Send the window to that workspace |
| `SUPER + S` | Hidden "magic" workspace |
| `SUPER + scroll` | Next / previous workspace |

The keys follow the layout picked in Settings › Keyboard and mouse, live.

### Other

| Keys | Action |
|---|---|
| `Print` | Capture an area |
| `SHIFT + Print` | Capture the screen |
| `SUPER + SHIFT + ALT + Q` | Quit Hyprland |

Screenshots go to `~/Pictures/Screenshots/`.

## 5. Everyday use

- **Launcher**: type an app name, some math (`12*8`) or `/` to search files.
- **Day / night**: automatic at 8 am and 7 pm. In Settings › Appearance you can force *Day* or *Night*.
- **Language**: Settings › Appearance › Language (Auto, Français, English).
- **Timer**: right-click the clock. In the bar, middle-click = pause, scroll = ± 1 min.
- **Timetable**: paste an iCal link in Settings › Bar and notifications. During a class, the time left shows next to the clock.
- **Sleep**: screen dims at 4:30, locks at 5:00, turns off at 5:30, suspends at 15 min (on battery only).

## 6. Customize

Almost everything lives in the **Settings** window (`SUPER + I`, `Ctrl+F` to search): accent color, font, wallpaper, bar, animations, lock screen, scaling…
Your choices are saved in `~/.config/aube/settings.json` and `~/.config/aube/hypr.lua`.

### Screens

Put your monitor setup in `~/.config/hypr/monitors.lua`, for example:

```lua
hl.monitor({ output = "eDP-1",    mode = "1920x1080@60", position = "0x0",    scale = 1 })
hl.monitor({ output = "HDMI-A-1", mode = "1920x1080@60", position = "1920x0", scale = 1 })
```

List your screens with `hyprctl monitors`. Without this file, Hyprland picks for you.

### Keyboard

Settings › Keyboard and mouse › Layout (FR, US, BE, CH, CA). Workspace shortcuts follow automatically.

### Wallpaper

Pick one in Settings › Appearance. Otherwise the `mountains-jour.png` / `mountains-nuit.png` wallpapers are used.

### Default apps

At the top of `~/.config/hypr/hyprland.lua`:

```lua
local terminal    = "kitty"
local fileManager = "nautilus"
```

## 7. Update

```bash
cd Aube
git pull
./install.sh --no-deps
```

Your settings (`~/.config/aube/`) are kept.

## 8. Uninstall

```bash
./uninstall.sh
```

It removes the theme files and offers to restore your last backup (`~/.config/aube-backup-<date>/`).
Use `-y` to skip questions, `--purge-deps` to also offer removing the packages Aube installed.

## 9. Troubleshooting

| Problem | Fix |
|---|---|
| No bar | Run `qs -c Aube` in a terminal and read the error |
| Hyprland config error | Check your version: `hyprctl version` (≥ 0.56) |
| No wallpaper | `aube-theme wall` |
| Day / night stuck | `aube-theme sync` |
| No Wi-Fi in the control center | `sudo systemctl enable --now NetworkManager` |
| No power profiles | `sudo systemctl enable --now power-profiles-daemon` |
| Empty lock screen | `aube-lock` to rebuild it |
| `aube-theme` not found | Add `~/.local/bin` to your `PATH` |

Found a bug? [Open an issue](https://github.com/aissa59330/Aube/issues/new/choose) with `hyprctl version`, `qs --version` and the output of `qs -c Aube`.

## 10. What's in the repo

```
install.sh / uninstall.sh  install, uninstall
config/quickshell/Aube     the shell (bar, launcher, notifications, settings…)
config/hypr                hyprland.lua, hypridle.conf
config/aube                default settings
config/kitty               terminal
config/starship.toml       terminal prompt
bin/                       scripts (day/night, lock screen, snapping…)
tools/record-demo.sh       records the README demo
wallpapers/                mountains, day / night
screenshots/               README screenshots
```

## 🙏 Credits

- [Hyprland](https://hypr.land): the compositor
- [Quickshell](https://quickshell.org): the QML shell toolkit
- [awww](https://github.com/LGFae/swww): wallpaper transitions
- [Papirus](https://github.com/PapirusDevelopmentTeam/papirus-icon-theme) and [Inter](https://rsms.me/inter/): icons and font

---

<div align="center">

If you like Aube, leave a ⭐!

Released under the [MIT](LICENSE) license: use it, change it, share it.

</div>
