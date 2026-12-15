.pragma library
// Calculatrice et conversions du lanceur.
//   « 12*8 », « 2^10 », « sqrt(2) », « 15% de 240 », « 240 + 15% », « 3 km en miles », « 20 °C en F », « 1,5 h en min »

var units = {
    // longueur (m)
    m: ["longueur", 1], km: ["longueur", 1000], cm: ["longueur", 0.01], mm: ["longueur", 0.001],
    mi: ["longueur", 1609.344], mile: ["longueur", 1609.344], miles: ["longueur", 1609.344],
    ft: ["longueur", 0.3048], pied: ["longueur", 0.3048], pieds: ["longueur", 0.3048],
    "in": ["longueur", 0.0254], pouce: ["longueur", 0.0254], pouces: ["longueur", 0.0254], yd: ["longueur", 0.9144],
    // masse (kg)
    kg: ["masse", 1], g: ["masse", 0.001], mg: ["masse", 1e-6], t: ["masse", 1000],
    lb: ["masse", 0.45359237], lbs: ["masse", 0.45359237], livre: ["masse", 0.45359237], livres: ["masse", 0.45359237], oz: ["masse", 0.028349523],
    // volume (l)
    l: ["volume", 1], ml: ["volume", 0.001], cl: ["volume", 0.01], dl: ["volume", 0.1], gal: ["volume", 3.785411784], m3: ["volume", 1000],
    // durée (s)
    s: ["durée", 1], sec: ["durée", 1], min: ["durée", 60], h: ["durée", 3600], j: ["durée", 86400], jour: ["durée", 86400], jours: ["durée", 86400],
    semaine: ["durée", 604800], semaines: ["durée", 604800], an: ["durée", 31557600], ans: ["durée", 31557600],
    // données (octets)
    o: ["données", 1], ko: ["données", 1e3], mo: ["données", 1e6], go: ["données", 1e9], to: ["données", 1e12],
    kio: ["données", 1024], mio: ["données", 1048576], gio: ["données", 1073741824],
    // vitesse (m/s)
    "km/h": ["vitesse", 1 / 3.6], "m/s": ["vitesse", 1], mph: ["vitesse", 0.44704], noeud: ["vitesse", 0.514444], noeuds: ["vitesse", 0.514444],
    // surface (m²)
    m2: ["surface", 1], km2: ["surface", 1e6], ha: ["surface", 1e4], cm2: ["surface", 1e-4]
};

function fmt(v) {
    if (!isFinite(v)) return null;
    var a = Math.abs(v), s;
    if (a !== 0 && (a >= 1e15 || a < 1e-6)) s = v.toExponential(6).replace(/\.?0+e/, "e");
    else s = String(Math.round(v * 1e6) / 1e6);
    // écriture française : espace pour les milliers, virgule décimale
    var p = s.split(".");
    if (p[0].indexOf("e") < 0) p[0] = p[0].replace(/\B(?=(\d{3})+(?!\d))/g, " ");
    return p.join(",");
}

function num(t) { return parseFloat(String(t).replace(/\s/g, "").replace(",", ".")); }

function temp(v, from, to) {
    var c = from === "c" ? v : from === "f" ? (v - 32) * 5 / 9 : v - 273.15;
    return to === "c" ? c : to === "f" ? c * 9 / 5 + 32 : c + 273.15;
}

function convert(q) {
    var m = q.match(/^\s*(-?[\d\s]*[.,]?\d+)\s*(°?\s*[a-zA-Z0-9/²³]+)\s+(?:en|in|to|vers|=)\s+(°?\s*[a-zA-Z0-9/²³]+)\s*$/i);
    if (!m) return null;
    var v = num(m[1]);
    var a = m[2].toLowerCase().replace(/[°\s]/g, "").replace("²", "2").replace("³", "3");
    var b = m[3].toLowerCase().replace(/[°\s]/g, "").replace("²", "2").replace("³", "3");
    var tn = { c: "c", celsius: "c", f: "f", fahrenheit: "f", k: "k", kelvin: "k" };
    if (tn[a] && tn[b]) {
        var r = temp(v, tn[a], tn[b]);
        var sym = { c: " °C", f: " °F", k: " K" };
        return { value: fmt(r) + sym[tn[b]], copy: fmt(r).replace(/ /g, ""), label: "Conversion de température" };
    }
    if (!units[a] || !units[b] || units[a][0] !== units[b][0]) return null;
    var out = v * units[a][1] / units[b][1];
    return { value: fmt(out) + " " + m[3].trim(), copy: fmt(out).replace(/ /g, ""), label: "Conversion · " + units[a][0] };
}

function evaluate(q) {
    var e = q.toLowerCase().trim();
    // « 15% de 240 » / « 15 % of 240 »
    var pc = e.match(/^(-?[\d.,\s]+)\s*%\s*(?:de|of|du|d')\s*(-?[\d.,\s]+)$/);
    if (pc) { var v0 = num(pc[1]) / 100 * num(pc[2]); return isFinite(v0) ? v0 : null; }
    // « 240 + 15% » → 276 ; « 240 - 15% » → 204
    var ap = e.match(/^(-?[\d.,\s]+)\s*([+\-])\s*([\d.,\s]+)\s*%$/);
    if (ap) { var b0 = num(ap[1]), p0 = num(ap[3]) / 100; return ap[2] === "+" ? b0 * (1 + p0) : b0 * (1 - p0); }

    e = e.replace(/(\d),(\d)/g, "$1.$2").replace(/(\d)\s+(?=\d)/g, "$1").replace(/×|x(?=\s*[\d(])/g, "*").replace(/÷/g, "/");
    // n'accepte que des nombres, opérateurs et fonctions connues (rien d'autre n'est exécuté)
    var words = e.match(/[a-z]+/g) || [];
    var ok = { sqrt: 1, racine: 1, sin: 1, cos: 1, tan: 1, log: 1, ln: 1, abs: 1, round: 1, arrondi: 1, floor: 1, ceil: 1, pi: 1, e: 1, exp: 1 };
    for (var i = 0; i < words.length; i++) if (!ok[words[i]]) return null;
    if (!/^[\d+\-*/().%^ a-z]+$/.test(e)) return null;
    if (!/\d|pi/.test(e)) return null;
    if (!/[+\-*/^%(]|[a-z]/.test(e.replace(/^-/, ""))) return null;     // un nombre seul n'est pas un calcul
    e = e.replace(/\^/g, "**").replace(/(\d+(?:\.\d+)?)%/g, "($1/100)")
         .replace(/\bracine\b/g, "sqrt").replace(/\barrondi\b/g, "round").replace(/\bln\b/g, "LN").replace(/\blog\b/g, "LOG")
         .replace(/\b(sqrt|sin|cos|tan|abs|round|floor|ceil|exp)\b/g, "Math.$1")
         .replace(/\bLN\b/g, "Math.log").replace(/\bLOG\b/g, "Math.log10")
         .replace(/\bpi\b/g, "Math.PI").replace(/\be\b/g, "Math.E");
    try {
        var v = (new Function("return (" + e + ");"))();
        return typeof v === "number" && isFinite(v) ? v : null;
    } catch (err) { return null; }
}

// résultat pour le lanceur : { value, copy, label } ou null
function run(q) {
    if (!q || q.length < 2) return null;
    var c = convert(q);
    if (c) return c;
    var v = evaluate(q);
    if (v === null) return null;
    return { value: "= " + fmt(v), copy: fmt(v).replace(/ /g, ""), label: "Calcul · Entrée pour copier" };
}
