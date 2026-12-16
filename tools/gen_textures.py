#!/usr/bin/env python3
"""Generates tileable ground textures, UI icons and app icons (all procedural)."""
import math, os

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SHARED = os.path.join(ROOT, "assets_shared")
TEX = os.path.join(SHARED, "textures")
ICONS = os.path.join(SHARED, "icons")
FONT_BOLD = os.path.join(SHARED, "fonts", "Almarai-ExtraBold.ttf")
FONT_AR = os.path.join(SHARED, "fonts", "Amiri-Bold.ttf")


def periodic_noise(size, beta=2.0, seed=0):
    rng = np.random.default_rng(seed)
    white = rng.normal(0, 1, (size, size))
    f = np.fft.fft2(white)
    fy = np.fft.fftfreq(size)[:, None]
    fx = np.fft.fftfreq(size)[None, :]
    radius = np.sqrt(fx ** 2 + fy ** 2)
    radius[0, 0] = 1e-6
    f *= 1.0 / (radius ** beta)
    out = np.real(np.fft.ifft2(f))
    out -= out.min()
    out /= max(out.max(), 1e-6)
    return out


def colorize(h, dark, light):
    dark = np.array(dark, dtype=float)
    light = np.array(light, dtype=float)
    h = h[..., None]
    return (dark * (1 - h) + light * h).astype(np.uint8)


def save(img, name):
    path = os.path.join(TEX, name)
    img.save(path)
    print("texture:", name, img.size)


def make_road_texture():
    """One tile == 9 m of road width x 12 m of length, dashes included."""
    W = H = 1024
    base = colorize(0.55 * periodic_noise(W, 1.5, 21) + 0.45 * periodic_noise(W, 0.35, 22),
                    (38, 39, 43), (78, 80, 86))
    img = Image.fromarray(base).resize((W, H))
    d = ImageDraw.Draw(img, "RGBA")
    # darker tyre wear inside each of the three lanes
    for lane in (-1, 0, 1):
        cx = (lane + 1.5) / 3.0 * W
        for off in (-0.30, 0.30):
            x = cx + off * (W / 3.0)
            d.rectangle([x - 26, 0, x + 26, H], fill=(0, 0, 0, 26))
    # dashed separators at 1/3 and 2/3 (dash 4 m, gap 2 m -> 2 cycles per tile)
    for frac in (1 / 3, 2 / 3):
        x = frac * W
        for i in range(2):
            y0 = i * H / 2 + H / 12
            d.rectangle([x - 7, y0, x + 7, y0 + H / 3], fill=(248, 246, 236, 235))
    # solid edge lines
    for frac in (0.035, 0.965):
        x = frac * W
        d.rectangle([x - 8, 0, x + 8, H], fill=(250, 248, 240, 225))
    # scuffs
    rng = np.random.default_rng(23)
    for _ in range(240):
        x, y = rng.integers(0, W), rng.integers(0, H)
        r = rng.integers(1, 3)
        d.ellipse([x, y, x + r, y + r], fill=(150, 150, 155, 40))
    save(img, "road.png")


def make_textures():
    os.makedirs(TEX, exist_ok=True)
    size = 512

    n1 = periodic_noise(size, 1.6, 1)
    n2 = periodic_noise(size, 0.4, 2)
    asphalt = colorize(0.55 * n1 + 0.45 * n2, (34, 35, 38), (74, 76, 82))
    img = Image.fromarray(asphalt)
    d = ImageDraw.Draw(img)
    rng = np.random.default_rng(5)
    for _ in range(1400):
        x, y = rng.integers(0, size, 2)
        r = rng.integers(0, 2)
        c = int(rng.integers(60, 110))
        d.ellipse([x, y, x + r, y + r], fill=(c, c, c + 4))
    save(img, "asphalt.png")

    sand = colorize(0.7 * n1 + 0.3 * periodic_noise(size, 0.2, 3), (176, 140, 92), (226, 198, 148))
    save(Image.fromarray(sand), "sand.png")

    grass = colorize(0.6 * periodic_noise(size, 1.2, 4) + 0.4 * periodic_noise(size, 0.3, 5),
                     (30, 74, 38), (74, 132, 58))
    save(Image.fromarray(grass), "grass.png")

    # concrete / kerb
    concrete = colorize(0.8 * periodic_noise(size, 1.0, 6), (86, 88, 94), (134, 136, 142))
    save(Image.fromarray(concrete), "concrete.png")

    # packed snow with faint blue shadows
    snow = colorize(0.5 * periodic_noise(size, 1.1, 11) + 0.5 * periodic_noise(size, 0.25, 12),
                    (206, 218, 232), (250, 252, 255))
    save(Image.fromarray(snow), "snow.png")

    # dry desert rock
    rock = colorize(0.7 * periodic_noise(size, 1.3, 13), (96, 78, 62), (168, 140, 108))
    save(Image.fromarray(rock), "rock.png")

    # building facade with lit windows
    fw, fh = 256, 256
    facade = Image.new("RGB", (fw, fh), (44, 50, 62))
    d = ImageDraw.Draw(facade)
    rng = np.random.default_rng(11)
    for gy in range(0, fh, 32):
        for gx in range(0, fw, 32):
            lit = rng.random() > 0.45
            col = (250, 226, 160) if lit else (28, 34, 44)
            d.rectangle([gx + 6, gy + 8, gx + 26, gy + 26], fill=col)
    save(facade, "facade.png")

    emit = Image.new("RGB", (fw, fh), (0, 0, 0))
    d = ImageDraw.Draw(emit)
    rng = np.random.default_rng(11)
    for gy in range(0, fh, 32):
        for gx in range(0, fw, 32):
            lit = rng.random() > 0.45
            if lit:
                d.rectangle([gx + 6, gy + 8, gx + 26, gy + 26], fill=(255, 220, 140))
    save(emit, "facade_emit.png")

    # daylight facade: pale stone wall with cool glass windows
    day = Image.new("RGB", (fw, fh), (214, 216, 220))
    d = ImageDraw.Draw(day)
    rng = np.random.default_rng(23)
    for gy in range(0, fh, 32):
        for gx in range(0, fw, 32):
            tint = rng.integers(-14, 15)
            glass = (104 + tint, 138 + tint, 172 + tint) if rng.random() > 0.35 else (150, 162, 176)
            d.rectangle([gx + 6, gy + 8, gx + 26, gy + 26], fill=glass)
    save(day, "facade_day.png")


# --------------------------------------------------------------------------- icons
def star_points(cx, cy, r_out, r_in, n=5, rot=-math.pi / 2):
    pts = []
    for i in range(n * 2):
        r = r_out if i % 2 == 0 else r_in
        a = rot + i * math.pi / n
        pts.append((cx + r * math.cos(a), cy + r * math.sin(a)))
    return pts


def make_icons():
    os.makedirs(ICONS, exist_ok=True)
    S = 256

    def blank():
        return Image.new("RGBA", (S, S), (0, 0, 0, 0))

    img = blank()
    d = ImageDraw.Draw(img)
    d.polygon(star_points(128, 128, 120, 50), fill=(255, 255, 255, 255))
    img.save(os.path.join(ICONS, "star.png"))

    img = blank()
    d = ImageDraw.Draw(img)
    d.polygon([(88, 88), (88, 168), (132, 128)], fill=(255, 255, 255, 255))
    for r in (34, 58, 82):
        d.arc([128 - r, 128 - r, 128 + r, 128 + r], start=-55, end=55, fill=(255, 255, 255, 255), width=14)
    img.save(os.path.join(ICONS, "speaker.png"))

    img = blank()
    d = ImageDraw.Draw(img)
    d.polygon([(96, 64), (176, 64), (176, 192), (96, 192)], outline=(255, 255, 255, 255), width=12)
    d.rectangle([88, 56, 184, 80], fill=(255, 255, 255, 255))
    img.save(os.path.join(ICONS, "lock.png"))

    img = blank()
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([72, 56, 112, 200], 12, fill=(255, 255, 255, 255))
    d.rounded_rectangle([144, 56, 184, 200], 12, fill=(255, 255, 255, 255))
    img.save(os.path.join(ICONS, "pause.png"))

    img = blank()
    d = ImageDraw.Draw(img)
    d.polygon([(84, 56), (200, 128), (84, 200)], fill=(255, 255, 255, 255))
    img.save(os.path.join(ICONS, "play.png"))

    img = blank()
    d = ImageDraw.Draw(img)
    d.line([(160, 60), (96, 128), (160, 196)], fill=(255, 255, 255, 255), width=20, joint="curve")
    img.save(os.path.join(ICONS, "back.png"))

    img = blank()
    d = ImageDraw.Draw(img)
    d.polygon([(64, 112), (128, 48), (192, 112)], fill=(255, 255, 255, 255))
    d.rounded_rectangle([88, 112, 168, 200], 10, fill=(255, 255, 255, 255))
    img.save(os.path.join(ICONS, "home.png"))

    img = blank()
    d = ImageDraw.Draw(img)
    d.ellipse([48, 48, 208, 208], outline=(255, 255, 255, 255), width=14)
    d.ellipse([88, 88, 168, 168], fill=(255, 255, 255, 255))
    img.save(os.path.join(ICONS, "target.png"))

    img = blank()
    d = ImageDraw.Draw(img)
    d.line([(56, 132), (108, 184), (200, 76)], fill=(255, 255, 255, 255), width=26, joint="curve")
    img.save(os.path.join(ICONS, "check.png"))

    img = blank()
    d = ImageDraw.Draw(img)
    d.line([(72, 72), (184, 184)], fill=(255, 255, 255, 255), width=24)
    d.line([(184, 72), (72, 184)], fill=(255, 255, 255, 255), width=24)
    img.save(os.path.join(ICONS, "close.png"))

    img = blank()
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([104, 152, 152, 208], 8, fill=(255, 255, 255, 255))
    d.polygon([(128, 44), (196, 108), (168, 108), (168, 148), (88, 148), (88, 108), (60, 108)],
              fill=(255, 255, 255, 255))
    img.save(os.path.join(ICONS, "trophy.png"))

    img = blank()
    d = ImageDraw.Draw(img)
    for i, y in enumerate((64, 128, 192)):
        w = (120, 176, 148)[i]
        d.rounded_rectangle([64, y - 12, 64 + w, y + 12], 12, fill=(255, 255, 255, 255))
    img.save(os.path.join(ICONS, "menu.png"))

    img = blank()
    d = ImageDraw.Draw(img)
    d.ellipse([40, 56, 128, 144], fill=(255, 255, 255, 255))
    d.ellipse([128, 56, 216, 144], fill=(255, 255, 255, 255))
    d.polygon([(44, 118), (212, 118), (128, 216)], fill=(255, 255, 255, 255))
    img.save(os.path.join(ICONS, "heart.png"))

    img = blank()
    d = ImageDraw.Draw(img)
    d.polygon([(128, 40), (238, 104), (238, 168), (128, 216), (18, 168), (18, 104)],
              outline=(255, 255, 255, 255), width=12)
    img.save(os.path.join(ICONS, "badge.png"))

    # ---- avatar placeholder + photo camera
    img = blank()
    d = ImageDraw.Draw(img)
    d.ellipse([88, 30, 168, 110], fill=(255, 255, 255, 255))
    d.pieslice([40, 118, 216, 262], start=180, end=360, fill=(255, 255, 255, 255))
    img.save(os.path.join(ICONS, "user.png"))

    img = blank()
    d = ImageDraw.Draw(img)
    d.rounded_rectangle([26, 78, 230, 200], radius=26, outline=(255, 255, 255, 255), width=14)
    d.rounded_rectangle([92, 52, 164, 82], radius=12, outline=(255, 255, 255, 255), width=12)
    d.ellipse([96, 100, 160, 164], outline=(255, 255, 255, 255), width=14)
    img.save(os.path.join(ICONS, "camera.png"))

    # ---- app icon
    def icon_base(size=512, margin_road=True):
        im = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        dd = ImageDraw.Draw(im)
        for y in range(size):
            k = y / (size - 1)
            r = int(16 + 26 * k)
            g = int(38 + 74 * k)
            b = int(92 + 96 * k)
            dd.line([(0, y), (size, y)], fill=(r, g, b, 255))
        # soft glow behind the letter
        glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
        gd = ImageDraw.Draw(glow)
        gd.ellipse([size * 0.14, size * 0.06, size * 0.86, size * 0.62], fill=(120, 190, 255, 80))
        glow = glow.filter(ImageFilter.GaussianBlur(size * 0.06))
        im.alpha_composite(glow)
        dd = ImageDraw.Draw(im)
        if margin_road:
            horizon = size * 0.74
            dd.polygon([(size * 0.5 - size * 0.07, horizon), (size * 0.5 + size * 0.07, horizon),
                        (size * 0.98, size), (size * 0.02, size)], fill=(38, 40, 48, 255))
            for i in range(3):
                t0 = 0.12 + i * 0.28
                w0 = size * (0.006 + t0 * 0.03)
                y0 = horizon + (size - horizon) * t0
                h0 = (size - horizon) * 0.10 * (0.4 + t0)
                cx = size * 0.5
                dd.polygon([(cx - w0, y0), (cx + w0, y0), (cx + w0 * 1.6, y0 + h0), (cx - w0 * 1.6, y0 + h0)],
                           fill=(248, 246, 238, 235))
        return im, dd

    icon, d = icon_base()
    font = ImageFont.truetype(FONT_AR, 190)
    d.text((256, 236), "بَا", font=font, anchor="mm", fill=(255, 214, 102, 255),
           stroke_width=7, stroke_fill=(16, 26, 52, 255), direction="rtl", language="ar")
    icon.save(os.path.join(ICONS, "app_icon.png"))

    fg = Image.new("RGBA", (512, 512), (0, 0, 0, 0))
    d = ImageDraw.Draw(fg)
    d.text((256, 240), "بَا", font=font, anchor="mm", fill=(255, 214, 102, 255),
           stroke_width=7, stroke_fill=(16, 26, 52, 255), direction="rtl", language="ar")
    fg.save(os.path.join(ICONS, "app_icon_fg.png"))

    # splash
    splash, d = icon_base(1080, margin_road=False)
    splash = splash.resize((1080, 1080))
    canvas = Image.new("RGB", (1080, 1920), (10, 18, 40))
    canvas.paste(splash, (0, 420))
    d = ImageDraw.Draw(canvas)
    d.rectangle([0, 1400, 1080, 1920], fill=(10, 18, 40))
    font = ImageFont.truetype(FONT_AR, 150)
    d.text((540, 1180), "سباق الحروف العربية", font=font, anchor="mm", fill=(255, 214, 102),
           direction="rtl", language="ar")
    font2 = ImageFont.truetype(FONT_BOLD, 56)
    d.text((540, 1560), "Arabic Letters Racing", font=font2, anchor="mm", fill=(150, 200, 255))
    canvas.save(os.path.join(ICONS, "splash.png"))
    print("icons written")


if __name__ == "__main__":
    make_textures()
    make_road_texture()
    make_icons()
