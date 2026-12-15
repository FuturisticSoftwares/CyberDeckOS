#!/usr/bin/env python3
"""
CyberDeckOS PROFESSIONAL — Unique Custom X11/KDE Animated Cursor Theme Generator
Generates genuine Xcursor ('Xcur') binary cursor files in pure Python (zero deps!):
  • left_ptr (tactical Cryo-Cyan + Emerald stealth chevron)
  • hand2 / pointer (holographic hex target reticle)
  • xterm / text (precision laser I-beam)
  • watch / progress (8-frame ANIMATED rotating orbital HUD radar!)
  • crosshair, fleur (move), resize arrows, not-allowed
Output: CyberDeckOS/desktop/cursors/CyberDeck-Cursor/
"""

import math
import struct
from pathlib import Path

OUT = Path(__file__).resolve().parents[1] / "desktop" / "cursors" / "CyberDeck-Cursor"
CURSORS = OUT / "cursors"
SIZE = 32


def new_canvas():
    return [[(0, 0, 0, 0) for _ in range(SIZE)] for _ in range(SIZE)]


def put(img, x, y, r, g, b, a=255):
    xi, yi = int(round(x)), int(round(y))
    if 0 <= xi < SIZE and 0 <= yi < SIZE:
        # Alpha-blend over existing pixel
        er, eg, eb, ea = img[yi][xi]
        fa = a / 255.0
        oa = fa + (ea / 255.0) * (1.0 - fa)
        if oa > 0:
            nr = int((r * fa + er * (ea / 255.0) * (1.0 - fa)) / oa)
            ng = int((g * fa + eg * (ea / 255.0) * (1.0 - fa)) / oa)
            nb = int((b * fa + eb * (ea / 255.0) * (1.0 - fa)) / oa)
            img[yi][xi] = (nr, ng, nb, int(oa * 255))


def draw_line(img, x0, y0, x1, y1, color, thick=1.2):
    steps = max(int(math.hypot(x1 - x0, y1 - y0) * 3), 1)
    for i in range(steps + 1):
        t = i / steps
        x = x0 + (x1 - x0) * t
        y = y0 + (y1 - y0) * t
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                if math.hypot(dx, dy) <= thick:
                    put(img, x + dx, y + dy, *color)


def draw_ring(img, cx, cy, rad, color, start_deg=0, end_deg=360, thick=1.2):
    for deg in range(start_deg, end_deg, 2):
        rad_a = math.radians(deg)
        x = cx + math.cos(rad_a) * rad
        y = cy + math.sin(rad_a) * rad
        for dy in (-1, 0, 1):
            for dx in (-1, 0, 1):
                if math.hypot(dx, dy) <= thick:
                    put(img, x + dx, y + dy, *color)


def write_xcursor(path: Path, frames: list[tuple[list, int, int, int]]):
    """
    Encode genuine X11 Xcursor binary file.
    frames: list of (img_32x32, xhot, yhot, delay_ms)
    """
    XCURSOR_IMAGE_TYPE = 0xFFFD0002
    n = len(frames)
    header_size = 16
    toc_size = n * 12
    offset = header_size + toc_size

    toc = bytearray()
    chunks = bytearray()
    for img, xhot, yhot, delay in frames:
        # TOC entry: type, subtype (=nominal size), position
        toc += struct.pack("<III", XCURSOR_IMAGE_TYPE, SIZE, offset)
        # Image chunk header (36 bytes): header_len, type, subtype, version, w, h, xhot, yhot, delay
        chunk = bytearray(struct.pack("<IIIIIIIII", 36, XCURSOR_IMAGE_TYPE, SIZE, 1, SIZE, SIZE, xhot, yhot, delay))
        for y in range(SIZE):
            for x in range(SIZE):
                r, g, b, a = img[y][x]
                # Premultiplied ARGB little-endian
                pr = (r * a) // 255
                pg = (g * a) // 255
                pb = (b * a) // 255
                chunk += struct.pack("<BBBB", pb, pg, pr, a)
        chunks += chunk
        offset += len(chunk)

    hdr = struct.pack("<4sIII", b"Xcur", header_size, 0x00010000, n)
    path.write_bytes(hdr + toc + chunks)


def make_pointer():
    img = new_canvas()
    # Sleek CyberDeckOS tactical stealth arrowhead (obsidian core + cryo-cyan neon border + emerald tip)
    for y in range(2, 27):
        for x in range(2, 22):
            # Inside polygon: (2,2) -> (2,25) -> (9,19) -> (15,28) -> (18,26) -> (13,18) -> (21,17)
            if x >= 2 and y >= 2 and (y - 2) >= (x - 2) * 0.72 and y <= 24:
                if (x <= 10) or (y <= 17 and (x - 2) <= (y - 2) * 1.15):
                    put(img, x, y, 5, 16, 30, 235)
    # Neon Cryo-Cyan tactical frame + Emerald tip accent
    draw_line(img, 2, 2, 2, 24, (56, 236, 255, 255), 1.1)
    draw_line(img, 2, 2, 20, 16, (56, 236, 255, 255), 1.1)
    draw_line(img, 2, 24, 9, 18, (46, 242, 164, 255), 1.1)
    draw_line(img, 9, 18, 20, 16, (46, 242, 164, 255), 1.1)
    # Tail stem
    draw_line(img, 9, 18, 15, 28, (56, 236, 255, 255), 1.3)
    draw_line(img, 12, 17, 18, 27, (46, 242, 164, 255), 1.1)
    # Glowing emerald precision nose pixel
    put(img, 2, 2, 106, 255, 156, 255)
    put(img, 3, 3, 106, 255, 156, 255)
    return img


def make_hand_reticle():
    img = new_canvas()
    cx, cy = 15, 15
    draw_ring(img, cx, cy, 10, (56, 236, 255, 255), 0, 360, 1.1)
    draw_ring(img, cx, cy, 5, (106, 255, 156, 245), 0, 360, 1.0)
    draw_line(img, cx, 1, cx, 8, (106, 255, 156, 255), 1.0)
    draw_line(img, cx, 22, cx, 29, (106, 255, 156, 255), 1.0)
    draw_line(img, 1, cy, 8, cy, (56, 236, 255, 255), 1.0)
    draw_line(img, 22, cy, 29, cy, (56, 236, 255, 255), 1.0)
    put(img, cx, cy, 255, 255, 255, 255)
    return img


def make_ibeam():
    img = new_canvas()
    draw_line(img, 15, 4, 15, 27, (56, 236, 255, 255), 1.1)
    draw_line(img, 10, 4, 20, 4, (106, 255, 156, 255), 1.1)
    draw_line(img, 10, 27, 20, 27, (106, 255, 156, 255), 1.1)
    draw_line(img, 12, 15, 18, 15, (56, 236, 255, 200), 0.9)
    return img


def make_animated_radar(with_ptr=False):
    frames = []
    for f in range(8):
        img = make_pointer() if with_ptr else new_canvas()
        cx, cy = (21, 21) if with_ptr else (16, 16)
        rad = 8 if with_ptr else 12
        ang = f * 45
        draw_ring(img, cx, cy, rad, (22, 80, 110, 210), 0, 360, 1.0)
        draw_ring(img, cx, cy, rad, (56, 236, 255, 255), ang, ang + 120, 1.2)
        draw_ring(img, cx, cy, max(rad - 4, 3), (106, 255, 156, 255), (360 - ang) % 360, ((360 - ang) % 360) + 110, 1.0)
        hx, hy = (2, 2) if with_ptr else (16, 16)
        frames.append((img, hx, hy, 80))
    return frames


def make_crosshair():
    img = new_canvas()
    draw_line(img, 16, 3, 16, 12, (56, 236, 255, 255), 1.0)
    draw_line(img, 16, 20, 16, 29, (56, 236, 255, 255), 1.0)
    draw_line(img, 3, 16, 12, 16, (56, 236, 255, 255), 1.0)
    draw_line(img, 20, 16, 29, 16, (56, 236, 255, 255), 1.0)
    draw_ring(img, 16, 16, 5, (106, 255, 156, 255), 0, 360, 0.9)
    return img


def make_not_allowed():
    img = new_canvas()
    draw_ring(img, 16, 16, 11, (255, 65, 108, 255), 0, 360, 1.3)
    draw_line(img, 8, 8, 24, 24, (255, 65, 108, 255), 1.4)
    return img


def main():
    CURSORS.mkdir(parents=True, exist_ok=True)
    ptr_frames = [(make_pointer(), 2, 2, 50)]
    hand_frames = [(make_hand_reticle(), 15, 15, 50)]
    ibeam_frames = [(make_ibeam(), 15, 15, 50)]
    cross_frames = [(make_crosshair(), 16, 16, 50)]
    wait_frames = make_animated_radar(with_ptr=False)
    prog_frames = make_animated_radar(with_ptr=True)
    deny_frames = [(make_not_allowed(), 16, 16, 50)]

    mapping = {
        "left_ptr": ptr_frames,
        "default": ptr_frames,
        "arrow": ptr_frames,
        "top_left_arrow": ptr_frames,
        "hand2": hand_frames,
        "hand1": hand_frames,
        "pointer": hand_frames,
        "pointing_hand": hand_frames,
        "xterm": ibeam_frames,
        "text": ibeam_frames,
        "ibeam": ibeam_frames,
        "crosshair": cross_frames,
        "cross": cross_frames,
        "fleur": cross_frames,
        "move": cross_frames,
        "all-scroll": cross_frames,
        "watch": wait_frames,
        "wait": wait_frames,
        "left_ptr_watch": prog_frames,
        "progress": prog_frames,
        "half-busy": prog_frames,
        "not-allowed": deny_frames,
        "crossed_circle": deny_frames,
        "no-drop": deny_frames,
    }
    for name, fr in mapping.items():
        write_xcursor(CURSORS / name, fr)

    index_theme = """[Icon Theme]
Name=CyberDeck-Cursor
Comment=CyberDeckOS Unique Cryo-Cyan & Emerald Animated Tactical HUD Cursor Theme
Inherits=breeze_cursors
"""
    (OUT / "index.theme").write_text(index_theme, encoding="utf-8", newline="\n")
    print(f"[OK] Generated CyberDeck-Cursor theme ({len(mapping)} cursors incl. 8-frame animated orbital radar) at {OUT}")


if __name__ == "__main__":
    main()
