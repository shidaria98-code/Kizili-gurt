"""Рисует три акварельно-гуашевых спрайта для болота Нюр: камыш с рогозом,
кочку осоки и кувшинки. Скрипт нужен, чтобы картинки можно было переделать
под рисовку журнала; запуск: python3 tools/paint_marsh.py"""
import math, random, os
from PIL import Image, ImageDraw, ImageFilter, ImageChops

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "project", "data", "yard")
S = 2
N = 512 * S
rnd = random.Random(7)


def jitter(c, a=14):
    return tuple(max(0, min(255, int(v + rnd.uniform(-a, a)))) for v in c) + (255,)


def blade(d, x, y, length, bend, width, color, lean=0.0):
    pts_l, pts_r = [], []
    steps = 18
    for i in range(steps + 1):
        t = i / steps
        cx = x + lean * length * t + bend * length * t * t
        cy = y - length * t
        w = width * math.sin(math.pi * min(1, t * 1.15)) ** .8 * (1 - t * .55)
        pts_l.append((cx - w, cy))
        pts_r.append((cx + w, cy))
    d.polygon(pts_l + pts_r[::-1], fill=color)
    hl = tuple(min(255, int(v + 38)) for v in color[:3]) + (255,)
    mid = [((a[0] + b[0]) / 2 - width * .25, a[1]) for a, b in zip(pts_l, pts_r)]
    d.line(mid[2:-3], fill=hl, width=max(2, int(width * .35)))


def finish(img):
    img = img.resize((N // S, N // S), Image.LANCZOS)
    a = img.split()[3].filter(ImageFilter.GaussianBlur(.7))
    noise = Image.effect_noise(img.size, 28).convert("L")
    rgb = img.convert("RGB")
    lum = ImageChops.add(rgb, Image.merge("RGB", [noise] * 3), scale=1, offset=-128)
    rgb = Image.blend(rgb, lum, .22)
    return Image.merge("RGBA", (*rgb.split(), a))


def reeds():
    img = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    base = N - 18 * S
    greens = [(70, 104, 46), (92, 124, 52), (122, 142, 60), (62, 92, 52), (150, 150, 70)]
    for i in range(30):
        x = N / 2 + rnd.uniform(-150, 150) * S
        blade(d, x, base + rnd.uniform(-8, 8), rnd.uniform(240, 430) * S, rnd.uniform(-.25, .25),
              rnd.uniform(7, 13) * S, jitter(rnd.choice(greens)), lean=rnd.uniform(-.18, .18))
    for i in range(6):
        x = N / 2 + (i - 2.5) * 46 * S / 1.6 + rnd.uniform(-12, 12) * S
        top = base - rnd.uniform(330, 460) * S
        lean = rnd.uniform(-.06, .06)
        pts = [(x + lean * (base - y), y) for y in [base - k * (base - top) / 12 for k in range(13)]]
        d.line(pts, fill=jitter((104, 126, 54), 8), width=int(6 * S))
        hx, hy = pts[-1]
        hh = rnd.uniform(70, 96) * S
        d.ellipse([hx - 13 * S, hy - hh, hx + 13 * S, hy + 8 * S], fill=jitter((98, 58, 34), 10))
        d.ellipse([hx - 9 * S, hy - hh + 6 * S, hx - 2 * S, hy - hh * .4], fill=jitter((138, 88, 52), 10))
        d.line([(hx, hy - hh - 22 * S), (hx, hy - hh + 4 * S)], fill=jitter((140, 150, 70), 6), width=int(4 * S))
    return finish(img)


def tussock():
    img = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    base = N - 20 * S
    cols = [(86, 112, 50), (118, 136, 58), (160, 150, 66), (190, 168, 84), (70, 96, 48)]
    d.ellipse([N / 2 - 150 * S, base - 60 * S, N / 2 + 150 * S, base + 12 * S], fill=jitter((72, 78, 44), 6))
    for i in range(70):
        a = rnd.uniform(-1.25, 1.25)
        x = N / 2 + math.sin(a) * rnd.uniform(0, 130) * S
        blade(d, x, base - rnd.uniform(0, 28) * S, rnd.uniform(130, 300) * S * (1 - abs(a) * .25),
              rnd.uniform(-.35, .35) + a * .5, rnd.uniform(4, 8) * S, jitter(rnd.choice(cols)), lean=a * .35)
    return finish(img)


def pads():
    img = Image.new("RGBA", (N, N), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)
    spots = [(.28, .30, .2), (.70, .26, .17), (.50, .62, .24), (.18, .72, .15), (.84, .72, .16)]
    for cx, cy, r in spots:
        cx, cy, r = cx * N, cy * N, r * N
        notch = rnd.uniform(0, math.tau)
        col = jitter((84, 122, 62), 10)
        pts = [(cx, cy)]
        steps = 56
        for i in range(steps + 1):
            a = notch + .22 + (math.tau - .44) * i / steps
            wob = 1 + .03 * math.sin(a * 5)
            pts.append((cx + math.cos(a) * r * wob, cy + math.sin(a) * r * .86 * wob))
        d.polygon(pts, fill=col)
        d.polygon([(cx + (x - cx) * .86, cy + (y - cy) * .86) for x, y in pts], fill=jitter((104, 142, 70), 8))
        for k in range(7):
            a = notch + .5 + k * .8
            d.line([(cx, cy), (cx + math.cos(a) * r * .8, cy + math.sin(a) * r * .7)], fill=(70, 104, 52, 255), width=3 * S)
    for fx, fy, big in [(.52, .60, 1), (.30, .28, .7), (.84, .70, .6)]:
        cx, cy = fx * N, fy * N
        for ring, (c, rr) in enumerate([((246, 232, 232), 46), ((255, 247, 238), 32)]):
            for k in range(8 if ring == 0 else 7):
                a = k * math.tau / (8 if ring == 0 else 7) + ring * .3
                px, py = cx + math.cos(a) * rr * big * S * .8, cy + math.sin(a) * rr * big * S * .8
                d.ellipse([px - 20 * big * S, py - 11 * big * S, px + 20 * big * S, py + 11 * big * S], fill=jitter(c, 4))
        d.ellipse([cx - 11 * big * S, cy - 11 * big * S, cx + 11 * big * S, cy + 11 * big * S], fill=(236, 182, 60, 255))
    return finish(img)


if __name__ == "__main__":
    os.makedirs(OUT, exist_ok=True)
    for name, fn in [("reeds", reeds), ("tussock", tussock), ("pads", pads)]:
        fn().save(os.path.join(OUT, name + ".webp"), quality=92)
        print("saved", name)
