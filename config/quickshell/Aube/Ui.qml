pragma Singleton
// État partagé de l'interface : menu ouvert dans la barre ("", "wifi", "bt", "cc" = centre de contrôle, "media") et fenêtre Réglages.
import QtQuick
import Quickshell

Singleton {
    property string popup: ""
    property string ccPage: ""     // page du centre de contrôle : "" (accueil), "wifi", "bt" ou "focus"
    property real originX: -1      // abscisse (écran) de l'icône qui a ouvert le menu
    property bool settings: false
    property string page: "apparence"
    // historique des notifications (le plus récent en premier) et compteur de non lues
    property ListModel history: ListModel {}
    property int unread: 0
    // recherche dans les Réglages : l'option trouvée clignote (flash = son titre) et la page défile jusqu'à elle
    property string flash: ""
    property int flashSeq: 0
    signal scrollTo(var item)
    function forget(nid) {
        for (var i = 0; i < history.count; i++) if (history.get(i).nid === nid) { history.remove(i); break; }
    }
    function toggle(name) { popup = popup === name ? "" : name; }
    function openSettings(p) { popup = ""; if (p) page = p; settings = true; }
    function toggleSettings() { if (settings) settings = false; else openSettings(""); }
}
