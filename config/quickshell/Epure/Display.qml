pragma Singleton
// Mise à l'échelle des écrans, comme « Affichage › Échelle » sous Windows.
//   Les choix proposés tombent juste sur la définition de l'écran (pas de flou ni de pixels coupés).
//   Après un changement : 15 s pour confirmer, sinon retour à l'ancienne échelle.
//   L'échelle gardée est écrite dans ~/.config/epure/hypr.lua (Config.monitorLua) et survit aux redémarrages.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: d
    property var monitors: []          // sortie de « hyprctl monitors -j »
    property var pending: null         // { name, prev, next } en attente de confirmation
    property int left: 0               // secondes avant retour automatique

    function refresh() { mon.running = true; }
    Process {
        id: mon
        command: ["hyprctl", "monitors", "-j"]
        stdout: StdioCollector { onStreamFinished: { try { d.monitors = JSON.parse(text); } catch (e) {} } }
    }
    Component.onCompleted: refresh()

    // échelles possibles : la taille logique doit rester entière
    function options(m) {
        var all = [1, 1.2, 1.25, 1.5, 1.6, 1.75, 2], out = [];
        for (var i = 0; i < all.length; i++) {
            var s = all[i], w = m.width / s, h = m.height / s;
            if (Math.abs(w - Math.round(w)) < 0.01 && Math.abs(h - Math.round(h)) < 0.01 && h >= 600) out.push(s);
        }
        if (out.indexOf(m.scale) < 0 && m.scale > 0) { out.push(m.scale); out.sort(); }
        return out;
    }
    // recommandation : d'après la densité de pixels (environ 112 points par pouce à 100 %)
    function dpi(m) { return m.physicalWidth > 0 ? m.width / (m.physicalWidth / 25.4) : 96; }
    function recommended(m) {
        var want = dpi(m) / 112, best = 1, opts = options(m);
        for (var i = 0; i < opts.length; i++) if (Math.abs(opts[i] - want) < Math.abs(best - want)) best = opts[i];
        return best;
    }
    function label(s) { return Math.round(s * 100) + " %"; }
    function inches(m) {
        if (!(m.physicalWidth > 0)) return "";
        var dg = Math.sqrt(m.physicalWidth * m.physicalWidth + m.physicalHeight * m.physicalHeight) / 25.4;
        return dg.toFixed(1).replace(".", ",") + " pouces";
    }

    function spec(m, s) {
        return "hl.monitor({ output = \"" + m.name + "\", mode = \"" + m.width + "x" + m.height + "@" + m.refreshRate.toFixed(2)
            + "\", position = \"" + m.x + "x" + m.y + "\", scale = " + s + " })";
    }
    function apply(m, s) {
        Quickshell.execDetached(["hyprctl", "eval", spec(m, s)]);
        later.restart();
    }
    Timer { id: later; interval: 600; onTriggered: d.refresh() }

    // changement demandé depuis les Réglages
    function setScale(m, s) {
        if (Math.abs(s - m.scale) < 0.001) return;
        var prev = pending && pending.name === m.name ? pending.prev : m.scale;
        pending = { name: m.name, prev: prev, next: s, m: m };
        left = 15;
        tick.restart();
        apply(m, s);
    }
    function keep() {
        if (!pending) return;
        var all = Object.assign({}, Config.s.monitorScales || {});
        var m = pending.m;
        all[m.name] = { mode: m.width + "x" + m.height + "@" + m.refreshRate.toFixed(2), position: m.x + "x" + m.y, scale: pending.next };
        pending = null; tick.stop();
        Config.set("monitorScales", all);
    }
    function revert() {
        if (!pending) return;
        var p = pending;
        pending = null; tick.stop();
        apply(p.m, p.prev);
    }
    Timer {
        id: tick
        interval: 1000; repeat: true
        onTriggered: { d.left--; if (d.left <= 0) d.revert(); }
    }
}
