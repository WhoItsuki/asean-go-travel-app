"""Original travel scenes for ASEAN Go Travel screens (no photos, no third-party art).

Run from asean-go-travel-mobile: python tool/draw_travel_scenes.py (needs Pillow).
Writes assets/scenes/{hero,flight,hotel,food,journey}.jpg at 1200x675.
"""
import math
import os
import random
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from PIL import Image, ImageDraw  # noqa: E402

from draw_city_art import W, H, airplane, clouds, glow, hills, palm, sky, water  # noqa: E402

OUT = 'assets/scenes'


def save(img, name):
    img.convert('RGB').resize((1200, 675), Image.LANCZOS).save(f'{OUT}/{name}.jpg', quality=84, optimize=True, progressive=True)


def dotted_arc(d, start, end, lift, color, r=7, gap=38):
    (x0, y0), (x1, y1) = start, end
    n = int(math.dist(start, end) / gap)
    for i in range(n + 1):
        t = i / n
        x = x0 + (x1 - x0) * t
        y = y0 + (y1 - y0) * t - lift * math.sin(math.pi * t)
        d.ellipse([x - r, y - r, x + r, y + r], fill=color)


def pin(d, x, y, s, color):
    d.ellipse([x - 26 * s, y - 70 * s, x + 26 * s, y - 18 * s], fill=color)
    d.polygon([(x - 22 * s, y - 36 * s), (x + 22 * s, y - 36 * s), (x, y)], fill=color)
    d.ellipse([x - 10 * s, y - 54 * s, x + 10 * s, y - 34 * s], fill=(255, 255, 255))


# ---------- Home / sign-in: sunrise over islands with a route ----------
def hero():
    img = Image.new('RGBA', (W, H))
    sky(img, [(0, (20, 87, 79)), (0.4, (60, 140, 140)), (0.7, (240, 190, 130)), (1, (255, 215, 160))])
    glow(img, (1750, 820), 150, (255, 225, 150))
    d = ImageDraw.Draw(img)
    clouds(d, [(380, 300, 80), (1250, 220, 60), (2150, 420, 70)], (255, 240, 225))
    water(d, 880, (40, 120, 140), (120, 190, 200))
    # islands
    for cx, w, h, g in [(420, 520, 170, (40, 110, 80)), (1250, 360, 110, (50, 125, 85)), (2050, 600, 200, (35, 100, 75))]:
        d.pieslice([cx - w / 2, 880 - h, cx + w / 2, 880 + h], 180, 360, fill=g)
    palm(d, 330, 800, 260, 60, (90, 65, 40), (30, 95, 60))
    palm(d, 2120, 760, 300, -70, (90, 65, 40), (30, 95, 60))
    dotted_arc(d, (420, 760), (2050, 720), 420, (255, 255, 255))
    pin(d, 420, 760, 1.4, (227, 190, 105))
    pin(d, 2050, 720, 1.4, (227, 190, 105))
    airplane(img, 1250, 330, 520, angle=4)
    save(img, 'hero')


# ---------- Flight card: jet taking off past the terminal ----------
def flight():
    img = Image.new('RGBA', (W, H))
    sky(img, [(0, (90, 160, 225)), (0.75, (190, 225, 245)), (1, (225, 240, 248))])
    d = ImageDraw.Draw(img)
    clouds(d, [(420, 250, 90), (1450, 170, 70), (2100, 330, 60)], (255, 255, 255))
    hills(d, 980, 50, 0.002, 1.0, (120, 170, 150))
    # terminal and tower
    d.rectangle([180, 820, 1300, 1050], fill=(215, 225, 235))
    d.polygon([(150, 820), (1330, 820), (1250, 760), (230, 760)], fill=(190, 205, 220))
    for x in range(220, 1280, 70):
        d.rectangle([x, 860, x + 46, 1000], fill=(110, 160, 200))
    d.rectangle([2150, 640, 2210, 1050], fill=(205, 215, 228))
    d.polygon([(2100, 640), (2260, 640), (2230, 560), (2130, 560)], fill=(90, 140, 180))
    d.rectangle([2100, 630, 2260, 650], fill=(170, 185, 205))
    # runway
    d.rectangle([0, 1050, W, H], fill=(110, 115, 125))
    for x in range(40, W, 260):
        d.rectangle([x, 1180, x + 150, 1200], fill=(250, 250, 250))
    d.rectangle([0, 1050, W, 1065], fill=(90, 160, 90))
    airplane(img, 1700, 520, 820, angle=12, trail=False)
    save(img, 'flight')


# ---------- Hotel card: resort with pool at dusk ----------
def hotel():
    img = Image.new('RGBA', (W, H))
    sky(img, [(0, (60, 80, 150)), (0.5, (230, 140, 130)), (1, (255, 200, 150))])
    glow(img, (1900, 520), 90, (255, 225, 160))
    d = ImageDraw.Draw(img)
    # hotel building
    d.rectangle([520, 330, 1880, 960], fill=(245, 236, 220))
    d.polygon([(470, 330), (1930, 330), (1830, 250), (570, 250)], fill=(170, 90, 70))
    rnd = random.Random(3)
    for row in range(6):
        for col in range(11):
            x, y = 590 + col * 118, 380 + row * 92
            lit = rnd.random() < 0.6
            d.rectangle([x, y, x + 74, y + 58], fill=(255, 210, 130) if lit else (120, 140, 170))
            d.rectangle([x - 8, y + 58, x + 82, y + 66], fill=(200, 190, 175))
    d.rectangle([1080, 840, 1320, 960], fill=(120, 80, 60))
    d.rectangle([1050, 800, 1350, 840], fill=(20, 87, 79))
    # pool deck
    d.rectangle([0, 960, W, H], fill=(235, 220, 195))
    d.rounded_rectangle([320, 1030, 2080, 1260], radius=60, fill=(70, 190, 210))
    for y in range(1060, 1240, 34):
        d.line([(380, y), (2020, y)], fill=(140, 220, 235), width=5)
    for x in (250, 2150):
        palm(d, x, 1010, 560, 60 if x < 1000 else -60, (110, 80, 50), (40, 110, 60))
    # loungers and umbrella
    for x in (420, 760, 1600, 1940):
        d.polygon([(x, 1300), (x + 200, 1300), (x + 230, 1270), (x + 30, 1270)], fill=(255, 255, 255))
    d.polygon([(1180, 1290), (1220, 1290), (1210, 1150), (1190, 1150)], fill=(120, 90, 60))
    d.pieslice([1050, 1100, 1350, 1220], 180, 360, fill=(227, 190, 105))
    save(img, 'hotel')


# ---------- Food card: top-down table spread ----------
def food():
    img = Image.new('RGBA', (W, H), (150, 100, 65, 255))
    d = ImageDraw.Draw(img)
    for y in range(0, H, 90):
        d.line([(0, y), (W, y)], fill=(130, 85, 55), width=6)
    # banana leaf
    d.ellipse([300, 140, 2100, 1260], fill=(60, 140, 70))
    d.line([(320, 700), (2080, 700)], fill=(110, 180, 100), width=10)
    for k in range(-6, 7):
        d.line([(1200 + k * 130, 700), (1200 + k * 150 + 160, 300 if k % 2 else 1100)], fill=(80, 160, 85), width=5)
    # rice mound
    d.ellipse([920, 430, 1480, 900], fill=(250, 248, 240))
    d.ellipse([1000, 470, 1150, 560], fill=(255, 255, 255))
    # rendang
    d.ellipse([520, 300, 900, 640], fill=(245, 240, 230))
    for i in range(9):
        x, y = 600 + (i % 3) * 90, 360 + (i // 3) * 80
        d.rounded_rectangle([x, y, x + 80, y + 60], radius=20, fill=(110, 55, 30))
    # curry bowl
    d.ellipse([1500, 260, 1920, 640], fill=(245, 240, 230))
    d.ellipse([1540, 300, 1880, 600], fill=(230, 150, 50))
    for x, y in [(1620, 380), (1740, 450), (1650, 520)]:
        d.ellipse([x, y, x + 70, y + 60], fill=(250, 210, 120))
    # satay sticks
    for i in range(4):
        y = 860 + i * 70
        d.line([(1520, y), (2050, y - 90)], fill=(200, 160, 110), width=10)
        for k in range(4):
            x = 1600 + k * 95
            yy = y - (x - 1520) * 90 / 530
            d.rounded_rectangle([x, yy - 26, x + 80, yy + 26], radius=14, fill=(150, 75, 35))
    # sambal and egg
    d.ellipse([560, 820, 820, 1080], fill=(245, 240, 230))
    d.ellipse([600, 860, 780, 1040], fill=(200, 40, 40))
    d.ellipse([880, 960, 1140, 1190], fill=(255, 255, 255))
    d.ellipse([960, 1030, 1060, 1120], fill=(250, 190, 40))
    # drink
    d.ellipse([170, 980, 420, 1230], fill=(245, 240, 230))
    d.ellipse([200, 1010, 390, 1200], fill=(230, 160, 110))
    save(img, 'food')


# ---------- Bookings: suitcase, passport and boarding pass ----------
def journey():
    img = Image.new('RGBA', (W, H))
    sky(img, [(0, (233, 242, 236)), (1, (250, 248, 242))])
    d = ImageDraw.Draw(img)
    dotted_arc(d, (300, 520), (2150, 420), 260, (20, 87, 79), r=8)
    airplane(img, 1320, 230, 360, angle=3, trail=False)
    d = ImageDraw.Draw(img)
    # suitcase
    d.rounded_rectangle([380, 560, 940, 1240], radius=50, fill=(20, 87, 79))
    d.rounded_rectangle([560, 470, 760, 580], radius=30, outline=(14, 60, 55), width=26)
    for x in (500, 820):
        d.rectangle([x, 560, x + 24, 1240], fill=(14, 60, 55))
    for x in (450, 870):
        d.ellipse([x - 30, 1220, x + 30, 1280], fill=(40, 40, 45))
    d.rounded_rectangle([600, 760, 720, 840], radius=10, fill=(227, 190, 105))
    # boarding pass
    d.rounded_rectangle([1080, 640, 2080, 1100], radius=36, fill=(255, 255, 255))
    d.rounded_rectangle([1080, 640, 2080, 760], radius=36, fill=(227, 190, 105))
    d.rectangle([1080, 720, 2080, 760], fill=(227, 190, 105))
    for y in range(780, 1090, 36):
        d.ellipse([1740, y, 1756, y + 16], fill=(200, 205, 205))
    for i, w in enumerate([420, 300, 360]):
        d.rounded_rectangle([1140, 810 + i * 80, 1140 + w, 846 + i * 80], radius=14, fill=(200, 215, 210))
    for k in range(14):
        x = 1800 + k * 18
        d.rectangle([x, 820, x + (10 if k % 3 else 5), 1040], fill=(30, 40, 45))
    # passport
    d.rounded_rectangle([980, 900, 1300, 1330], radius=26, fill=(130, 40, 50))
    d.ellipse([1070, 1010, 1210, 1150], outline=(227, 190, 105), width=10)
    d.rectangle([1060, 1200, 1220, 1220], fill=(227, 190, 105))
    save(img, 'journey')


if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    for f in (hero, flight, hotel, food, journey):
        f()
    print('done')
