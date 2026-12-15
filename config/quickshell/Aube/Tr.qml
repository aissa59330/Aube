pragma Singleton
// Langue de l'interface : français ou anglais. Tr.s("texte français") renvoie la traduction anglaise (en.js)
// quand la langue est l'anglais, sinon le texte tel quel. Réglage « lang » : auto (langue du système) | fr | en.
import QtQuick
import Quickshell
import "en.js" as EN

Singleton {
    id: tr
    readonly property string system: (Quickshell.env("LC_ALL") || Quickshell.env("LC_MESSAGES") || Quickshell.env("LANG") || "").slice(0, 2)
    readonly property string lang: {
        var l = Config.s.lang || "auto";
        if (l === "fr" || l === "en") return l;
        return system === "fr" ? "fr" : "en";
    }
    readonly property bool en: lang === "en"
    readonly property var locale: Qt.locale(en ? "en_US" : "fr_FR")
    function s(t) {
        if (!en) return t;
        var v = EN.en[t];
        return v === undefined ? t : v;
    }
}
