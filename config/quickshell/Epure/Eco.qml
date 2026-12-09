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
    // test : qs -c Epure ipc call eco force true
    property bool forced: false
    // on garde le mode actif jusqu'au branchement (pas d'aller-retour autour du seuil)
    property bool latched: false
    readonly property bool want: forced || (Config.s.ecoAuto !== false && onBattery && (latched || pct * 100 <= threshold))
    property bool active: false
    property string prevProfile: ""

    onWantChanged: apply()
    onOnBatteryChanged: if (!onBattery) latched = false
    Component.onCompleted: apply()

    function apply() {
        if (want === active) return;
        active = want;
        if (active) {
            Qt.callLater(() => e.latched = e.onBattery);   // après coup : évite une boucle de liaison sur « want »
            profProc.running = true;          // retient le profil actuel puis passe en économie
            Quickshell.execDetached(["hyprctl", "eval",
                "hl.config({ decoration = { blur = { enabled = false }, shadow = { enabled = false } }, animations = { enabled = false } })"]);
            Quickshell.execDetached(["notify-send", "-a", "Énergie", "-i", "battery-caution",
                "Mode éco activé", "Batterie à " + Math.round(pct * 100) + " % : flou, ombres et animations coupés jusqu'au branchement."]);
        } else {
            if (prevProfile) Quickshell.execDetached(["powerprofilesctl", "set", prevProfile]);
            prevProfile = "";
            Quickshell.execDetached(["hyprctl", "eval",
                "hl.config({ decoration = { blur = { enabled = " + Config.s.blur + " }, shadow = { enabled = " + Config.s.shadow
                + " } }, animations = { enabled = " + Config.s.animations + " } })"]);
        }
    }
    Process {
        id: profProc
        command: ["powerprofilesctl", "get"]
        stdout: StdioCollector {
            onStreamFinished: {
                var p = text.trim();
                if (!e.active) return;              // déjà sorti du mode éco entre-temps
                if (p && p !== "power-saver") e.prevProfile = p;
                Quickshell.execDetached(["powerprofilesctl", "set", "power-saver"]);
            }
        }
    }

    IpcHandler {
        target: "eco"
        function force(on: bool): void { e.forced = on; }
    }
}
