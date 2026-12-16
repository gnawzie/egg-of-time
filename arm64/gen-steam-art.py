#!/usr/bin/env python3
"""Steam shortcut artwork for Egg of Time: library icon, vertical cover, horizontal hero.
Uses the game's own pixel-art egg icon on a Chrono Trigger night palette."""
import os, random
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "art")
BOLD = "/usr/share/fonts/TTF/DejaVuSans-Bold.ttf"
REG = "/usr/share/fonts/TTF/DejaVuSans.ttf"
TITLE = (242, 236, 220)      # warm white
SUB = (168, 176, 204)        # muted blue-grey
FAINT = (108, 117, 145)      # fainter
GLOW = (216, 196, 154)       # egg beige

os.makedirs(OUT, exist_ok=True)
egg = Image.open(os.path.join(ROOT, "repo", "res", "icon.png")).convert("RGBA")


def stars(d, w, h, n, seed, avoid=None):
    rnd = random.Random(seed)
    for _ in range(n):
        x, y = rnd.uniform(0, w), rnd.uniform(0, h)
        if avoid and avoid[0] < x < avoid[2] and avoid[1] < y < avoid[3]:
            continue
        a = rnd.randint(30, 110)
        d.ellipse([x, y, x + rnd.choice([1, 1, 2]), y + 1], fill=(235, 240, 255, a))


def vgrad(w, h, top, bottom):
    im = Image.new("RGB", (w, h))
    d = ImageDraw.Draw(im)
    for y in range(h):
        t = y / max(h - 1, 1)
        d.line([(0, y), (w, y)], fill=tuple(int(a + (b - a) * t) for a, b in zip(top, bottom)))
    return im


def glow(im, cx, cy, r):
    layer = Image.new("RGBA", im.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=GLOW + (34,))
    layer = layer.filter(ImageFilter.GaussianBlur(r // 2))
    im.alpha_composite(layer)


def spaced(d, xy, text, font, fill, spacing):
    x, y = xy
    for ch in text:
        d.text((x, y), ch, font=font, fill=fill)
        x += font.getlength(ch) + spacing


def spaced_width(d, text, font, spacing):
    return sum(font.getlength(ch) + spacing for ch in text) - spacing


def center_spaced(d, cx, y, text, font, fill, spacing):
    spaced(d, (cx - spaced_width(d, text, font, spacing) / 2, y), text, font, fill, spacing)


# --- library icon: the egg, upscaled with nearest (keeps the pixel art crisp) ---
egg.resize((256, 256), Image.NEAREST).save(os.path.join(OUT, "icon-256.png"))

# --- cover, 600x900 ---
W, H = 600, 900
cover = vgrad(W, H, (13, 16, 33), (27, 37, 71)).convert("RGBA")
d = ImageDraw.Draw(cover)
stars(d, W, H, 80, 7, avoid=(150, 180, 450, 500))
glow(cover, W // 2, 330, 190)
e = egg.resize((256, 256), Image.NEAREST)
cover.alpha_composite(e, (W // 2 - 128, 200))
d = ImageDraw.Draw(cover)
fb, fr = ImageFont.truetype(BOLD, 64), ImageFont.truetype(REG, 23)
center_spaced(d, W // 2, 545, "EGG OF TIME", fb, TITLE, 7)
center_spaced(d, W // 2, 645, "A NATIVE PORT OF", fr, SUB, 3)
center_spaced(d, W // 2, 678, "CHRONO TRIGGER (DS)", fr, SUB, 3)
center_spaced(d, W // 2, 838, "ARMADA  ·  AARCH64", ImageFont.truetype(REG, 17), FAINT, 3)
cover.convert("RGB").save(os.path.join(OUT, "cover-600x900.png"))

# --- hero, 1920x600 ---
W, H = 1920, 600
hero = vgrad(W, H, (13, 16, 33), (27, 37, 71)).convert("RGBA")
d = ImageDraw.Draw(hero)
stars(d, W, H, 130, 11, avoid=(430, 120, 1500, 500))
glow(hero, 330, 300, 210)
e = egg.resize((320, 320), Image.NEAREST)
hero.alpha_composite(e, (330 - 160, 300 - 160))
d = ImageDraw.Draw(hero)
fb = ImageFont.truetype(BOLD, 118)
fr = ImageFont.truetype(REG, 34)
x0 = 590
spaced(d, (x0, 168), "EGG OF TIME", fb, TITLE, 10)
spaced(d, (x0 + 4, 330), "A NATIVE PORT OF CHRONO TRIGGER (DS)", fr, SUB, 4)
spaced(d, (x0 + 4, 396), "STEAMOS-LIKE LINUX FOR ARM HANDHELDS", ImageFont.truetype(REG, 22), FAINT, 4)
hero.convert("RGB").save(os.path.join(OUT, "hero-1920x600.png"))

for f in sorted(os.listdir(OUT)):
    p = os.path.join(OUT, f)
    print(f, Image.open(p).size, os.path.getsize(p))
