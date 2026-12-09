pragma Singleton
// Carte graphique automatique : le bureau tourne sur le GPU AMD (la NVIDIA dort et économise la batterie),
// et les applis gourmandes (jeux, 3D, montage…) partent toutes seules sur la NVIDIA depuis le lanceur.
//   Automatique : les applis qui le demandent (PrefersNonDefaultGPU) + une liste d'applis connues.
//   Clic droit sur une appli dans le lanceur : forcer / retirer la NVIDIA pour elle.
//   Les jeux Vulkan (Steam/Proton…) choisissent déjà la NVIDIA d'eux-mêmes.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: g
    readonly property string runner: Quickshell.env("HOME") + "/.local/bin/nvidia-run"
    // applis connues pour profiter de la carte dédiée (morceaux d'identifiant .desktop)
    readonly property var known: ["steam", "blender", "godot", "lutris", "heroic", "minecraft", "prismlauncher",
        "polymc", "multimc", "obs", "resolve", "kdenlive", "unity", "unityhub", "bottles", "retroarch", "gamescope",
        "itch", "pcsx2", "rpcs3", "dolphin-emu", "yuzu", "ryujinx", "cemu", "freecad", "krita", "openshot", "shotcut",
        "natron", "houdini", "unreal", "veloren", "supertuxkart", "0ad", "xonotic", "minetest", "luanti"]
    property var prefers: []              // ids dont le .desktop dit PrefersNonDefaultGPU=true
    readonly property var forcedOn: list(Config.s.gpuOn)
    readonly property var forcedOff: list(Config.s.gpuOff)
    function list(v) { return Array.isArray(v) ? v.map(String) : (v && v.length !== undefined && typeof v !== "string" ? Array.prototype.slice.call(v).map(String) : (v ? [String(v)] : [])); }

    function key(e) { return e ? String(e.id).toLowerCase().replace(/\.desktop$/, "") : ""; }
    function auto(e) {
        var k = key(e);
        if (prefers.indexOf(k) >= 0) return true;
        for (var i = 0; i < known.length; i++)
            if (k === known[i] || k.split(/[.\-_]/).indexOf(known[i]) >= 0) return true;
        return false;
    }
    function uses(e) {
        var k = key(e);
        if (!k) return false;
        if (forcedOff.indexOf(k) >= 0) return false;
        return forcedOn.indexOf(k) >= 0 || auto(e);
    }
    // clic droit : inverse le choix pour cette appli
    function toggle(e) {
        var k = key(e), on = forcedOn.filter(x => x !== k), off = forcedOff.filter(x => x !== k);
        if (uses(e)) { if (auto(e)) off.push(k); }
        else { if (!auto(e)) on.push(k); }
        Config.set("gpuOn", on); Config.set("gpuOff", off);
    }
    function launch(e) {
        if (uses(e) && !e.runInTerminal && e.command && e.command.length) {
            var cmd = [runner];
            for (var i = 0; i < e.command.length; i++) cmd.push(e.command[i]);
            Quickshell.execDetached({ command: cmd, workingDirectory: e.workingDirectory || Quickshell.env("HOME") });
        } else e.execute();
    }

    // qs -c Epure ipc call gpu apps  →  applis installées qui partiront sur la NVIDIA
    IpcHandler {
        target: "gpu"
        function apps(): string {
            return DesktopEntries.applications.values.filter(e => !e.noDisplay && g.uses(e)).map(e => e.name).join(", ") || "(aucune)";
        }
    }

    Process {
        running: true
        command: ["sh", "-c", "grep -lsE '^(PrefersNonDefaultGPU|X-KDE-RunOnDiscreteGpu)=true' /usr/share/applications/*.desktop \"$HOME\"/.local/share/applications/*.desktop /var/lib/flatpak/exports/share/applications/*.desktop \"$HOME\"/.local/share/flatpak/exports/share/applications/*.desktop"]
        stdout: StdioCollector { onStreamFinished: g.prefers = text.split("\n").filter(l => l).map(l => l.replace(/^.*\//, "").replace(/\.desktop$/, "").toLowerCase()) }
    }
}
