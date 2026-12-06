"""Original illustrated city postcards for ASEAN Go Travel (no photos, no third-party art)."""
import math
import random
from PIL import Image, ImageDraw, ImageFilter

W, H = 2400, 1350  # drawn at 2x, saved at 1200x675
OUT = 'assets/cities'  # run from asean-go-travel-mobile: python tool/draw_city_art.py (needs Pillow)


def lerp(a, b, t):
    return tuple(int(a[i] + (b[i] - a[i]) * t) for i in range(3))


def sky(img, stops):
    d = ImageDraw.Draw(img)
    for y in range(H):
        t = y / H
        for i in range(len(stops) - 1):
            p0, c0 = stops[i]
            p1, c1 = stops[i + 1]
            if p0 <= t <= p1:
                d.line([(0, y), (W, y)], fill=lerp(c0, c1, (t - p0) / (p1 - p0)))
                break


def glow(img, xy, r, color, strength=120):
    layer = Image.new('RGBA', img.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    x, y = xy
    d.ellipse([x - r * 2.2, y - r * 2.2, x + r * 2.2, y + r * 2.2], fill=color + (strength // 3,))
    layer = layer.filter(ImageFilter.GaussianBlur(r))
    img.alpha_composite(layer)
    d = ImageDraw.Draw(img)
    d.ellipse([x - r, y - r, x + r, y + r], fill=color + (255,))


def clouds(d, items, color):
    for x, y, s in items:
        for dx, dy, r in [(-1.1, 0.2, 0.55), (-0.4, -0.15, 0.75), (0.4, -0.05, 0.65), (1.1, 0.25, 0.5)]:
            rr = r * s
            d.ellipse([x + dx * s - rr, y + dy * s - rr, x + dx * s + rr, y + dy * s + rr], fill=color)
        d.rectangle([x - 1.3 * s, y + 0.1 * s, x + 1.3 * s, y + 0.55 * s], fill=color)


def hills(d, base, amp, freq, phase, color, step=8):
    pts = [(0, H)]
    for x in range(0, W + step, step):
        y = base - amp * (0.6 * math.sin(x * freq + phase) + 0.4 * math.sin(x * freq * 2.3 + phase * 1.7))
        pts.append((x, y))
    pts.append((W, H))
    d.polygon(pts, fill=color)


def skyline(d, base, color, seed, minw=60, maxw=150, minh=120, maxh=380, windows=None):
    rnd = random.Random(seed)
    x = -20
    while x < W:
        w = rnd.randint(minw, maxw)
        h = rnd.randint(minh, maxh)
        d.rectangle([x, base - h, x + w, base], fill=color)
        if windows:
            for wy in range(int(base - h + 20), int(base - 20), 34):
                for wx in range(x + 14, x + w - 18, 26):
                    if rnd.random() < 0.55:
                        d.rectangle([wx, wy, wx + 10, wy + 14], fill=windows)
        x += w + rnd.randint(4, 18)


def water(d, top, color, line):
    d.rectangle([0, top, W, H], fill=color)
    rnd = random.Random(top)
    for _ in range(90):
        y = rnd.randint(int(top) + 10, H - 10)
        x = rnd.randint(0, W)
        L = rnd.randint(40, 180)
        d.line([(x, y), (x + L, y)], fill=line, width=4)


def tree(d, x, base, s, trunk, leaf):
    d.rectangle([x - 8 * s, base - 60 * s, x + 8 * s, base], fill=trunk)
    d.ellipse([x - 50 * s, base - 150 * s, x + 50 * s, base - 50 * s], fill=leaf)


def palm(d, x, base, h, lean, trunk, leaf):
    top = (x + lean, base - h)
    d.line([(x, base), (x + lean * 0.5, base - h * 0.5), top], fill=trunk, width=18)
    for ang in [-160, -130, -100, -70, -40, -15, 20]:
        a = math.radians(ang)
        L = 150
        end = (top[0] + L * math.cos(a), top[1] + L * math.sin(a) * 0.6 + 40)
        mid = (top[0] + L * 0.5 * math.cos(a), top[1] + L * 0.5 * math.sin(a) * 0.6 - 10)
        d.line([top, mid, end], fill=leaf, width=22, joint='curve')


def airplane(img, cx, cy, length, angle=8, facing=1, body=(250, 250, 252), accent=(20, 87, 79),
             trail=True, lights=False):
    """Side view of a passenger jet centred at (cx, cy). angle > 0 climbs; facing -1 flies left."""
    L = int(length)
    lw, lh = int(L * 2.2), int(L * 0.9)
    layer = Image.new('RGBA', (lw, lh), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    ox, c = lw - L - int(L * 0.05), lh / 2  # plane occupies the right part; trail goes left
    shade = tuple(max(0, v - 38) for v in body)

    def P(x, y):
        return (ox + x * L, c + y * L)

    if trail:
        for i, (dy, w) in enumerate([(-0.012, 0.016), (0.03, 0.012)]):
            for k in range(60):
                t = k / 60
                x0 = ox + 0.06 * L - t * (lw * 0.62)
                a = int(150 * (1 - t) ** 1.6)
                d.line([(x0, c + dy * L), (x0 - lw * 0.012, c + dy * L)], fill=(255, 255, 255, a), width=max(2, int(w * L)))
    # far wing and stabiliser (behind the body)
    d.polygon([P(0.47, -0.02), P(0.58, -0.02), P(0.44, -0.2), P(0.39, -0.2)], fill=shade)
    d.polygon([P(0.1, -0.02), P(0.18, -0.02), P(0.08, -0.1), P(0.05, -0.1)], fill=shade)
    # tail fin
    d.polygon([P(0.08, -0.03), P(0.02, -0.25), P(0.11, -0.25), P(0.24, -0.04)], fill=accent)
    # fuselage and nose
    d.rounded_rectangle([P(0.05, -0.065), P(0.9, 0.065)], radius=int(0.065 * L), fill=body)
    d.ellipse([P(0.82, -0.065), P(0.99, 0.065)], fill=body)
    d.polygon([P(0.05, -0.065), P(0.05, 0.02), P(0.0, -0.03)], fill=body)
    d.rectangle([P(0.08, 0.025), P(0.88, 0.045)], fill=accent)  # cheat line
    d.ellipse([P(0.9, -0.045), P(0.96, -0.012)], fill=(60, 80, 110))  # cockpit window
    for k in range(14):
        x = 0.24 + k * 0.045
        d.ellipse([P(x, -0.03), P(x + 0.018, -0.008)], fill=(90, 120, 150))
    # near wing with engine
    d.polygon([P(0.42, 0.02), P(0.58, 0.02), P(0.36, 0.3), P(0.29, 0.3)], fill=shade)
    d.polygon([P(0.1, 0.0), P(0.2, 0.0), P(0.07, 0.12), P(0.04, 0.12)], fill=shade)
    d.rounded_rectangle([P(0.42, 0.06), P(0.56, 0.12)], radius=int(0.03 * L), fill=(205, 210, 220))
    d.ellipse([P(0.535, 0.06), P(0.57, 0.12)], fill=(70, 80, 95))
    if lights:
        for (x, y), col in [((0.31, 0.3), (255, 80, 80)), ((0.02, -0.25), (255, 255, 255)), ((0.42, -0.2), (90, 255, 140))]:
            px, py = P(x, y)
            d.ellipse([px - 9, py - 9, px + 9, py + 9], fill=col + (255,))
    layer = layer.rotate(angle, resample=Image.BICUBIC, expand=True)
    if facing < 0:
        layer = layer.transpose(Image.FLIP_LEFT_RIGHT)
    # place so the plane body (not the trail) sits at (cx, cy)
    x = int(cx - layer.width * (0.72 if facing > 0 else 0.28))
    y = int(cy - layer.height / 2)
    img.alpha_composite(layer, (max(0, x), max(0, y)), (max(0, -x), max(0, -y)))


def save(img, name):
    img = img.convert('RGB').resize((1200, 675), Image.LANCZOS)
    img.save(f'{OUT}/{name}.jpg', quality=84, optimize=True, progressive=True)


# ---------- Kuala Lumpur: twin towers and tower at sunset ----------
def kul():
    img = Image.new('RGBA', (W, H))
    sky(img, [(0, (64, 52, 120)), (0.45, (232, 120, 110)), (0.75, (255, 196, 120)), (1, (255, 214, 150))])
    glow(img, (1750, 640), 110, (255, 230, 160))
    d = ImageDraw.Draw(img)
    clouds(d, [(500, 260, 90), (1500, 200, 70), (2050, 330, 60)], (255, 205, 190))
    skyline(d, 1080, (120, 80, 120), 1, windows=(255, 210, 140))
    # twin towers
    for cx in (1030, 1330):
        tiers = [(0, 130), (330, 118), (480, 104), (580, 88), (650, 70), (700, 52), (735, 36)]
        base = 1150
        for i, (rise, half) in enumerate(tiers):
            top = base - (tiers[i + 1][0] if i + 1 < len(tiers) else 760)
            d.rectangle([cx - half, top, cx + half, base - rise], fill=(205, 205, 222))
            d.rectangle([cx - half, top, cx - half + 14, base - rise], fill=(170, 170, 196))
        d.polygon([(cx - 14, base - 760), (cx + 14, base - 760), (cx, base - 1000)], fill=(220, 220, 235))
        for y in range(base - 740, base - 20, 30):
            d.line([(cx - 25, y), (cx + 25, y)], fill=(150, 150, 185), width=3)
    d.rectangle([1160, 690, 1200, 718], fill=(190, 190, 210))  # skybridge
    d.polygon([(1160, 718), (1200, 718), (1230, 820), (1130, 820)], outline=(190, 190, 210), width=6)
    # KL tower
    tx = 1880
    d.polygon([(tx - 40, 1150), (tx + 40, 1150), (tx + 16, 560), (tx - 16, 560)], fill=(200, 196, 220))
    d.ellipse([tx - 80, 480, tx + 80, 590], fill=(215, 210, 230))
    d.rectangle([tx - 85, 525, tx + 85, 545], fill=(170, 160, 200))
    d.line([(tx, 480), (tx, 300)], fill=(215, 210, 230), width=10)
    hills(d, 1190, 25, 0.004, 1, (38, 110, 80))
    for x in range(60, W, 170):
        tree(d, x, 1300, 1.0 + (x % 3) * 0.15, (60, 50, 40), (46, 130, 90))
    d.rectangle([0, 1300, W, H], fill=(36, 96, 70))
    airplane(img, 600, 470, 430, angle=9)
    save(img, 'kul')


# ---------- Singapore: hotel with sky deck, garden trees, bay ----------
def sin():
    img = Image.new('RGBA', (W, H))
    sky(img, [(0, (24, 40, 92)), (0.5, (70, 90, 170)), (0.8, (240, 150, 160)), (1, (250, 190, 170))])
    d = ImageDraw.Draw(img)
    rnd = random.Random(5)
    for _ in range(80):
        x, y = rnd.randint(0, W), rnd.randint(0, 500)
        d.ellipse([x, y, x + 5, y + 5], fill=(255, 255, 230))
    glow(img, (380, 260), 60, (255, 248, 220))
    d = ImageDraw.Draw(img)
    skyline(d, 900, (60, 60, 120), 9, minh=200, maxh=520, windows=(255, 220, 150))
    # three hotel towers with a long deck on top
    for cx in (1000, 1240, 1480):
        d.polygon([(cx - 70, 900), (cx + 70, 900), (cx + 60, 420), (cx - 40, 420)], fill=(210, 214, 232))
        d.polygon([(cx - 40, 420), (cx + 60, 420), (cx + 50, 900), (cx + 20, 900)], fill=(180, 186, 214))
        for y in range(440, 890, 26):
            d.line([(cx - 50, y), (cx + 55, y)], fill=(160, 166, 200), width=3)
    d.polygon([(880, 395), (1720, 380), (1720, 420), (880, 425)], fill=(225, 228, 240))
    d.ellipse([1640, 370, 1760, 430], fill=(225, 228, 240))
    water(d, 900, (36, 60, 120), (120, 140, 200))
    # reflections
    for cx in (1000, 1240, 1480):
        d.rectangle([cx - 50, 910, cx + 50, 1090], fill=(80, 100, 160))
    # garden super trees
    for x, h, c in [(260, 520, (150, 80, 160)), (440, 640, (60, 160, 150)), (620, 470, (200, 90, 130)),
                    (1900, 560, (60, 160, 150)), (2120, 460, (150, 80, 160))]:
        base = 1200
        d.polygon([(x - 26, base), (x + 26, base), (x + 12, base - h + 90), (x - 12, base - h + 90)], fill=(70, 70, 90))
        d.polygon([(x - 12, base - h + 90), (x + 12, base - h + 90), (x + 110, base - h), (x - 110, base - h)], fill=c)
        for k in range(-100, 101, 25):
            d.line([(x, base - h + 90), (x + k, base - h)], fill=(250, 220, 120), width=3)
    d.rectangle([0, 1200, W, H], fill=(30, 70, 60))
    airplane(img, 1900, 250, 380, angle=6, facing=-1, body=(230, 232, 245), lights=True)
    save(img, 'sin')


# ---------- Bangkok: temple tower by the river ----------
def bkk():
    img = Image.new('RGBA', (W, H))
    sky(img, [(0, (120, 170, 220)), (0.55, (250, 210, 160)), (1, (255, 225, 175))])
    glow(img, (1950, 300), 85, (255, 240, 190))
    d = ImageDraw.Draw(img)
    clouds(d, [(450, 230, 85), (2250, 520, 55)], (255, 245, 235))
    skyline(d, 900, (190, 170, 170), 3, minh=80, maxh=260)

    def prang(cx, base, h, w, col, shade):
        tiers = 7
        for i in range(tiers):
            y0 = base - h * i / tiers
            y1 = base - h * (i + 1) / tiers
            w0 = w * (1 - i / tiers * 0.82)
            w1 = w * (1 - (i + 1) / tiers * 0.82)
            d.polygon([(cx - w0, y0), (cx + w0, y0), (cx + w1, y1 + 10), (cx - w1, y1 + 10)], fill=col)
            d.ellipse([cx - w1 - 6, y1 - 8, cx + w1 + 6, y1 + 26], fill=shade)
            for k in range(-int(w0) + 20, int(w0) - 10, 34):
                d.ellipse([cx + k, (y0 + y1) / 2, cx + k + 12, (y0 + y1) / 2 + 12], fill=(230, 140, 120))
        d.polygon([(cx - 10, base - h), (cx + 10, base - h), (cx, base - h - 140)], fill=shade)

    prang(780, 900, 380, 120, (245, 236, 220), (225, 200, 170))
    prang(1680, 900, 380, 120, (245, 236, 220), (225, 200, 170))
    prang(1230, 900, 640, 210, (250, 242, 228), (230, 205, 175))
    d.rectangle([600, 890, 1860, 930], fill=(220, 190, 160))
    water(d, 930, (150, 120, 90), (205, 175, 140))
    # long-tail boat
    d.polygon([(500, 1130), (980, 1130), (1040, 1080), (940, 1165), (540, 1165)], fill=(150, 40, 50))
    d.rectangle([640, 1080, 860, 1130], fill=(250, 210, 90))
    d.polygon([(620, 1080), (880, 1080), (850, 1050), (650, 1050)], fill=(200, 60, 60))
    airplane(img, 1680, 190, 380, angle=6, facing=-1)
    save(img, 'bkk')


# ---------- Chiang Mai: golden stupa on a green hill, lanterns ----------
def cnx():
    img = Image.new('RGBA', (W, H))
    sky(img, [(0, (40, 40, 100)), (0.5, (130, 90, 150)), (0.85, (245, 160, 120)), (1, (250, 190, 140))])
    d = ImageDraw.Draw(img)
    hills(d, 820, 90, 0.002, 0.5, (90, 90, 140))
    hills(d, 930, 110, 0.0026, 2.0, (60, 110, 100))
    hills(d, 1080, 70, 0.003, 4.0, (40, 95, 75))
    # golden stupa
    cx, base = 1200, 880
    d.rectangle([cx - 230, base - 60, cx + 230, base], fill=(200, 150, 60))
    d.rectangle([cx - 180, base - 110, cx + 180, base - 60], fill=(220, 170, 70))
    d.pieslice([cx - 160, base - 330, cx + 160, base - 30], 180, 360, fill=(240, 190, 80))
    for i in range(9):
        w = 60 - i * 6
        y = base - 180 - i * 28
        d.ellipse([cx - w, y - 14, cx + w, y + 14], fill=(250, 205, 90))
    d.polygon([(cx - 8, base - 420), (cx + 8, base - 420), (cx, base - 560)], fill=(255, 220, 110))
    glow(img, (cx, base - 300), 10, (255, 225, 140), 60)
    d = ImageDraw.Draw(img)
    rnd = random.Random(11)
    for _ in range(26):
        x, y = rnd.randint(80, W - 80), rnd.randint(80, 640)
        s = rnd.uniform(0.6, 1.3)
        glow(img, (x, y + 18 * s), int(14 * s), (255, 170, 80), 90)
        d = ImageDraw.Draw(img)
        d.rounded_rectangle([x - 18 * s, y, x + 18 * s, y + 44 * s], radius=int(10 * s), fill=(255, 190, 100))
    d.rectangle([0, 1250, W, H], fill=(30, 70, 55))
    airplane(img, 1880, 170, 300, angle=7, facing=-1, body=(235, 230, 245), lights=True)
    save(img, 'cnx')


# ---------- Penang: heritage shophouses, hill pagoda, sea ----------
def pen():
    img = Image.new('RGBA', (W, H))
    sky(img, [(0, (110, 180, 230)), (0.7, (200, 230, 245)), (1, (230, 240, 245))])
    d = ImageDraw.Draw(img)
    clouds(d, [(400, 220, 80), (1200, 170, 70), (2000, 260, 90)], (255, 255, 255))
    hills(d, 640, 140, 0.0016, 1.2, (70, 140, 100))
    # pagoda on the hill
    cx, base = 1650, 560
    d.ellipse([cx - 420, base - 40, cx + 420, base + 260], fill=(70, 140, 100))
    for i in range(7):
        w = 70 - i * 7
        y = base - i * 40
        d.rectangle([cx - w + 10, y - 34, cx + w - 10, y], fill=(250, 245, 235))
        d.polygon([(cx - w - 14, y - 30), (cx + w + 14, y - 30), (cx + w - 10, y - 46), (cx - w + 10, y - 46)], fill=(200, 70, 60))
    d.polygon([(cx - 6, base - 290), (cx + 6, base - 290), (cx, base - 350)], fill=(230, 180, 60))
    water(d, 760, (60, 140, 180), (150, 205, 225))
    # shophouses
    colors = [(244, 200, 120), (150, 200, 190), (240, 160, 150), (190, 200, 240), (250, 225, 150), (170, 215, 170), (235, 180, 200)]
    x = 0
    i = 0
    while x < W:
        w = 340
        c = colors[i % len(colors)]
        top = 900
        d.rectangle([x, top, x + w, 1290], fill=c)
        d.polygon([(x - 10, top), (x + w + 10, top), (x + w - 20, top - 60), (x + 20, top - 60)], fill=(170, 70, 50))
        for k in range(3):
            wx = x + 40 + k * 100
            d.rectangle([wx, top + 50, wx + 60, top + 150], fill=(90, 120, 110))
            d.line([(wx + 30, top + 50), (wx + 30, top + 150)], fill=c, width=5)
        d.rectangle([x, 1100, x + w, 1120], fill=(255, 255, 255))
        for k in range(3):
            ax = x + 20 + k * 105
            d.rectangle([ax, 1150, ax + 90, 1290], fill=(80, 60, 50))
            d.pieslice([ax, 1110, ax + 90, 1190], 180, 360, fill=(80, 60, 50))
        x += w
        i += 1
    d.rectangle([0, 1290, W, H], fill=(150, 140, 130))
    airplane(img, 780, 330, 420, angle=8)
    save(img, 'pen')


# ---------- Bali: rice terraces, split temple gate, palms, sunset sea ----------
def dps():
    img = Image.new('RGBA', (W, H))
    sky(img, [(0, (250, 150, 110)), (0.45, (255, 190, 130)), (0.6, (255, 215, 160)), (1, (255, 225, 170))])
    glow(img, (1200, 560), 120, (255, 235, 170))
    d = ImageDraw.Draw(img)
    d.rectangle([0, 600, W, 720], fill=(240, 150, 120))
    for y in range(610, 720, 18):
        d.line([(900, y), (1500, y)], fill=(255, 210, 160), width=5)
    # terraces
    greens = [(120, 170, 70), (100, 155, 60), (140, 185, 80), (90, 145, 55), (125, 175, 70), (80, 130, 50)]
    for i, g in enumerate(greens):
        hills(d, 760 + i * 95, 40, 0.0022, i * 1.3, g)
        hills(d, 770 + i * 95, 40, 0.0022, i * 1.3, (170, 210, 120) if i % 2 else (150, 195, 100), step=8) if False else None
    # split gate
    def half(x0, flip):
        steps = 8
        for s in range(steps):
            y0 = 1250 - s * 75
            w = 260 - s * 28
            if flip:
                d.rectangle([x0 - w, y0 - 75, x0, y0], fill=(120, 80, 60) if s % 2 else (150, 100, 75))
            else:
                d.rectangle([x0, y0 - 75, x0 + w, y0], fill=(120, 80, 60) if s % 2 else (150, 100, 75))
    half(1150, True)
    half(1250, False)
    d.rectangle([1150, 1250, 1250, H], fill=(200, 180, 150))
    palm(d, 280, 1300, 620, 120, (110, 80, 50), (40, 110, 60))
    palm(d, 2100, 1300, 560, -140, (110, 80, 50), (40, 110, 60))
    d.rectangle([0, 1300, W, H], fill=(70, 120, 50))
    airplane(img, 1800, 300, 400, angle=7, facing=-1)
    save(img, 'dps')


# ---------- Jakarta: national monument with gold flame ----------
def jkt():
    img = Image.new('RGBA', (W, H))
    sky(img, [(0, (80, 150, 220)), (0.7, (180, 215, 240)), (1, (220, 235, 245))])
    d = ImageDraw.Draw(img)
    clouds(d, [(500, 280, 90), (1700, 220, 80), (2150, 380, 60)], (255, 255, 255))
    skyline(d, 1050, (120, 140, 170), 21, minh=200, maxh=560, windows=(200, 220, 240))
    cx = 1200
    # cup platform base
    d.polygon([(cx - 420, 1150), (cx + 420, 1150), (cx + 340, 1060), (cx - 340, 1060)], fill=(240, 238, 230))
    d.polygon([(cx - 340, 1060), (cx + 340, 1060), (cx + 380, 1020), (cx - 380, 1020)], fill=(225, 222, 210))
    # obelisk
    d.polygon([(cx - 70, 1020), (cx + 70, 1020), (cx + 34, 330), (cx - 34, 330)], fill=(248, 246, 240))
    d.polygon([(cx + 10, 1020), (cx + 70, 1020), (cx + 34, 330), (cx + 6, 330)], fill=(220, 218, 210))
    d.rectangle([cx - 60, 300, cx + 60, 335], fill=(230, 228, 218))
    # gold flame
    d.polygon([(cx - 40, 300), (cx + 40, 300), (cx + 55, 240), (cx + 20, 200), (cx + 30, 150), (cx, 90),
               (cx - 25, 160), (cx - 50, 210), (cx - 55, 250)], fill=(240, 190, 50))
    d.polygon([(cx - 15, 300), (cx + 20, 300), (cx + 25, 250), (cx + 5, 200), (cx - 15, 240)], fill=(255, 220, 100))
    for x in range(80, W, 160):
        if abs(x - cx) > 460:
            tree(d, x, 1260, 1.1, (70, 55, 40), (50, 130, 80))
    d.rectangle([0, 1150, W, H], fill=(60, 140, 80))
    d.rectangle([0, 1250, W, H], fill=(50, 120, 70))
    airplane(img, 1700, 330, 400, angle=7, facing=-1)
    save(img, 'jkt')


if __name__ == '__main__':
    import os
    os.makedirs(OUT, exist_ok=True)
    for f in (kul, sin, bkk, cnx, pen, dps, jkt):
        f()
    print('done')
