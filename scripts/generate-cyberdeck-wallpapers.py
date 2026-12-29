#!/usr/bin/env python3
"""
CyberDeckOS PROFESSIONAL v2.2.0 — Procedural Holographic 1920x1080 Wallpaper Generator
Generates razor-sharp, multi-layered glowing holographic HUD wallpapers for themes
so ALL 16 themes have their own unique dedicated high-resolution artwork!
"""

import math
import random
from pathlib import Path
from PIL import Image, ImageDraw, ImageFilter, ImageFont

OUT_DIR = Path(__file__).resolve().parents[1] / "desktop" / "wallpapers"
W, H = 1920, 1080


def _load_watermark_font(size_px: int, bold: bool = True):
    candidates = (
        [
            r"C:\Windows\Fonts\consolab.ttf",
            r"C:\Windows\Fonts\segoeuib.ttf",
            "/usr/share/fonts/truetype/jetbrains-mono/JetBrainsMono-Bold.ttf",
            "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf",
            "/usr/share/fonts/truetype/liberation/LiberationMono-Bold.ttf",
        ]
        if bold
        else [
            r"C:\Windows\Fonts\consola.ttf",
            r"C:\Windows\Fonts\segoeui.ttf",
            "/usr/share/fonts/truetype/jetbrains-mono/JetBrainsMono-Regular.ttf",
            "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf",
            "/usr/share/fonts/truetype/liberation/LiberationMono-Regular.ttf",
        ]
    )
    for fp in candidates:
        if Path(fp).is_file():
            try:
                return ImageFont.truetype(fp, size_px)
            except Exception:
                pass
    return ImageFont.load_default()


def apply_cyberdeck_watermark(img: Image.Image, light_theme: bool | None = None) -> Image.Image:
    """Stamp a small, crisp, clearly readable FuturisticSoftwares.dev HUD watermark
    at bottom-center above the KDE taskbar (unobstructed by desktop icons & CyberConky)."""
    rgba = img.convert("RGBA")
    iw, ih = rgba.size
    scale = iw / 1920.0

    # Auto-detect background brightness under watermark safe zone if not specified
    if light_theme is None:
        crop_y1 = max(0, int(ih * 0.87))
        crop_y2 = min(ih, int(ih * 0.94))
        crop_x1 = max(0, int(iw * 0.36))
        crop_x2 = min(iw, int(iw * 0.64))
        sample = rgba.crop((crop_x1, crop_y1, crop_x2, crop_y2)).convert("L").resize((24, 8))
        px = list(sample.getdata())
        avg_luma = sum(px) / max(1, len(px))
        light_theme = avg_luma > 152

    font_main = _load_watermark_font(max(13, int(round(17 * scale))), bold=True)
    font_sub = _load_watermark_font(max(11, int(round(13 * scale))), bold=False)

    line1 = "FUTURISTICSOFTWARES.DEV"
    line2 = "WHITE HAT DEVELOPERS  •  CABIN CASTLE"

    overlay = Image.new("RGBA", (iw, ih), (0, 0, 0, 0))
    d = ImageDraw.Draw(overlay)

    b1 = d.textbbox((0, 0), line1, font=font_main)
    b2 = d.textbbox((0, 0), line2, font=font_sub)
    w1, h1 = b1[2] - b1[0], b1[3] - b1[1]
    w2, h2 = b2[2] - b2[0], b2[3] - b2[1]

    pad_x = max(14, int(round(20 * scale)))
    pad_y = max(7, int(round(10 * scale)))
    gap_y = max(4, int(round(6 * scale)))
    dot_r = max(3, int(round(4 * scale)))

    box_w = max(w1 + dot_r * 4 + 8, w2) + pad_x * 2
    box_h = h1 + gap_y + h2 + pad_y * 2

    # Position bottom-center safely above the 48px KDE taskbar (clear of left icons & right CyberConky)
    bx1 = int((iw - box_w) / 2)
    by2 = int(ih - max(46, int(round(66 * scale))))
    by1 = by2 - box_h
    bx2 = bx1 + box_w
    rad = max(6, int(round(9 * scale)))

    if light_theme:
        bg_fill = (242, 248, 255, 198)
        border_col = (2, 112, 168, 195)
        dot_col = (5, 150, 105, 240)
        c_main = (10, 34, 62, 245)
        c_sub = (26, 62, 96, 234)
    else:
        bg_fill = (3, 10, 20, 180)
        border_col = (56, 236, 255, 155)
        dot_col = (46, 242, 164, 240)
        c_main = (130, 246, 255, 244)
        c_sub = (224, 244, 255, 226)

    d.rounded_rectangle((bx1, by1, bx2, by2), radius=rad, fill=bg_fill, outline=border_col, width=max(1, int(round(1.5 * scale))))

    # Subtle HUD corner accents
    acc = max(7, int(round(11 * scale)))
    d.line([(bx1 + 2, by1 + acc), (bx1 + 2, by1 + 2), (bx1 + acc, by1 + 2)], fill=dot_col, width=max(1, int(round(2 * scale))))
    d.line([(bx2 - acc, by2 - 2), (bx2 - 2, by2 - 2), (bx2 - 2, by2 - acc)], fill=dot_col, width=max(1, int(round(2 * scale))))

    # Line 1 centered with status diode
    total_l1_w = dot_r * 2 + max(6, int(round(8 * scale))) + w1
    l1_x = int(bx1 + (box_w - total_l1_w) / 2)
    l1_y = by1 + pad_y - b1[1]
    dot_cy = by1 + pad_y + h1 // 2
    d.ellipse((l1_x, dot_cy - dot_r, l1_x + dot_r * 2, dot_cy + dot_r), fill=dot_col)
    tx1 = l1_x + dot_r * 2 + max(6, int(round(8 * scale)))
    d.text((tx1, l1_y), line1, font=font_main, fill=c_main)

    # Line 2 centered
    l2_x = int(bx1 + (box_w - w2) / 2)
    l2_y = by1 + pad_y + h1 + gap_y - b2[1]
    d.text((l2_x, l2_y), line2, font=font_sub, fill=c_sub)

    return Image.alpha_composite(rgba, overlay)


def draw_glow_layer(base: Image.Image, draw_fn, blur: float = 8.0):
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(layer)
    draw_fn(d)
    blurred = layer.filter(ImageFilter.GaussianBlur(blur))
    base.alpha_composite(blurred)
    base.alpha_composite(layer)


def make_gradient_bg(top_rgb, bot_rgb, rad_rgb=None, rad_center=(0.64, 0.48), rad_radius=680):
    img = Image.new("RGBA", (W, H))
    px = img.load()
    cx, cy = int(W * rad_center[0]), int(H * rad_center[1])
    for y in range(H):
        t = y / max(1, H - 1)
        r0 = top_rgb[0] + (bot_rgb[0] - top_rgb[0]) * t
        g0 = top_rgb[1] + (bot_rgb[1] - top_rgb[1]) * t
        b0 = top_rgb[2] + (bot_rgb[2] - top_rgb[2]) * t
        for x in range(W):
            r, g, b = r0, g0, b0
            if rad_rgb is not None:
                dist = math.hypot(x - cx, y - cy)
                if dist < rad_radius:
                    k = (1.0 - dist / rad_radius) ** 2.1
                    r = min(255, r + rad_rgb[0] * k)
                    g = min(255, g + rad_rgb[1] * k)
                    b = min(255, b + rad_rgb[2] * k)
            px[x, y] = (int(r), int(g), int(b), 255)
    return img


def render_holo_wallpaper(filename: str, spec: dict):
    random.seed(spec["seed"])
    img = make_gradient_bg(spec["top"], spec["bot"], spec["halo"], spec["center"], spec["halo_r"])
    cx, cy = int(W * spec["center"][0]), int(H * spec["center"][1])
    c1 = spec["c1"]
    c2 = spec["c2"]
    is_light = spec.get("light", False)

    # 1. Perspective tactical hex / grid matrix
    grid_layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    gd = ImageDraw.Draw(grid_layer)
    grid_alpha = 26 if not is_light else 36
    step = 64
    for x in range(0, W, step):
        gd.line([(x, 0), (x, H)], fill=(*c1, grid_alpha), width=1)
    for y in range(0, H, step):
        gd.line([(0, y), (W, y)], fill=(*c1, grid_alpha), width=1)

    # Hexagonal lattice nodes
    hr = 42
    dx = int(hr * 1.5)
    dy = int(hr * math.sqrt(3))
    for row in range(-1, H // dy + 2):
        for col in range(-1, W // dx + 2):
            hx = col * dx
            hy = row * dy + (dy // 2 if col % 2 else 0)
            dist = math.hypot(hx - cx, hy - cy)
            if 180 < dist < 820 and (row + col) % 2 == 0:
                pts = [(hx + hr * math.cos(math.radians(60 * i)), hy + hr * math.sin(math.radians(60 * i))) for i in range(6)]
                a = int(max(12, 65 * (1.0 - dist / 840)))
                gd.polygon(pts, outline=(*c1, a))
    img.alpha_composite(grid_layer)

    # 2. Starfield / ambient holographic particles
    stars = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    sd = ImageDraw.Draw(stars)
    for _ in range(180):
        sx = random.randint(20, W - 20)
        sy = random.randint(20, H - 20)
        sr = random.choice([1, 1, 2, 2, 3])
        col = c1 if random.random() < 0.65 else c2
        sd.ellipse((sx - sr, sy - sr, sx + sr, sy + sr), fill=(*col, random.randint(55, 165)))
    img.alpha_composite(stars)

    # 3. Concentric holographic orbital HUD rings & telemetry arcs (glowing!)
    def draw_rings(d: ImageDraw.ImageDraw):
        for r, w, col, dash in (
            (380, 2, c1, True),
            (320, 3, c2, False),
            (255, 2, c1, True),
            (188, 4, c1, False),
            (126, 2, c2, True),
        ):
            if dash:
                for deg in range(0, 360, 18):
                    d.arc((cx - r, cy - r, cx + r, cy + r), deg, deg + 10, fill=(*col, 175), width=w)
            else:
                d.arc((cx - r, cy - r, cx + r, cy + r), 15, 155, fill=(*col, 220), width=w)
                d.arc((cx - r, cy - r, cx + r, cy + r), 195, 335, fill=(*col, 220), width=w)

        # Crosshair telemetry ticks & sweeping horizon line
        d.line([(cx - 460, cy), (cx - 400, cy)], fill=(*c2, 210), width=2)
        d.line([(cx + 400, cy), (cx + 460, cy)], fill=(*c2, 210), width=2)
        d.line([(cx, cy - 440), (cx, cy - 395)], fill=(*c1, 210), width=2)
        d.line([(cx, cy + 395), (cx, cy + 440)], fill=(*c1, 210), width=2)

        # Sine-wave data horizon ribbons across bottom third
        for k, col in ((0, c1), (1, c2)):
            pts = []
            for x in range(0, W + 20, 16):
                y = int(H * 0.78 + math.sin(x * 0.0055 + k * 1.4) * 34 + math.cos(x * 0.013 - k) * 14)
                pts.append((x, y))
            d.line(pts, fill=(*col, 150), width=3)

        # Center tactical emblem core
        if spec.get("eclipse"):
            d.ellipse((cx - 110, cy - 110, cx + 110, cy + 110), fill=(10, 4, 8, 245), outline=(*c1, 240), width=5)
        else:
            poly = [(cx + 88 * math.cos(math.radians(60 * i - 30)), cy + 88 * math.sin(math.radians(60 * i - 30))) for i in range(6)]
            d.polygon(poly, outline=(*c2, 235), width=3)
            d.ellipse((cx - 26, cy - 26, cx + 26, cy + 26), outline=(*c1, 235), width=3)

    draw_glow_layer(img, draw_rings, blur=9.0)
    img = apply_cyberdeck_watermark(img, light_theme=bool(spec.get("light", False)))

    out_path = OUT_DIR / filename
    img.convert("RGB").save(out_path, "JPEG", quality=93, optimize=True)
    print(f"[OK] Generated 1920x1080 watermarked holographic wallpaper -> {out_path.name} ({out_path.stat().st_size // 1024} KB)")


SPECS = {
    "cyberdeck-stealth-carbon.jpg": {
        "seed": 101, "top": (8, 12, 18), "bot": (4, 6, 10), "halo": (28, 92, 128),
        "center": (0.64, 0.48), "halo_r": 620, "c1": (120, 220, 255), "c2": (200, 224, 242),
    },
    "cyberdeck-phantom-violet.jpg": {
        "seed": 202, "top": (18, 8, 36), "bot": (6, 3, 14), "halo": (120, 42, 185),
        "center": (0.62, 0.47), "halo_r": 690, "c1": (197, 138, 255), "c2": (255, 77, 166),
    },
    "cyberdeck-blood-moon.jpg": {
        "seed": 303, "top": (26, 5, 10), "bot": (7, 2, 5), "halo": (185, 22, 48),
        "center": (0.63, 0.46), "halo_r": 680, "c1": (255, 42, 85), "c2": (255, 140, 82), "eclipse": True,
    },
    "cyberdeck-midnight-jade.jpg": {
        "seed": 404, "top": (4, 24, 20), "bot": (2, 8, 8), "halo": (20, 155, 108),
        "center": (0.62, 0.48), "halo_r": 680, "c1": (46, 242, 164), "c2": (56, 236, 255),
    },
    "cyberdeck-arctic-frost.jpg": {
        "seed": 505, "top": (224, 238, 248), "bot": (192, 214, 234), "halo": (60, 165, 230),
        "center": (0.63, 0.48), "halo_r": 640, "c1": (2, 132, 199), "c2": (13, 148, 136), "light": True,
    },
    "cyberdeck-neon-pulse.jpg": {
        "seed": 606, "top": (10, 4, 28), "bot": (3, 10, 26), "halo": (0, 235, 255),
        "center": (0.60, 0.46), "halo_r": 720, "c1": (0, 245, 255), "c2": (255, 44, 245),
    },
    "cyberdeck-cyber-neon.jpg": {
        "seed": 707, "top": (22, 4, 34), "bot": (4, 8, 28), "halo": (255, 36, 210),
        "center": (0.62, 0.47), "halo_r": 740, "c1": (255, 44, 245), "c2": (56, 236, 255),
    },
    "cyberdeck-hacker-terminal.jpg": {
        "seed": 808, "top": (2, 14, 6), "bot": (1, 6, 3), "halo": (0, 255, 95),
        "center": (0.61, 0.48), "halo_r": 700, "c1": (0, 255, 102), "c2": (56, 255, 180),
    },
    "cyberdeck-synthwave-plasma.jpg": {
        "seed": 909, "top": (28, 6, 44), "bot": (8, 4, 22), "halo": (255, 90, 160),
        "center": (0.58, 0.45), "halo_r": 720, "c1": (255, 102, 196), "c2": (255, 206, 70),
    },
    "cyberdeck-zeroday-ghost.jpg": {
        "seed": 1010, "top": (4, 8, 14), "bot": (2, 4, 8), "halo": (90, 245, 255),
        "center": (0.63, 0.48), "halo_r": 640, "c1": (160, 248, 255), "c2": (106, 255, 156),
    },
}


def stamp_all_wallpapers():
    """Stamp the FuturisticSoftwares.dev / White Hat Developers / Cabin Castle watermark
    cleanly onto ALL wallpapers inside CyberDeckOS/desktop/wallpapers/ (regenerating procedural
    ones fresh first so they are never double-stamped)."""
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    for fname, spec in SPECS.items():
        render_holo_wallpaper(fname, spec)
    for wp in sorted(OUT_DIR.glob("*.jpg")):
        if wp.name in SPECS:
            continue
        im = Image.open(wp)
        is_light = "light" in wp.name.lower() or "frost" in wp.name.lower()
        stamped = apply_cyberdeck_watermark(im, light_theme=is_light)
        stamped.convert("RGB").save(wp, "JPEG", quality=93, optimize=True)
        print(f"[OK] Watermarked wallpaper -> {wp.name} ({im.size[0]}x{im.size[1]}, {wp.stat().st_size // 1024} KB)")


def main():
    import sys
    if "--watermark-all" in sys.argv:
        stamp_all_wallpapers()
        return
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    for fname, spec in SPECS.items():
        render_holo_wallpaper(fname, spec)


if __name__ == "__main__":
    main()
