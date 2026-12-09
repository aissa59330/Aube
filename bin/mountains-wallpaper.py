#!/usr/bin/env python3
"""Génère les fonds d'écran montagnes jour/nuit du thème épuré.
Usage : mountains-wallpaper.py [largeur hauteur]  -> ~/Pictures/Wallpapers/mountains-{jour,nuit}.png"""
import os, random, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

W, H = (int(sys.argv[1]), int(sys.argv[2])) if len(sys.argv) > 2 else (1920, 1080)
S = 2  # suréchantillonnage pour des crêtes lisses
OUT = os.path.expanduser("~/Pictures/Wallpapers")

PAL = {
    "jour": dict(sky=["#c3d1ec", "#e9d6e3", "#f6dccb"], sun="#fff3e2",
                 m=["#b9c3dc", "#97a5c9", "#7484b3", "#56628f", "#3d4670"], stars=False),
    "nuit": dict(sky=["#243055", "#0e1630", "#060914"], sun="#e6ecff",
                 m=["#26305a", "#1d2547", "#161c37", "#10142a", "#0a0d1d"], stars=True),
}

def rgb(h): h = h.lstrip("#"); return np.array([int(h[i:i+2], 16) for i in (0, 2, 4)], float)

def render(name, p):
    w, h = W * S, H * S
    # ciel : dégradé vertical à 3 arrêts (haut, milieu, horizon)
    t = np.linspace(0, 1, h)[:, None]
    a, b, c = (rgb(x) for x in p["sky"])
    sky = np.where(t < .55, a + (b - a) * (t / .55), b + (c - b) * ((t - .55) / .45))
    img = np.repeat(sky[:, None, :], w, axis=1).reshape(h, w, 3)
    # halo du soleil / de la lune
    yy, xx = np.mgrid[0:h, 0:w]
    sx, sy = w * .68, h * .36
    d = np.hypot(xx - sx, yy - sy) / (h * .35)
    glow = np.clip(1 - d, 0, 1) ** 2 * .55
    disc = (np.hypot(xx - sx, yy - sy) < h * .042).astype(float)
    sun = rgb(p["sun"])
    img = img * (1 - glow[..., None]) + sun * glow[..., None]
    im = Image.fromarray(img.clip(0, 255).astype("uint8"))
    dr = ImageDraw.Draw(im)
    if p["stars"]:
        r = random.Random(7)
        for _ in range(420):
            x, y, s = r.random() * w, r.random() * h * .6, (r.random() * 1.2 + .3) * S
            v = int(110 + r.random() * 145)
            dr.ellipse([x - s, y - s, x + s, y + s], fill=(v, v, min(255, v + 15)))
    disc_im = Image.fromarray((disc * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(2 * S))
    im.paste(Image.new("RGB", im.size, tuple(int(v) for v in sun)), mask=disc_im)
    # couches de montagnes, de la plus lointaine à la plus proche, avec un voile de brume
    for i, col in enumerate(p["m"]):
        r = random.Random(31 + i * 17)
        base, amp = h * (.5 + i * .1), h * (.16 - i * .022)
        pts, y = [(0, h)], base
        for k in range(61):
            y += (r.random() - .5) * amp * .45
            y = max(base - amp, min(base + amp * .4, y))
            pts.append((k * w / 60, y))
        pts.append((w, h))
        layer = Image.new("RGBA", im.size, (0, 0, 0, 0))
        ImageDraw.Draw(layer).polygon(pts, fill=col)
        im.paste(layer, mask=layer)
        if i < 2:
            haze = Image.new("RGBA", im.size, tuple(int(v) for v in rgb(p["sky"][2])) + (40,))
            im.paste(haze, mask=haze)
    im = im.resize((W, H), Image.LANCZOS)
    os.makedirs(OUT, exist_ok=True)
    path = f"{OUT}/mountains-{name}.png"
    im.save(path)
    print(path)

for n, p in PAL.items():
    render(n, p)
