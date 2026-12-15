pragma Singleton
// Mode éco automatique : sur batterie et sous le seuil choisi (20 % par défaut), le système s'allège tout seul.
//   profil « Économie », pas de flou ni d'ombres, animations coupées. Tout revient au branchement.
//   Rien n'est écrit dans les réglages : c'est un état temporaire.
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower

Singleton {
    id: e
    readonly property var dev: UPower.displayDevice
    readonly property bool hasBattery: dev !== null && dev.isPresent
    readonly property real pct: !hasBattery ? 1 : (dev.percentage <= 1 ? dev.percentage : dev.percentage / 100)
    readonly property bool onBattery: hasBattery && UPower.onBattery
    readonly property int threshold: Config.s.ecoAt || 20
    // test : qs -c Aube ipc call eco force true
    property bool forced: false
    // on garde le mode actif jusqu'au branchement (pas d'aller-retour autour du seuil)
    property bool latched: false
    // Au lancement, la batterie est souvent lue à 0 % avant que UPower ait la vraie valeur :
    // on attend quelques secondes (et un pourcentage non nul) avant de décider quoi que ce soit.
    property bool ready: false
    Timer { running: true; interval: 4000; onTriggered: { e.ready = true; if (!e.want) e.restore(); } }
    // l'utilisateur a quitté le mode éco à la main (tuile Énergie) : on ne le relance pas avant le prochain branchement
    property bool dismissed: false
    function dismiss() { forced = false; dismissed = true; }
    readonly property bool want: forced || (ready && !dismissed && Config.s.ecoAuto !== false && onBattery && pct > 0.005
                                            && (latched || pct * 100 <= threshold))
    property bool active: false
    // le profil d'avant est gardé dans un fichier : il survit à un rechargement du shell ou à un redémarrage
    readonly property string saved: Quickshell.env("HOME") + "/.cache/aube/eco-profile"

    onWantChanged: apply()
    onOnBatteryChanged: if (!onBattery) { latched = false; dismissed = false; }

    function apply() {
        if (want === active) return;
        active = want;
        if (active) {
            Qt.callLater(() => e.latched = e.onBattery);   // après coup : évite une boucle de liaison sur « want »
            // retient le profil actuel (sauf s'il est déjà « économie »), puis passe en économie
            Quickshell.execDetached(["sh", "-c", "mkdir -p \"$(dirname \"$1\")\"; p=$(powerprofilesctl get); "
                + "[ \"$p\" != power-saver ] && printf %s \"$p\" > \"$1\"; powerprofilesctl set power-saver", "sh", saved]);
            Quickshell.execDetached(["hyprctl", "eval",
                "hl.config({ decoration = { blur = { enabled = false }, shadow = { enabled = false } }, animations = { enabled = false } })"]);
            Quickshell.execDetached(["notify-send", "-a", Tr.s("Énergie"), "-i", "battery-caution",
                Tr.s("Mode éco activé"), Tr.s("Batterie à ") + Math.round(pct * 100) + Tr.s(" % : flou, ombres et animations coupés jusqu'au branchement.")]);
        } else restore();
    }
    // remet le profil d'avant (s'il y en a un de gardé) et les effets choisis dans les réglages
    function restore() {
        Quickshell.execDetached(["sh", "-c", "[ -s \"$1\" ] && powerprofilesctl set \"$(cat \"$1\")\"; rm -f \"$1\"", "sh", saved]);
        Quickshell.execDetached(["hyprctl", "eval",
            "hl.config({ decoration = { blur = { enabled = " + Config.s.blur + " }, shadow = { enabled = " + Config.s.shadow
            + " } }, animations = { enabled = " + Config.s.animations + " } })"]);
    }

    IpcHandler {
        target: "eco"
        function force(on: bool): void { e.forced = on; }
    }
}
