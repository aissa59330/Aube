# Changelog

## 1.0.0 — 2026-12

First public release under the name **Aube** (previously "Epure").

### Added
- English interface, following the system language or set in Settings › Appearance › Language
- Workspace shortcuts that follow the keyboard layout (AZERTY, QWERTY, Belgian…)
- `uninstall.sh`, with backup restore and optional package removal
- Installer: version checks, keyboard detection (`--azerty` / `--qwerty`), summary
- One-click scenes (Class, Gaming, Evening), timer next to the clock, focus session summary
- Timetable in the bar from an iCal link, with class countdown
- Bluetooth device battery and low-battery alert

### Changed
- Renamed from Epure to Aube: `qs -c Aube`, `~/.config/aube`, scripts `aube-*`.
  The installer moves existing Epure settings automatically.
