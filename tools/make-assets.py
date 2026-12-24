#!/usr/bin/env python3
"""Piprlnd assety: cervene monochromaticke ikonky a boot obrazky z loga 01.
Farba vsade jedna: #D81E3A na bielej. Ladybird sa neriesi, Vivaldi je prvy.
"""
from PIL import Image
import os

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RED = "#D81E3A"
ICONS = os.path.join(ROOT, "overlay/home/piprlnd/.local/share/icons/Piprlnd")
APPS = os.path.join(ICONS, "scalable/apps")
SHARE = os.path.join(ROOT, "overlay/usr/share/piprlnd")
os.makedirs(APPS, exist_ok=True)
os.makedirs(os.path.join(SHARE, "grub"), exist_ok=True)
os.makedirs(os.path.join(ROOT, "overlay/usr/share/plymouth/themes/piprlnd"), exist_ok=True)

# --- SVG ikonky, vsetky len cervena #D81E3A, ziadna ina farba ---
def svg(body):
    return ('<svg xmlns="http://www.w3.org/2000/svg" width="64" height="64" '
            f'viewBox="0 0 64 64"><g fill="{RED}">{body}</g></svg>\n')

ICON_SVG = {
    # Vivaldi: kruh s pismenom V, monochromaticky
    "piprlnd-vivaldi": svg(
        '<circle cx="32" cy="32" r="27" fill="none" stroke="%s" stroke-width="6"/>'
        '<path d="M18 18 L32 48 L46 18 L38 18 L32 34 L26 18 Z"/>' % RED),
    # Terminal: zaobleny stvorec, biele >_ vyrezane cez fill-rule
    "piprlnd-terminal": svg(
        '<path fill-rule="evenodd" d="M8 10 h48 a6 6 0 0 1 6 6 v32 a6 6 0 0 1 -6 6 H8 '
        'a6 6 0 0 1 -6 -6 V16 a6 6 0 0 1 6 -6 Z '
        'M16 22 l12 10 -12 10 -4 -5 7 -5 -7 -5 Z M32 44 h16 v6 H32 Z"/>'),
    # Subory: priecink
    "piprlnd-files": svg(
        '<path d="M4 14 a4 4 0 0 1 4 -4 h16 l6 8 h26 a4 4 0 0 1 4 4 v28 '
        'a4 4 0 0 1 -4 4 H8 a4 4 0 0 1 -4 -4 Z"/>'),
    # Poznamky: papier s ceruzkou
    "piprlnd-notes": svg(
        '<path fill-rule="evenodd" d="M14 4 h24 l12 12 v44 H14 Z '
        'M36 6 v12 h12 Z M21 30 h22 v5 H21 Z M21 40 h22 v5 H21 Z M21 50 h14 v5 H21 Z"/>'),
    # Menu: mriezka 3x3 bodiek ako malina
    "piprlnd-menu": svg("".join(
        f'<circle cx="{x}" cy="{y}" r="7"/>' for y in (14, 32, 50) for x in (14, 32, 50))),
    # Siet: wifi obluky a bodka
    "piprlnd-network": svg(
        '<path d="M32 52 a6 6 0 1 1 0.01 0 Z '
        'M14 38 a26 26 0 0 1 36 0 l-6 6 a17 17 0 0 0 -24 0 Z '
        'M4 26 a40 40 0 0 1 56 0 l-6 6 a31 31 0 0 0 -44 0 Z"/>'),
    # Nastavenia: ozubene koleso zjednodusene
    "piprlnd-settings": svg(
        '<path fill-rule="evenodd" d="M27 4 h10 v10 a20 20 0 0 1 6 3 l9 -5 7 9 -8 7 '
        'a20 20 0 0 1 1 8 l10 3 -3 10 -10 -2 a20 20 0 0 1 -6 4 v10 H33 v-10 '
        'a20 20 0 0 1 -6 -3 l-9 5 -7 -9 8 -7 a20 20 0 0 1 -1 -8 L8 36 l3 -10 10 2 '
        'a20 20 0 0 1 6 -4 Z M32 22 a10 10 0 1 0 0.01 0 Z"/>'),
    # Zvuk: reproduktor
    "piprlnd-audio": svg(
        '<path d="M8 24 h12 L38 10 v44 L20 40 H8 Z '
        'M44 22 a14 14 0 0 1 0 20 l-5 -5 a7 7 0 0 0 0 -10 Z"/>'),
}
for name, content in ICON_SVG.items():
    with open(os.path.join(APPS, name + ".svg"), "w") as f:
        f.write(content)

with open(os.path.join(ICONS, "index.theme"), "w") as f:
    f.write("[Icon Theme]\nName=Piprlnd\nComment=Cervene monochromaticke ikonky Piprlnd\n"
            "Inherits=hicolor\nDirectories=scalable/apps\n\n"
            "[scalable/apps]\nSize=64\nMinSize=16\nMaxSize=256\nType=Scalable\nContext=Applications\n")

# --- Logo 01: malina zvlast, cele logo, boot obrazky ---
logo = Image.open(os.path.join(ROOT, "..", "your_files/piprlnd/piprlnd-logo-01.png")).convert("RGBA")
# biele pozadie na priehladne
px = logo.load()
for y in range(logo.height):
    for x in range(logo.width):
        r, g, b, a = px[x, y]
        if r > 240 and g > 240 and b > 240:
            px[x, y] = (255, 255, 255, 0)
logo = logo.crop(logo.getbbox())
logo.save(os.path.join(SHARE, "logo.png"))
# malina je lava cast loga, zhruba prvych 30 percent sirky
rasp = logo.crop((0, 0, int(logo.width * 0.30), logo.height))
rasp = rasp.crop(rasp.getbbox())
rasp.save(os.path.join(ICONS, "piprlnd-raspberry.png"))
rasp.resize((128, int(128 * rasp.height / rasp.width))).save(
    os.path.join(APPS, "piprlnd-raspberry.png"))

# Plymouth: logo v strede na bielej, sirka 900
pl = logo.resize((900, int(900 * logo.height / logo.width)))
pl.save(os.path.join(ROOT, "overlay/usr/share/plymouth/themes/piprlnd/logo.png"))

# GRUB: biele platno 1920x1080, logo hore v strede, menu pod nim
canvas = Image.new("RGB", (1920, 1080), (255, 255, 255))
g = logo.resize((1000, int(1000 * logo.height / logo.width)))
canvas.paste(g, ((1920 - g.width) // 2, 90), g)
canvas.save(os.path.join(SHARE, "grub/background.png"))
# Rovnaky obrazok aj ako splash pre istotu
canvas.save(os.path.join(SHARE, "boot.png"))
print("hotovo", logo.size, rasp.size)
