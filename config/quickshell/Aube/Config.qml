pragma Singleton
// Réglages du thème Aube, enregistrés dans ~/.config/aube/settings.json.
// Ce qui touche Hyprland est aussi écrit dans ~/.config/aube/hypr.lua (rechargé par hyprland.lua)
// et appliqué tout de suite avec `hyprctl eval`.
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: cfg
    readonly property string dir: Quickshell.env("HOME") + "/.config/aube"
    readonly property alias s: a
    // nom affiché (centre de contrôle, réglages) : réglage « displayName », sinon le nom d'utilisateur
    readonly property string userName: a.displayName !== "" ? a.displayName : (Quickshell.env("USER") || "")

    // couleurs d'accent : [jour, nuit] pour l'accent principal et le secondaire
    readonly property var accents: [
        { id: "pervenche", name: "Pervenche", day: "#5b6ee1", night: "#8ea2ff", day2: "#c46fb0", night2: "#e39ad3" },
        { id: "lagon",     name: "Lagon",     day: "#1f8a9e", night: "#6fd0dc", day2: "#5b6ee1", night2: "#8ea2ff" },
        { id: "sauge",     name: "Sauge",     day: "#3f8f5f", night: "#86d3a3", day2: "#1f8a9e", night2: "#6fd0dc" },
        { id: "ambre",     name: "Ambre",     day: "#c77d1a", night: "#f0b866", day2: "#d9545b", night2: "#f08a8f" },
        { id: "rose",      name: "Rose",      day: "#c4508a", night: "#f09cc8", day2: "#7a5be1", night2: "#b39cff" },
        { id: "graphite",  name: "Graphite",  day: "#4b5263", night: "#aab2c5", day2: "#7b8091", night2: "#7f86a0" }
    ]
    readonly property var accentInfo: {
        for (var i = 0; i < accents.length; i++) if (accents[i].id === a.accent) return accents[i];
        return accents[0];
    }

    readonly property var hyprKeys: ["accent", "gapsIn", "gapsOut", "rounding", "border", "inactiveOpacity",
                                     "blur", "shadow", "animations", "kbLayout", "sensitivity", "naturalScroll", "tapToClick",
                                     "animSpeed", "animWindows", "animWorkspaces", "dimInactive", "borderGlow"]
    readonly property var lockKeys: ["accent", "font", "wallpaper", "animations"]
    // vitesse des animations de l'interface (barre, menus, réglages) : multiplie les durées
    readonly property real ui: !a.animations ? 0.01 : (a.animSpeed === "lente" ? 1.5 : (a.animSpeed === "rapide" ? 0.65 : 1))

    function set(key, value) {
        if (a[key] === value) return;
        a[key] = value;
        fv.writeAdapter();
        if (hyprKeys.indexOf(key) >= 0) hyprTimer.restart();
        if (key === "themeMode") Quickshell.execDetached(["sh", "-c", "sleep 0.3; exec $HOME/.local/bin/aube-theme sync"]);
        if (key === "wallpaper") Quickshell.execDetached(["sh", "-c", "sleep 0.3; exec $HOME/.local/bin/aube-theme wall"]);
        if (key === "nightTemp" && a.nightLight) tempTimer.restart();
        if (key.indexOf("lock") === 0 || lockKeys.indexOf(key) >= 0) lockTimer.restart();
        if (key === "monitorScales") monFile.setText(monitorLua());
    }

    // échelle des écrans : lue par Hyprland au démarrage (appliquée en direct par Display)
    function monitorLua() {
        var m = a.monitorScales || {}, out = "-- Généré par Réglages › Écran (thème Aube) : échelle de chaque écran.\n";
        for (var k in m)
            out += "pcall(function() hl.monitor({ output = \"" + k + "\", mode = \"" + m[k].mode + "\", position = \""
                 + m[k].position + "\", scale = " + m[k].scale + " }) end)\n";
        // applis X11 (XWayland) nettes : elles dessinent en pixels réels au lieu d'être agrandies (floues),
        // et reçoivent l'échelle pour garder la bonne taille
        var big = 1;
        for (var n in m) big = Math.max(big, m[n].scale);
        out += "pcall(function() hl.config({ xwayland = { force_zero_scaling = true } }) end)\n"
             + "pcall(function() hl.env(\"WINIT_X11_SCALE_FACTOR\", \"" + big + "\") end)\n"
             + "pcall(function() hl.env(\"GDK_DPI_SCALE\", \"1\") end)\n";
        return out;
    }
    FileView { id: monFile; path: Quickshell.env("HOME") + "/.config/aube/monitors.lua"; blockLoading: true; printErrors: false }

    function rgba(hex) { return "rgba(" + hex.replace("#", "") + "ff)"; }
    function hyprLua() {
        var x = accentInfo;
        return "-- Généré par la fenêtre Réglages du thème Aube : ne pas modifier à la main.\n"
            + "local dark = false\n"
            + "local f = io.open((os.getenv(\"HOME\") or \"\") .. \"/.config/aube/mode\")\n"
            + "if f then dark = (f:read(\"*l\") or \"\") == \"nuit\"; f:close() end\n"
            + "local function c(t) pcall(function() hl.config(t) end) end\n"
            + "c({ general = { gaps_in = " + a.gapsIn + ", gaps_out = " + a.gapsOut + ", border_size = " + a.border
            + ", col = { active_border = " + borderLua(x) + " } } })\n"
            + "c({ decoration = { dim_inactive = " + a.dimInactive + ", dim_strength = 0.10 } })\n"
            + "c({ decoration = { rounding = " + a.rounding + ", inactive_opacity = " + a.inactiveOpacity.toFixed(2) + " } })\n"
            + "c({ decoration = { blur = { enabled = " + a.blur + " } } })\n"
            + "c({ decoration = { shadow = { enabled = " + a.shadow + " } } })\n"
            // fluidité : le flou ne se recalcule que sur le fond d'écran (xray), ombres plus courtes,
            // pas de flou sur les menus contextuels, et rendu qui absorbe les images en retard
            + "c({ decoration = { blur = { xray = true, new_optimizations = true, popups = false, size = 7, passes = 2 } } })\n"
            + "c({ decoration = { shadow = { range = 18, render_power = 3 } } })\n"
            + "c({ render = { new_render_scheduling = true } })\n"
            + "c({ animations = { enabled = " + a.animations + " } })\n"
            + animLua()
            + "c({ input = { kb_layout = \"" + a.kbLayout + "\", sensitivity = " + a.sensitivity.toFixed(2) + " } })\n"
            + "c({ input = { touchpad = { natural_scroll = " + a.naturalScroll + ", tap_to_click = " + a.tapToClick + " } } })\n"
            + wsLua(a.kbLayout);
    }
    // Bureaux 1 à 10 : SUPER (+SHIFT) + la rangée du haut, quelle que soit la disposition du clavier
    //   (AZERTY : & é " ' ( - è _ ç à ; belge : & é " ' ( § è ! ç à ; les autres : 1 … 0).
    //   On retire d'abord les raccourcis des autres dispositions, pour pouvoir changer de clavier à chaud.
    function wsLua(layout) {
        return "local rows = {\n"
            + "  fr = { \"ampersand\", \"eacute\", \"quotedbl\", \"apostrophe\", \"parenleft\", \"minus\", \"egrave\", \"underscore\", \"ccedilla\", \"agrave\" },\n"
            + "  be = { \"ampersand\", \"eacute\", \"quotedbl\", \"apostrophe\", \"parenleft\", \"section\", \"egrave\", \"exclam\", \"ccedilla\", \"agrave\" },\n"
            + "  num = { \"1\", \"2\", \"3\", \"4\", \"5\", \"6\", \"7\", \"8\", \"9\", \"0\" },\n"
            + "}\n"
            + "for _, r in pairs(rows) do for _, k in ipairs(r) do\n"
            + "  pcall(hl.unbind, \"SUPER + \" .. k); pcall(hl.unbind, \"SUPER + SHIFT + \" .. k)\n"
            + "end end\n"
            + "local row = rows[\"" + layout + "\"] or rows.num\n"
            + "for i = 1, 10 do\n"
            + "  hl.bind(\"SUPER + \" .. row[i], hl.dsp.focus({ workspace = i }))\n"
            + "  hl.bind(\"SUPER + SHIFT + \" .. row[i], hl.dsp.window.move({ workspace = i }))\n"
            + "end\n";
    }
    function borderLua(x) {
        if (!a.borderGlow) return "dark and \"" + rgba(x.night) + "\" or \"" + rgba(x.day) + "\"";
        return "dark and { colors = { \"" + rgba(x.night) + "\", \"" + rgba(x.night2) + "\", \"" + rgba(x.night) + "\" }, angle = 45 }"
             + " or { colors = { \"" + rgba(x.day) + "\", \"" + rgba(x.day2) + "\", \"" + rgba(x.day) + "\" }, angle = 45 }";
    }
    function animLua() {
        var f = a.animSpeed === "lente" ? 1.6 : (a.animSpeed === "rapide" ? 0.6 : 1);
        var win = { pop: ["popin 80%", "popin 85%"], glisse: ["slide", "slide"], gnome: ["gnomed", "gnomed"] }[a.animWindows] || ["popin 86%", "popin 88%"];
        var ws = { glisse: "slide", vertical: "slidevert", fondu: "fade", glissefondu: "slidefade 18%" }[a.animWorkspaces] || "slide";
        function an(leaf, sp, curve, style) {
            return "pcall(function() hl.animation({ leaf = \"" + leaf + "\", enabled = true, speed = " + (sp * f).toFixed(2) + ", "
                + curve + (style ? ", style = \"" + style + "\"" : "") + " }) end)\n";
        }
        return "pcall(function() hl.curve(\"aubeBounce\", { type = \"spring\", mass = 1, stiffness = 300, dampening = 18 }) end)\n"
            + "pcall(function() hl.curve(\"aubeSoft\", { type = \"spring\", mass = 1, stiffness = 220, dampening = 26 }) end)\n"
            // bureaux : ressort souple qui dépasse à peine puis se pose
            + "pcall(function() hl.curve(\"aubeGlide\", { type = \"spring\", mass = 1, stiffness = 160, dampening = 17 }) end)\n"
            + an("windows", 4.79, "spring = \"aubeSoft\"")
            + an("windowsIn", 4.1, "spring = \"aubeBounce\"", win[1])
            + an("windowsOut", 2.2, "bezier = \"macEase\"", win[0])
            + an("windowsMove", 3.4, "spring = \"aubeBounce\"")
            + an("fadeDim", 3.0, "bezier = \"macEase\"")
            + (a.borderGlow ? "pcall(function() hl.animation({ leaf = \"borderangle\", enabled = true, speed = " + (80 * f).toFixed(0) + ", bezier = \"linear\", style = \"loop\" }) end)\n"
                            : "pcall(function() hl.animation({ leaf = \"borderangle\", enabled = false }) end)\n")
            + an("border", 5.39, "bezier = \"easeOutQuint\"")
            + an("fade", 2.4, "bezier = \"macEase\"")
            + an("layers", 3.81, "bezier = \"easeOutQuint\"")
            + an("workspaces", 5.5, "spring = \"aubeGlide\"", ws)
            + an("workspacesIn", 5.5, "spring = \"aubeGlide\"", ws)
            + an("workspacesOut", 5.5, "spring = \"aubeGlide\"", ws);
    }
    function applyHypr() {
        var code = hyprLua();
        hv.setText(code);
        // le fichier est écrit puis relu par Hyprland (un code qui commence par « -- » serait pris pour une option de hyprctl)
        Quickshell.execDetached(["sh", "-c", "sleep 0.15; hyprctl eval 'dofile(os.getenv(\"HOME\") .. \"/.config/aube/hypr.lua\")'"]);
    }

    // qs -c Aube ipc call config set gapsOut 20   (valeur au format JSON : 20, true, "nuit")
    IpcHandler {
        target: "config"
        function set(key: string, value: string): void { var v; try { v = JSON.parse(value); } catch (e) { v = value; } cfg.set(key, v); }
        function get(key: string): string { return JSON.stringify(a[key]); }
    }

    Timer { id: lockTimer; interval: 400; onTriggered: Quickshell.execDetached(["sh", "-c", "exec $HOME/.local/bin/aube-lock"]) }
    Timer { id: hyprTimer; interval: 250; onTriggered: cfg.applyHypr() }
    Timer { id: tempTimer; interval: 300; onTriggered: Quickshell.execDetached(["hyprctl", "hyprsunset", "temperature", String(a.nightTemp)]) }

    FileView {
        id: hv
        path: cfg.dir + "/hypr.lua"
        onLoadFailed: hv.setText(cfg.hyprLua())
    }

    FileView {
        id: fv
        path: cfg.dir + "/settings.json"
        watchChanges: true
        onFileChanged: reload()
        onLoadFailed: err => { if (err === FileViewError.FileNotFound) writeAdapter(); }

        JsonAdapter {
            id: a
            // apparence
            property string themeMode: "auto"       // auto | jour | nuit
            property string accent: "pervenche"
            property string wallpaper: ""           // vide = montagnes jour / nuit
            property string font: "Inter"
            // animations
            property string animSpeed: "normale"    // lente | normale | rapide
            property string animWindows: "pop"      // pop | glisse | gnome
            property string animWorkspaces: "glisse" // glisse | vertical | fondu | glissefondu
            // verrouillage
            property string lockBg: "wall"          // wall | screen
            property int lockBlur: 3
            property string lockClock: "grande"     // grande | empilee | minimale
            property bool lockCard: true
            property bool lockAvatar: true
            property bool lockStatus: true
            property string lockMessage: ""
            property int lockAfter: 5              // minutes, 0 = jamais
            // fenêtres
            property int gapsIn: 6
            property int gapsOut: 14
            property int rounding: 14
            property int border: 2
            property real inactiveOpacity: 1.0
            property bool blur: true
            property bool shadow: true
            property bool dimInactive: false
            property bool borderGlow: false
            property bool animations: true
            // barre et notifications
            property string barStyle: "flottante"  // flottante | pleine
            property int barHeight: 26
            property real barOpacity: 0.62
            property bool barDate: true
            property bool barSeconds: false
            property bool barPercent: true
            property bool barApp: true
            property int barWorkspaces: 5
            property bool dnd: false
            property bool barMedia: true
            property bool barEdt: true             // prochain cours dans la barre
            property bool edtTimer: true           // pendant un cours : temps restant à côté de l'heure
            property bool wsOsd: true
            property int focusWork: 25
            property int focusBreak: 5
            property bool ecoAuto: true
            property int ecoAt: 20
            property var gpuOn: []            // applis forcées sur la carte NVIDIA (clic droit dans le lanceur)
            property var gpuOff: []           // applis retirées de la NVIDIA
            property var focusLog: ({})       // temps de concentration par jour (secondes), 4 semaines
            property string displayName: ""         // vide = nom d'utilisateur
            property string lang: "auto"            // langue de l'interface : auto (système) | fr | en
            property string edtSource: "ical"      // emploi du temps : "ical" (lien / fichier) ou "uphf" (ENT)
            property string icalUrl: ""         // lien iCal de l'emploi du temps (ENT)
            property var monitorScales: ({})
            // écran
            property bool nightLight: false
            property int nightTemp: 4500
            // clavier et souris
            property string kbLayout: "fr"
            property real sensitivity: 0
            property bool naturalScroll: true
            property bool tapToClick: true
        }
    }

    // veilleuse : tourne tant que l'option est active
    Process {
        running: a.nightLight
        command: ["hyprsunset", "-t", String(a.nightTemp)]
    }
}
