.pragma library
// Index de recherche des Réglages : chaque option, sa page, et des mots qu'on pourrait taper pour la trouver.
//   t = titre exact de la ligne ou de la carte (sert à la retrouver et la faire clignoter), p = page, k = synonymes.
//   Si on renomme une option dans Settings.qml, mettre à jour son titre ici.

var items = [
    { t: "Gestionnaire des tâches", p: "taches", k: "gestionnaire tâches task manager processus mémoire ram processeur cpu fin de tâche tuer kill appli lente" },
    { t: "Mode", p: "apparence", k: "thème jour nuit sombre clair automatique dark light" },
    { t: "Langue", p: "apparence", k: "langue language english anglais français french" },
    { t: "Couleur d'accent", p: "apparence", k: "couleur pervenche lagon sauge ambre rose graphite" },
    { t: "Police", p: "apparence", k: "police caractères texte inter font" },
    { t: "Fond d'écran", p: "apparence", k: "fond écran image wallpaper papier peint" },
    { t: "Espace entre les fenêtres", p: "fenetres", k: "marge gaps espacement" },
    { t: "Marge autour de l'écran", p: "fenetres", k: "marge bord gaps" },
    { t: "Arrondi des coins", p: "fenetres", k: "coins arrondi rayon" },
    { t: "Bordure de la fenêtre active", p: "fenetres", k: "bordure contour" },
    { t: "Opacité des fenêtres inactives", p: "fenetres", k: "transparence opacité" },
    { t: "Flou derrière la barre et les menus", p: "fenetres", k: "flou blur verre dépoli" },
    { t: "Ombres portées", p: "fenetres", k: "ombre shadow" },
    { t: "Atténuer les fenêtres inactives", p: "fenetres", k: "assombrir dim focus" },
    { t: "Bordure lumineuse", p: "fenetres", k: "dégradé bordure animée" },
    { t: "Style de la barre", p: "barre", k: "flottante pleine largeur barre" },
    { t: "Hauteur", p: "barre", k: "taille barre hauteur" },
    { t: "Opacité du fond", p: "barre", k: "transparence barre" },
    { t: "Afficher la date", p: "barre", k: "date jour horloge" },
    { t: "Emploi du temps", p: "barre", k: "cours ent ical calendrier agenda salle edt uphf identifiant mot de passe source" },
    { t: "Lien iCal", p: "barre", k: "ent ical url emploi du temps calendrier" },
    { t: "Mettre à jour chaque matin", p: "barre", k: "uphf emploi du temps synchroniser quotidien 6h30" },
    { t: "Temps restant du cours", p: "barre", k: "minuteur timer fin cours compte à rebours emploi du temps" },
    { t: "Afficher les secondes", p: "barre", k: "secondes horloge heure" },
    { t: "Pourcentage de batterie", p: "barre", k: "batterie pourcentage" },
    { t: "Nom de l'application active", p: "barre", k: "titre fenêtre appli" },
    { t: "Musique en cours", p: "barre", k: "musique lecteur spotify média égaliseur" },
    { t: "Bureaux toujours affichés", p: "barre", k: "bureaux espaces de travail workspaces" },
    { t: "Ne pas déranger", p: "barre", k: "notifications silence dnd muet" },
    { t: "Envoyer une notification de test", p: "barre", k: "notification test essai" },
    { t: "Durée de travail", p: "son", k: "concentration pomodoro focus travail minuteur" },
    { t: "Durée de la pause", p: "son", k: "concentration pomodoro pause" },
    { t: "Volume", p: "son", k: "son volume haut-parleur casque sortie audio" },
    { t: "Micro", p: "son", k: "micro microphone entrée enregistrement" },
    { t: "Volume par application", p: "son", k: "mixeur volume par application appli pavucontrol" },
    { t: "Luminosité de l'écran", p: "ecran", k: "luminosité lumière écran" },
    { t: "Veilleuse", p: "ecran", k: "lumière nuit veilleuse filtre bleu chaud" },
    { t: "Chaleur des couleurs", p: "ecran", k: "température kelvin chaud" },
    { t: "Mise à l'échelle", p: "ecran", k: "échelle zoom taille texte résolution dpi" },
    { t: "Wi-Fi", p: "reseau", k: "wifi réseau internet sans fil" },
    { t: "Adresse IP", p: "reseau", k: "ip adresse réseau" },
    { t: "Choisir un réseau…", p: "reseau", k: "wifi connexion réseau mot de passe" },
    { t: "Bluetooth", p: "reseau", k: "bluetooth casque écouteurs airpods" },
    { t: "Appareils et appairage…", p: "reseau", k: "appairer associer bluetooth appareil" },
    { t: "Disposition", p: "clavier", k: "clavier azerty qwerty langue disposition" },
    { t: "Défilement naturel", p: "clavier", k: "défilement scroll pavé tactile" },
    { t: "Toucher pour cliquer", p: "clavier", k: "tap clic pavé tactile" },
    { t: "Vitesse du pointeur", p: "clavier", k: "souris vitesse sensibilité curseur" },
    { t: "Raccourcis utiles", p: "clavier", k: "raccourcis touches clavier" },
    { t: "Profil d'énergie", p: "energie", k: "performance équilibré économie batterie énergie" },
    { t: "Mode éco automatique", p: "energie", k: "éco économie batterie autonomie" },
    { t: "Seuil de batterie", p: "energie", k: "seuil pourcentage batterie éco" },
    { t: "Session", p: "energie", k: "éteindre redémarrer veille déconnexion" },
    { t: "Processeur", p: "apropos", k: "cpu processeur ryzen" },
    { t: "Carte graphique", p: "apropos", k: "gpu nvidia amd carte graphique" },
    { t: "Mémoire", p: "apropos", k: "ram mémoire" },
    { t: "Stockage", p: "apropos", k: "disque ssd stockage espace" },
    { t: "Noyau", p: "apropos", k: "kernel linux version" },
    { t: "Animations", p: "animations", k: "animations mouvement désactiver" },
    { t: "Vitesse", p: "animations", k: "vitesse animations rapide lent" },
    { t: "Ouverture des fenêtres", p: "animations", k: "ouverture fenêtre animation" },
    { t: "Changement de bureau", p: "animations", k: "bureau glisser animation" },
    { t: "Indicateur de bureau", p: "animations", k: "numéro bureau pastille" },
    { t: "Horloge", p: "verrouillage", k: "verrouillage horloge écran" },
    { t: "Arrière-plan", p: "verrouillage", k: "verrouillage fond image" },
    { t: "Flou de l'arrière-plan", p: "verrouillage", k: "verrouillage flou" },
    { t: "Photo de profil", p: "verrouillage", k: "avatar photo profil face" },
    { t: "Message", p: "verrouillage", k: "message verrouillage texte" },
    { t: "Verrouiller après", p: "verrouillage", k: "veille mise en veille délai inactivité verrouillage automatique" },
    { t: "Verrouiller maintenant", p: "verrouillage", k: "verrouiller lock" }
];

function norm(s) {
    return String(s).toLowerCase().normalize("NFD").replace(/[̀-ͯ]/g, "");
}

// renvoie les options qui contiennent tous les mots tapés (titre d'abord)
// tr : traduction des titres (anglais) ; on cherche dans le titre français, le titre traduit et les mots-clés
function search(q, tr) {
    var words = norm(q).split(/\s+/).filter(function (w) { return w.length > 0; });
    if (!words.length) return [];
    var out = [];
    for (var i = 0; i < items.length; i++) {
        var it = items[i], shown = tr ? tr(it.t) : it.t, title = norm(shown), toks = (title + " " + norm(it.t) + " " + norm(it.k)).split(/[^a-z0-9]+/);
        var ok = true;
        // chaque mot tapé doit être le début d'un mot de l'option (« eco » trouve « économie », pas « secondes »)
        for (var j = 0; j < words.length && ok; j++) {
            ok = false;
            for (var k = 0; k < toks.length; k++) if (toks[k].indexOf(words[j]) === 0) { ok = true; break; }
        }
        if (ok) out.push({ t: it.t, p: it.p, rank: title.indexOf(words[0]) === 0 ? 0 : (title.indexOf(words[0]) > 0 ? 1 : 2) });
    }
    out.sort(function (a, b) { return a.rank - b.rank; });
    return out.slice(0, 8);
}
