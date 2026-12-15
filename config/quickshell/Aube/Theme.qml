pragma Singleton
// Couleurs et mouvement du thème Aube.
// Le mode (jour / nuit) est lu dans ~/.config/aube/mode, écrit par ~/.local/bin/aube-theme.
// Les couleurs glissent en douceur d'un mode à l'autre ; toutes les animations passent par ms() et les ressorts ci-dessous.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: t
    property string mode: "jour"
    readonly property bool dark: mode === "nuit"

    readonly property string font: Config.s.font || Tr.s("Inter")
    readonly property string mono: Tr.s("JetBrains Mono")

    // ── mouvement ──
    readonly property bool anim: Config.s.animations && !Eco.active   // coupées aussi en mode éco
    function ms(d) { return Math.round(d * Config.ui); }
    readonly property int fast: ms(160)      // survols, petits changements d'état
    readonly property int med: ms(320)       // ouvertures, déplacements
    readonly property int slow: ms(560)      // entrées de scène, transitions de page
    readonly property int fade: ms(900)      // jour ↔ nuit
    // ressorts (SpringAnimation) : plus « springK » est grand, plus c'est vif ; damping faible = rebond
    readonly property real springK: !anim ? 1000 : (Config.s.animSpeed === "lente" ? 2.6 : (Config.s.animSpeed === "rapide" ? 6 : 4))
    readonly property real springSoft: 0.32
    readonly property real springBouncy: 0.2

    // ── couleurs cibles ──
    readonly property color _bar:     dark ? Qt.rgba(16/255, 19/255, 32/255, Config.s.barOpacity) : Qt.rgba(1, 1, 1, Config.s.barOpacity)
    readonly property color _barLine: dark ? Qt.rgba(1, 1, 1, 0.08) : Qt.rgba(1, 1, 1, 0.70)
    readonly property color _barFg:   dark ? "#e8eaf4" : "#1c2233"
    readonly property color _barDim:  dark ? "#8a90a8" : "#6d7488"
    readonly property color _win:     dark ? "#141824" : "#fbfaf8"
    readonly property color _win2:    dark ? "#1a1f2e" : "#f1efeb"
    readonly property color _fg:      dark ? "#dfe3f0" : "#1f2433"
    readonly property color _dim:     dark ? "#8b92ab" : "#5f6475"   // texte secondaire : contraste ≥ 4,5:1 (avant #7b8091 = 3,8:1)
    readonly property color _line:    dark ? "#252b3c" : "#e6e3dd"
    readonly property color _accent:  dark ? Config.accentInfo.night : Config.accentInfo.day
    readonly property color _accent2: dark ? Config.accentInfo.night2 : Config.accentInfo.day2
    readonly property color _card:    dark ? "#1a1f2e" : "#ffffff"
    readonly property color _ok:      dark ? "#7fd8a6" : "#2f9e6b"
    readonly property color _warn:    dark ? "#f0c07a" : "#d08a2e"
    readonly property color _red:     dark ? "#f08a8f" : "#d9545b"

    // ── couleurs animées (à utiliser partout) ──
    property color bar: _bar
    property color barLine: _barLine
    property color barFg: _barFg
    property color barDim: _barDim
    property color win: _win
    property color win2: _win2
    property color fg: _fg
    property color dim: _dim
    property color line: _line
    property color accent: _accent
    property color accent2: _accent2
    property color card: _card
    property color ok: _ok
    property color warn: _warn
    property color red: _red
    Behavior on bar { ColorAnimation { duration: t.fade; easing.type: Easing.InOutQuad } }
    Behavior on barLine { ColorAnimation { duration: t.fade; easing.type: Easing.InOutQuad } }
    Behavior on barFg { ColorAnimation { duration: t.fade; easing.type: Easing.InOutQuad } }
    Behavior on barDim { ColorAnimation { duration: t.fade; easing.type: Easing.InOutQuad } }
    Behavior on win { ColorAnimation { duration: t.fade; easing.type: Easing.InOutQuad } }
    Behavior on win2 { ColorAnimation { duration: t.fade; easing.type: Easing.InOutQuad } }
    Behavior on fg { ColorAnimation { duration: t.fade; easing.type: Easing.InOutQuad } }
    Behavior on dim { ColorAnimation { duration: t.fade; easing.type: Easing.InOutQuad } }
    Behavior on line { ColorAnimation { duration: t.fade; easing.type: Easing.InOutQuad } }
    Behavior on accent { ColorAnimation { duration: t.med * 2; easing.type: Easing.InOutQuad } }
    Behavior on accent2 { ColorAnimation { duration: t.med * 2; easing.type: Easing.InOutQuad } }
    Behavior on card { ColorAnimation { duration: t.fade; easing.type: Easing.InOutQuad } }
    Behavior on ok { ColorAnimation { duration: t.fade } }
    Behavior on warn { ColorAnimation { duration: t.fade } }
    Behavior on red { ColorAnimation { duration: t.fade } }
    readonly property color hover:    dark ? Qt.rgba(1, 1, 1, 0.05) : Qt.rgba(0, 0, 0, 0.04)
    readonly property color soft:     Qt.rgba(accent.r, accent.g, accent.b, dark ? 0.18 : 0.12)

    FileView {
        path: Quickshell.env("HOME") + "/.config/aube/mode"
        watchChanges: true
        onFileChanged: reload()
        onLoaded: t.mode = text().trim() === "nuit" ? "nuit" : "jour"
    }
}
