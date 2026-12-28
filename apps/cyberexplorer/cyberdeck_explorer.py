#!/usr/bin/env python3
"""
=============================================================================
CyberExplorer v1.2.0 — Futuristic Sci-Fi HUD File & Media Explorer
Platform   : CyberDeckOS PROFESSIONAL (KDE Plasma 6 / Native PyQt6)
Repository : https://github.com/FuturisticSoftwares/CyberDeckOS
Features   :
  • Automatic Live Thumbnails for ALL Images (PNG, JPG, WebP, GIF, SVG, BMP,
    ICO, TIFF, AVIF), Videos (MP4, WebM, MKV, AVI, MOV via ffmpeg frame
    extraction + duration pill), and Audio (embedded cover art / HUD wave)
    rendered directly on EVERY Grid Card AND List Row without clicking!
  • Non-Blocking Background Thumbnail Thread + Persistent Disk Cache
    (~/.cache/cyberdeck-explorer/thumbs) for 60 FPS scrolling & instant loads
  • Instant Hover Live-Preview: Moving the cursor over any image, animated
    GIF, video (multi-frame preview scrubber), or code file updates the
    Right-Side Holographic Inspector live without even clicking
  • Adjustable HUD Thumbnail Zoom (S / M / L) + Grid / Detailed List Views
  • Animated Holographic Radar Header & Live Sync across ALL 16 Themes
  • Split-Pane Dual Folder Explorer, Live Search Filter, Hidden Dotfiles,
    SHA-256 Verifier, 1-Click Wallpaper Apply, Native File Ops & Quick Access
=============================================================================
"""

import hashlib
import os
import queue
import shutil
import stat
import subprocess
import sys
import tempfile
import threading
from datetime import datetime
from pathlib import Path

try:
    import pwd
except ImportError:
    pwd = None  # type: ignore

if sys.platform.startswith("linux") and not os.environ.get("QT_QPA_PLATFORM"):
    disp = os.environ.get("DISPLAY", "")
    if disp and disp.startswith(":"):
        snum = disp[1:].split(".")[0]
        if Path(f"/tmp/.X11-unix/X{snum}").exists():
            os.environ["QT_QPA_PLATFORM"] = "xcb"
    elif os.environ.get("WAYLAND_DISPLAY"):
        os.environ["QT_QPA_PLATFORM"] = "wayland"

APP_VERSION = "1.2.0"
THEME_STATE_PATH = Path.home() / ".config" / "cyberdeck-theme.conf"
THUMB_CACHE_DIR = Path.home() / ".cache" / "cyberdeck-explorer" / "thumbs"

IMAGE_EXTS = {
    ".png", ".jpg", ".jpeg", ".webp", ".gif", ".bmp", ".svg", ".svgz",
    ".ico", ".tif", ".tiff", ".avif", ".ppm", ".pgm", ".pbm", ".xpm",
}
VIDEO_EXTS = {
    ".mp4", ".webm", ".mkv", ".avi", ".mov", ".m4v", ".flv", ".wmv",
    ".ts", ".ogv", ".mpg", ".mpeg", ".3gp",
}
AUDIO_EXTS = {
    ".mp3", ".ogg", ".wav", ".flac", ".m4a", ".aac", ".opus", ".wma",
}
MEDIA_EXTS = VIDEO_EXTS | AUDIO_EXTS
TEXT_EXTS = {
    ".py", ".sh", ".bash", ".zsh", ".js", ".mjs", ".ts", ".json", ".html",
    ".css", ".md", ".txt", ".conf", ".cfg", ".ini", ".yml", ".yaml", ".toml",
    ".xml", ".qml", ".desktop", ".list", ".colors", ".conkyrc", ".service",
    ".c", ".h", ".cpp", ".rs", ".go", ".java", ".sql", ".csv", ".log",
}
ARCHIVE_EXTS = {".zip", ".tar", ".gz", ".bz2", ".xz", ".7z", ".rar", ".zst", ".deb", ".iso"}

ZOOM_PRESETS = {
    "S": (118, 74, 134, 114),   # icon_w, icon_h, grid_w, grid_h
    "M": (164, 102, 182, 144),
    "L": (224, 136, 244, 180),
}


def read_theme_full() -> dict:
    pal = {
        "primary": "#38ecff", "secondary": "#6aff9c", "theme": "cryo-cyan",
        "bg": "#030914", "bg2": "#051122", "font": "#dff6ff", "muted": "#7eb6d4",
        "title_bg": "#051224",
    }
    try:
        if THEME_STATE_PATH.exists():
            for ln in THEME_STATE_PATH.read_text(encoding="utf-8", errors="ignore").splitlines():
                if "=" in ln:
                    k, v = ln.split("=", 1)
                    k, v = k.strip(), v.strip()
                    if not v:
                        continue
                    if k == "PRIMARY_HEX": pal["primary"] = v
                    elif k == "SECONDARY_HEX": pal["secondary"] = v
                    elif k == "CYBERDECK_THEME": pal["theme"] = v
                    elif k == "BG_HEX": pal["bg"] = v
                    elif k == "BG2_HEX": pal["bg2"] = v
                    elif k == "FONT_HEX": pal["font"] = v
                    elif k == "MUTED_HEX": pal["muted"] = v
                    elif k == "TITLE_BG_HEX": pal["title_bg"] = v
    except Exception:
        pass
    return pal


def read_theme_palette() -> tuple[str, str, str]:
    p = read_theme_full()
    return p["primary"], p["secondary"], p["theme"]


def human_size(num_bytes: int) -> str:
    val = float(max(0, num_bytes))
    for unit in ("B", "KB", "MB", "GB", "TB"):
        if val < 1024.0 or unit == "TB":
            return f"{val:.0f} {unit}" if unit == "B" else f"{val:.1f} {unit}"
        val /= 1024.0
    return "0 B"


def format_duration(seconds: float) -> str:
    if seconds <= 0:
        return ""
    total = int(round(seconds))
    h, rem = divmod(total, 3600)
    m, s = divmod(rem, 60)
    if h > 0:
        return f"{h}:{m:02d}:{s:02d}"
    return f"{m:02d}:{s:02d}"


def entry_glyph(p: Path, is_dir: bool) -> str:
    if is_dir:
        return "📁"
    ext = p.suffix.lower()
    if ext in IMAGE_EXTS:
        return "🖼"
    if ext in VIDEO_EXTS:
        return "🎬"
    if ext in AUDIO_EXTS:
        return "🎵"
    if ext in ARCHIVE_EXTS:
        return "📦"
    if ext in (".py", ".sh", ".js", ".mjs", ".go", ".rs", ".c", ".cpp"):
        return "⚡"
    if ext in (".json", ".conf", ".cfg", ".yml", ".yaml", ".ini", ".toml"):
        return "⚙"
    if ext in (".desktop",):
        return "◈"
    if ext in (".pdf", ".doc", ".docx", ".odt"):
        return "📑"
    return "📄"


def file_mode_str(st) -> str:
    try:
        return stat.filemode(st.st_mode)
    except Exception:
        return "----------"


def detect_mounts() -> list[tuple[str, Path]]:
    mounts = []
    seen = set()
    for base in (Path("/media"), Path("/mnt"), Path(f"/run/media/{os.environ.get('USER', 'whitehat')}")):
        if not base.exists():
            continue
        try:
            for child in sorted(base.iterdir()):
                if child.is_dir() and str(child) not in seen:
                    seen.add(str(child))
                    mounts.append((f"💽 {child.name}", child))
        except Exception:
            pass
    return mounts


def probe_media_info(path: Path) -> tuple[float, str]:
    """Return (duration_seconds, 'WxH' or codec label) using ffprobe if available."""
    ffprobe = shutil.which("ffprobe")
    if not ffprobe:
        return 0.0, ""
    try:
        res = subprocess.run(
            [
                ffprobe, "-v", "error",
                "-show_entries", "format=duration:stream=width,height,codec_type",
                "-of", "default=noprint_wrappers=1",
                str(path),
            ],
            capture_output=True,
            text=True,
            timeout=3,
        )
        dur = 0.0
        w = h = ""
        for ln in res.stdout.splitlines():
            if ln.startswith("duration="):
                try:
                    dur = float(ln.split("=", 1)[1].strip())
                except ValueError:
                    pass
            elif ln.startswith("width=") and not w:
                val = ln.split("=", 1)[1].strip()
                if val.isdigit() and int(val) > 0:
                    w = val
            elif ln.startswith("height=") and not h:
                val = ln.split("=", 1)[1].strip()
                if val.isdigit() and int(val) > 0:
                    h = val
        dim = f"{w}x{h}" if (w and h) else ""
        return dur, dim
    except Exception:
        return 0.0, ""


def extract_video_frame(path: Path, out_file: Path, seek_sec: float = 1.0, max_w: int = 320) -> bool:
    """Extract a crisp video frame to out_file using ffmpegthumbnailer or ffmpeg."""
    thumb_bin = shutil.which("ffmpegthumbnailer")
    if thumb_bin and seek_sec <= 1.5:
        try:
            res = subprocess.run(
                [thumb_bin, "-i", str(path), "-o", str(out_file), "-s", str(max_w), "-q", "8"],
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
                timeout=4,
            )
            if res.returncode == 0 and out_file.exists() and out_file.stat().st_size > 256:
                return True
        except Exception:
            pass

    ffmpeg = shutil.which("ffmpeg")
    if not ffmpeg:
        return False

    for ss in (f"{seek_sec:.2f}", "0"):
        try:
            res = subprocess.run(
                [
                    ffmpeg, "-hide_banner", "-loglevel", "error",
                    "-ss", ss, "-i", str(path),
                    "-frames:v", "1",
                    "-vf", f"scale='min({max_w},iw)':-2",
                    "-q:v", "3", "-y", str(out_file),
                ],
                stdout=subprocess.DEVNULL,
                stderr=subprocess.DEVNULL,
                timeout=5,
            )
            if res.returncode == 0 and out_file.exists() and out_file.stat().st_size > 256:
                return True
        except Exception:
            continue
    return False


def extract_audio_cover(path: Path, out_file: Path) -> bool:
    """Extract embedded cover art from MP3/FLAC/M4A/OGG if present."""
    ffmpeg = shutil.which("ffmpeg")
    if not ffmpeg:
        return False
    try:
        res = subprocess.run(
            [
                ffmpeg, "-hide_banner", "-loglevel", "error",
                "-i", str(path), "-an", "-vcodec", "mjpeg",
                "-frames:v", "1", "-y", str(out_file),
            ],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL,
            timeout=3,
        )
        return res.returncode == 0 and out_file.exists() and out_file.stat().st_size > 256
    except Exception:
        return False


def run_gui(start_dir: str | None = None) -> int:
    from PyQt6.QtCore import QPointF, QRectF, QSize, Qt, QThread, QTimer, pyqtSignal
    from PyQt6.QtGui import (
        QAction,
        QBrush,
        QColor,
        QFont,
        QIcon,
        QImage,
        QImageReader,
        QKeySequence,
        QLinearGradient,
        QMovie,
        QPainter,
        QPainterPath,
        QPen,
        QPixmap,
        QPolygonF,
        QShortcut,
    )
    from PyQt6.QtWidgets import (
        QAbstractItemView,
        QApplication,
        QFrame,
        QHBoxLayout,
        QHeaderView,
        QInputDialog,
        QLabel,
        QLineEdit,
        QListWidget,
        QListWidgetItem,
        QMainWindow,
        QMenu,
        QMessageBox,
        QPlainTextEdit,
        QProgressBar,
        QPushButton,
        QSplitter,
        QTableWidget,
        QTableWidgetItem,
        QVBoxLayout,
        QWidget,
    )

    try:
        THUMB_CACHE_DIR.mkdir(parents=True, exist_ok=True)
    except Exception:
        pass

    # -------------------------------------------------------------------------
    # Thread-Safe HUD Thumbnail Card Renderer (QImage only — safe in QThread!)
    # -------------------------------------------------------------------------
    def render_hud_card(
        src_img: QImage | None,
        w: int,
        h: int,
        c1_hex: str,
        c2_hex: str,
        badge: str = "",
        bottom_tag: str = "",
        is_video: bool = False,
        is_dir: bool = False,
        is_audio: bool = False,
        fallback_tag: str = "FILE",
    ) -> QImage:
        img = QImage(w, h, QImage.Format.Format_ARGB32_Premultiplied)
        img.fill(Qt.GlobalColor.transparent)
        c1 = QColor(c1_hex)
        c2 = QColor(c2_hex)

        p = QPainter(img)
        p.setRenderHint(QPainter.RenderHint.Antialiasing, True)
        p.setRenderHint(QPainter.RenderHint.SmoothPixmapTransform, True)

        # Rounded dark obsidian HUD card backdrop
        card_rect = QRectF(1.5, 1.5, w - 3.0, h - 3.0)
        clip_path = QPainterPath()
        clip_path.addRoundedRect(card_rect, 7.0, 7.0)

        bg_grad = QLinearGradient(0, 0, w, h)
        bg_grad.setColorAt(0.0, QColor(4, 12, 24))
        bg_grad.setColorAt(1.0, QColor(2, 7, 15))
        p.fillPath(clip_path, bg_grad)

        p.save()
        p.setClipPath(clip_path)

        if src_img is not None and not src_img.isNull():
            # Subtle cyber grid behind transparent PNGs/SVGs
            p.setPen(QPen(QColor(c1.red(), c1.green(), c1.blue(), 18), 1))
            step = max(12, w // 12)
            for gx in range(0, w, step):
                p.drawLine(gx, 0, gx, h)
            for gy in range(0, h, step):
                p.drawLine(0, gy, w, gy)

            # Scale photo/video frame cleanly to fill card without distortion
            inner_w = max(8, w - 4)
            inner_h = max(8, h - 4)
            aspect_src = src_img.width() / max(1, src_img.height())
            aspect_box = inner_w / max(1, inner_h)
            # Fill nicely for landscape media, preserve full frame for icons/tall art
            if 0.65 <= (aspect_src / aspect_box) <= 1.65:
                scaled = src_img.scaled(
                    inner_w, inner_h,
                    Qt.AspectRatioMode.KeepAspectRatioByExpanding,
                    Qt.TransformationMode.SmoothTransformation,
                )
                sx = max(0, (scaled.width() - inner_w) // 2)
                sy = max(0, (scaled.height() - inner_h) // 2)
                p.drawImage(2, 2, scaled, sx, sy, inner_w, inner_h)
            else:
                scaled = src_img.scaled(
                    inner_w - 6, inner_h - 6,
                    Qt.AspectRatioMode.KeepAspectRatio,
                    Qt.TransformationMode.SmoothTransformation,
                )
                dx = (w - scaled.width()) // 2
                dy = (h - scaled.height()) // 2
                p.drawImage(dx, dy, scaled)

            # Soft bottom readability gradient when video/tag overlays exist
            if is_video or bottom_tag:
                btm = QLinearGradient(0, h * 0.58, 0, h)
                btm.setColorAt(0.0, QColor(0, 0, 0, 0))
                btm.setColorAt(1.0, QColor(2, 8, 16, 210))
                p.fillRect(QRectF(0, h * 0.58, w, h * 0.42), btm)

        elif is_dir:
            # Futuristic Holographic Folder Graphic
            fw = w * 0.54
            fh = h * 0.50
            fx = (w - fw) / 2.0
            fy = (h - fh) / 2.0 + 3.0

            tab = QPainterPath()
            tab.moveTo(fx, fy + 4)
            tab.lineTo(fx, fy - 7)
            tab.lineTo(fx + fw * 0.42, fy - 7)
            tab.lineTo(fx + fw * 0.52, fy + 2)
            tab.lineTo(fx + fw, fy + 2)
            tab.lineTo(fx + fw, fy + fh)
            tab.lineTo(fx, fy + fh)
            tab.closeSubpath()

            fgrad = QLinearGradient(fx, fy - 7, fx, fy + fh)
            fgrad.setColorAt(0.0, QColor(c2.red(), c2.green(), c2.blue(), 110))
            fgrad.setColorAt(1.0, QColor(c1.red(), c1.green(), c1.blue(), 38))
            p.fillPath(tab, fgrad)
            p.setPen(QPen(c2, 1.8))
            p.drawPath(tab)

            # Inner glowing data lines
            p.setPen(QPen(QColor(c1.red(), c1.green(), c1.blue(), 165), 1.2))
            p.drawLine(int(fx + 8), int(fy + fh * 0.46), int(fx + fw - 8), int(fy + fh * 0.46))
            p.drawLine(int(fx + 8), int(fy + fh * 0.68), int(fx + fw * 0.66), int(fy + fh * 0.68))

        elif is_audio:
            # Neon Audio Equalizer HUD Card
            bars = [0.28, 0.52, 0.85, 0.62, 0.94, 0.48, 0.76, 0.40, 0.68, 0.34]
            bw = max(4.0, (w * 0.68) / (len(bars) * 1.5))
            start_x = (w - len(bars) * bw * 1.45) / 2.0
            base_y = h * 0.76
            max_bh = h * 0.48
            for idx, amp in enumerate(bars):
                bh = max_bh * amp
                bx = start_x + idx * bw * 1.45
                col = c2 if idx % 2 == 0 else c1
                p.fillRect(QRectF(bx, base_y - bh, bw, bh), QColor(col.red(), col.green(), col.blue(), 205))

        else:
            # Futuristic Holographic Document / Code / Binary Badge
            p.setPen(QPen(QColor(c1.red(), c1.green(), c1.blue(), 26), 1))
            for gx in range(8, w, 16):
                p.drawLine(gx, 0, gx, h)
            doc_w = w * 0.42
            doc_h = h * 0.56
            dx = (w - doc_w) / 2.0
            dy = (h - doc_h) / 2.0
            fold = min(12.0, doc_w * 0.25)
            dpath = QPainterPath()
            dpath.moveTo(dx, dy)
            dpath.lineTo(dx + doc_w - fold, dy)
            dpath.lineTo(dx + doc_w, dy + fold)
            dpath.lineTo(dx + doc_w, dy + doc_h)
            dpath.lineTo(dx, dy + doc_h)
            dpath.closeSubpath()
            p.fillPath(dpath, QColor(8, 24, 42, 190))
            p.setPen(QPen(c1, 1.5))
            p.drawPath(dpath)

            p.setPen(c2)
            p.setFont(QFont("JetBrains Mono", max(7, min(11, h // 9)), QFont.Weight.Bold))
            p.drawText(QRectF(dx, dy + 4, doc_w, doc_h - 4), Qt.AlignmentFlag.AlignCenter, fallback_tag[:6])

        # Center translucent play emblem for Videos
        if is_video and w >= 72:
            r = max(12.0, min(20.0, h * 0.21))
            cx, cy = w / 2.0, h / 2.0
            p.setBrush(QBrush(QColor(3, 12, 24, 185)))
            p.setPen(QPen(c1, 1.8))
            p.drawEllipse(QPointF(cx, cy), r, r)
            tri = QPolygonF([
                QPointF(cx - r * 0.30, cy - r * 0.46),
                QPointF(cx + r * 0.52, cy),
                QPointF(cx - r * 0.30, cy + r * 0.46),
            ])
            p.setBrush(QBrush(c2))
            p.setPen(Qt.PenStyle.NoPen)
            p.drawPolygon(tri)

        # Top-right sleek format badge pill (e.g., PNG, JPG, MP4, SVG)
        if badge and w >= 90:
            p.setFont(QFont("JetBrains Mono", max(7, min(8, h // 12)), QFont.Weight.Bold))
            bw_px = max(28, len(badge) * 7 + 10)
            bh_px = 15
            bx = w - bw_px - 5
            by = 5
            p.setBrush(QBrush(QColor(3, 12, 24, 215)))
            p.setPen(QPen(QColor(c1.red(), c1.green(), c1.blue(), 195), 1.0))
            p.drawRoundedRect(QRectF(bx, by, bw_px, bh_px), 3.5, 3.5)
            p.setPen(c1)
            p.drawText(QRectF(bx, by, bw_px, bh_px), Qt.AlignmentFlag.AlignCenter, badge)

        # Bottom-right duration / resolution pill
        if bottom_tag and w >= 90:
            p.setFont(QFont("JetBrains Mono", 7, QFont.Weight.Bold))
            tw_px = max(32, len(bottom_tag) * 6 + 10)
            th_px = 15
            tx = w - tw_px - 5
            ty = h - th_px - 5
            p.setBrush(QBrush(QColor(3, 12, 24, 225)))
            p.setPen(QPen(c2, 1.0))
            p.drawRoundedRect(QRectF(tx, ty, tw_px, th_px), 3.5, 3.5)
            p.setPen(c2)
            p.drawText(QRectF(tx, ty, tw_px, th_px), Qt.AlignmentFlag.AlignCenter, bottom_tag)

        p.restore()

        # Glowing outer HUD border + subtle corner ticks
        border_col = QColor(c2.red(), c2.green(), c2.blue(), 165) if is_dir else QColor(c1.red(), c1.green(), c1.blue(), 145)
        p.setPen(QPen(border_col, 1.25))
        p.setBrush(Qt.BrushStyle.NoBrush)
        p.drawPath(clip_path)

        tick = min(9, w // 12)
        p.setPen(QPen(c2, 1.8))
        p.drawLine(3, 3, 3 + tick, 3)
        p.drawLine(3, 3, 3, 3 + tick)
        p.drawLine(w - 3, h - 3, w - 3 - tick, h - 3)
        p.drawLine(w - 3, h - 3, w - 3, h - 3 - tick)
        p.end()
        return img

    def load_image_fast(path: Path, target_w: int, target_h: int) -> QImage | None:
        """Fast memory-efficient QImageReader loader with SVG/WebP/ffmpeg fallback."""
        try:
            reader = QImageReader(str(path))
            reader.setAutoTransform(True)
            orig = reader.size()
            if orig.isValid() and orig.width() > 0 and orig.height() > 0:
                scaled_sz = orig.scaled(
                    max(target_w * 2, 320),
                    max(target_h * 2, 200),
                    Qt.AspectRatioMode.KeepAspectRatio,
                )
                if scaled_sz.width() > 0 and scaled_sz.height() > 0:
                    reader.setScaledSize(scaled_sz)
            img = reader.read()
            if not img.isNull():
                return img
        except Exception:
            pass

        # Fallback: direct QImage constructor
        try:
            img = QImage(str(path))
            if not img.isNull():
                return img
        except Exception:
            pass

        # Fallback: rsvg-convert / ImageMagick for SVG/SVGZ when qt6-svg-plugins is absent
        ext = path.suffix.lower()
        if ext in (".svg", ".svgz"):
            tmp_png = THUMB_CACHE_DIR / f"_svg_{os.getpid()}_{threading.get_ident()}.png"
            for cmd_name, cmd_args in (
                ("rsvg-convert", ["rsvg-convert", "-w", str(max(target_w * 2, 256)), "-o", str(tmp_png), str(path)]),
                ("magick", ["magick", "-background", "none", str(path), "-resize", f"{max(target_w * 2, 256)}x", str(tmp_png)]),
                ("convert", ["convert", "-background", "none", str(path), "-resize", f"{max(target_w * 2, 256)}x", str(tmp_png)]),
            ):
                if shutil.which(cmd_name):
                    try:
                        res = subprocess.run(cmd_args, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=4)
                        if res.returncode == 0 and tmp_png.exists():
                            img = QImage(str(tmp_png))
                            tmp_png.unlink(missing_ok=True)
                            if not img.isNull():
                                return img
                    except Exception:
                        pass

        # Fallback: Pillow (PIL) decode (handles WebP/TIFF/ICO when Qt imageformat plugins are absent)
        try:
            from PIL import Image as PilImage  # type: ignore
            with PilImage.open(path) as pil_im:
                pil_im = pil_im.convert("RGBA")
                pil_im.thumbnail((max(target_w * 2, 320), max(target_h * 2, 200)))
                data = pil_im.tobytes("raw", "RGBA")
                qim = QImage(data, pil_im.width, pil_im.height, pil_im.width * 4, QImage.Format.Format_RGBA8888)
                return qim.copy()
        except Exception:
            pass

        # Fallback: ffmpeg image decode (handles AVIF/HEIC/WebP/exotic formats)
        ffmpeg = shutil.which("ffmpeg")
        if ffmpeg:
            try:
                tmp = THUMB_CACHE_DIR / f"_tmp_{os.getpid()}_{threading.get_ident()}.jpg"
                res = subprocess.run(
                    [
                        ffmpeg, "-hide_banner", "-loglevel", "error",
                        "-i", str(path), "-frames:v", "1",
                        "-vf", f"scale='min({max(target_w * 2, 320)},iw)':-2",
                        "-y", str(tmp),
                    ],
                    stdout=subprocess.DEVNULL,
                    stderr=subprocess.DEVNULL,
                    timeout=4,
                )
                if res.returncode == 0 and tmp.exists():
                    img = QImage(str(tmp))
                    tmp.unlink(missing_ok=True)
                    if not img.isNull():
                        return img
            except Exception:
                pass
        return None

    class ThumbnailWorker(QThread):
        """Asynchronous thumbnail generator so 4K wallpapers & HD videos never lag the UI."""
        ready = pyqtSignal(int, str, QImage, str)  # (generation, path_str, card_image, meta_badge)

        def __init__(self, parent=None):
            super().__init__(parent)
            self._queue: queue.Queue = queue.Queue()
            self._gen = 0
            self._stop = False
            self._lock = threading.Lock()

        def reset_generation(self) -> int:
            with self._lock:
                self._gen += 1
                gen = self._gen
            # Drain stale items quickly
            while True:
                try:
                    self._queue.get_nowait()
                except queue.Empty:
                    break
            return gen

        def enqueue(self, gen: int, path: Path, w: int, h: int, c1: str, c2: str):
            self._queue.put((gen, path, w, h, c1, c2))

        def stop_worker(self):
            self._stop = True
            self.reset_generation()
            self._queue.put(None)
            self.wait(1200)

        def _cache_key(self, path: Path, w: int, h: int) -> Path:
            try:
                st = path.lstat()
                raw = f"{path}|{st.st_mtime_ns}|{st.st_size}|{w}x{h}"
            except Exception:
                raw = f"{path}|{w}x{h}"
            digest = hashlib.sha1(raw.encode("utf-8", errors="ignore")).hexdigest()
            return THUMB_CACHE_DIR / f"{digest}.jpg"

        def run(self):
            while not self._stop:
                task = self._queue.get()
                if task is None or self._stop:
                    break
                gen, path, w, h, c1, c2 = task
                with self._lock:
                    if gen != self._gen:
                        continue

                try:
                    if not path.exists() or path.is_dir():
                        continue
                    ext = path.suffix.lower()
                    cache_jpg = self._cache_key(path, w, h)
                    raw_img: QImage | None = None
                    meta_tag = ""
                    badge = ext.lstrip(".").upper()[:5]

                    if ext in IMAGE_EXTS:
                        if cache_jpg.exists():
                            loaded = QImage(str(cache_jpg))
                            if not loaded.isNull():
                                raw_img = loaded
                        if raw_img is None:
                            raw_img = load_image_fast(path, w, h)
                            if raw_img is not None and not raw_img.isNull() and ext not in (".svg", ".svgz", ".ico"):
                                try:
                                    save_img = raw_img.scaled(
                                        max(w * 2, 260), max(h * 2, 160),
                                        Qt.AspectRatioMode.KeepAspectRatio,
                                        Qt.TransformationMode.SmoothTransformation,
                                    )
                                    save_img.save(str(cache_jpg), "JPG", 86)
                                except Exception:
                                    pass
                        if raw_img is not None and not raw_img.isNull():
                            card = render_hud_card(raw_img, w, h, c1, c2, badge=badge)
                            with self._lock:
                                if gen == self._gen:
                                    self.ready.emit(gen, str(path), card, badge)

                    elif ext in VIDEO_EXTS:
                        dur_s, dim = probe_media_info(path)
                        meta_tag = format_duration(dur_s) or dim
                        if cache_jpg.exists():
                            loaded = QImage(str(cache_jpg))
                            if not loaded.isNull():
                                raw_img = loaded
                        if raw_img is None:
                            seek = min(max(0.5, dur_s * 0.15), 4.0) if dur_s > 1.5 else 0.2
                            if extract_video_frame(path, cache_jpg, seek_sec=seek, max_w=max(w * 2, 320)):
                                loaded = QImage(str(cache_jpg))
                                if not loaded.isNull():
                                    raw_img = loaded
                        card = render_hud_card(
                            raw_img, w, h, c1, c2,
                            badge=badge or "VID",
                            bottom_tag=meta_tag,
                            is_video=True,
                            fallback_tag="VIDEO",
                        )
                        with self._lock:
                            if gen == self._gen:
                                self.ready.emit(gen, str(path), card, meta_tag)

                    elif ext in AUDIO_EXTS:
                        dur_s, _ = probe_media_info(path)
                        meta_tag = format_duration(dur_s)
                        if cache_jpg.exists():
                            loaded = QImage(str(cache_jpg))
                            if not loaded.isNull():
                                raw_img = loaded
                        if raw_img is None and extract_audio_cover(path, cache_jpg):
                            loaded = QImage(str(cache_jpg))
                            if not loaded.isNull():
                                raw_img = loaded
                        card = render_hud_card(
                            raw_img, w, h, c1, c2,
                            badge=badge or "AUD",
                            bottom_tag=meta_tag,
                            is_audio=(raw_img is None),
                            fallback_tag="AUDIO",
                        )
                        with self._lock:
                            if gen == self._gen:
                                self.ready.emit(gen, str(path), card, meta_tag)
                except Exception:
                    continue

    class HudAnimatedHeader(QWidget):
        """Animated Sci-Fi Scanning Bar & Holographic Telemetry Banner."""
        def __init__(self, c1: str, c2: str):
            super().__init__()
            self.c1 = QColor(c1)
            self.c2 = QColor(c2)
            self.theme_name = "cryo-cyan"
            self._phase = 0.0
            self._sweep = 0.0
            self.status_right = "LIVE PREVIEW ENGINE: ACTIVE"
            self.setFixedHeight(38)

        def set_palette(self, c1: str, c2: str, tname: str):
            self.c1 = QColor(c1)
            self.c2 = QColor(c2)
            self.theme_name = tname
            self.update()

        def trigger_transition(self):
            self._sweep = 1.0

        def step_anim(self):
            self._phase = (self._phase + 0.035) % 1.0
            if self._sweep > 0.0:
                self._sweep = max(0.0, self._sweep - 0.12)
            self.update()

        def paintEvent(self, _evt):
            p = QPainter(self)
            p.setRenderHint(QPainter.RenderHint.Antialiasing)
            w, h = self.width(), self.height()

            grad = QLinearGradient(0, 0, w, 0)
            grad.setColorAt(0.0, QColor(4, 12, 24))
            grad.setColorAt(0.5, QColor(7, 22, 38))
            grad.setColorAt(1.0, QColor(4, 12, 24))
            p.fillRect(0, 0, w, h, grad)

            p.setPen(QPen(QColor(self.c1.red(), self.c1.green(), self.c1.blue(), 28), 1))
            for x in range(0, w, 24):
                p.drawLine(x, 0, x, h)

            scan_x = int(self._phase * w)
            p.setPen(QPen(QColor(self.c1.red(), self.c1.green(), self.c1.blue(), 95), 1.2))
            p.drawLine(0, h - 1, w, h - 1)
            pulse = QLinearGradient(scan_x - 120, 0, scan_x + 120, 0)
            pulse.setColorAt(0.0, QColor(self.c1.red(), self.c1.green(), self.c1.blue(), 0))
            pulse.setColorAt(0.5, self.c2)
            pulse.setColorAt(1.0, QColor(self.c1.red(), self.c1.green(), self.c1.blue(), 0))
            p.fillRect(scan_x - 120, h - 3, 240, 3, pulse)

            if self._sweep > 0.01:
                sw_alpha = int(self._sweep * 62)
                sw_w = int((1.0 - self._sweep) * w)
                p.fillRect(0, 0, sw_w, h, QColor(self.c1.red(), self.c1.green(), self.c1.blue(), sw_alpha))

            p.setPen(self.c1)
            p.setFont(QFont("JetBrains Mono", 11, QFont.Weight.Bold))
            p.drawText(
                QRectF(14, 0, 480, h),
                Qt.AlignmentFlag.AlignVCenter | Qt.AlignmentFlag.AlignLeft,
                f"◈ CYBEREXPLORER v{APP_VERSION}  //  HOLOGRAPHIC MEDIA & FILE EXPLORER",
            )

            p.setPen(self.c2)
            p.setFont(QFont("JetBrains Mono", 9, QFont.Weight.Bold))
            p.drawText(
                QRectF(w - 450, 0, 436, h),
                Qt.AlignmentFlag.AlignVCenter | Qt.AlignmentFlag.AlignRight,
                f"THEME: {self.theme_name.upper()}  •  {self.status_right}",
            )
            p.end()

    class ExplorerPane(QFrame):
        """Interactive HUD directory pane with live visual thumbnails in Grid & List views + Hover Preview."""
        path_changed = pyqtSignal(Path)
        selection_changed = pyqtSignal(object)  # Path or None
        hover_changed = pyqtSignal(object)      # Path or None (live preview without clicking!)
        request_open_terminal = pyqtSignal(Path)
        request_set_wallpaper = pyqtSignal(Path)
        request_clipboard = pyqtSignal(str, list)
        request_status = pyqtSignal(str)

        def __init__(self, initial_dir: Path, c1: str, c2: str):
            super().__init__()
            self.setObjectName("explorerPane")
            self.c1 = c1
            self.c2 = c2
            self.current_dir = initial_dir if initial_dir.exists() else Path.home()
            self.history: list[Path] = [self.current_dir]
            self.hist_idx = 0
            self.show_hidden = False
            self.view_mode = "grid"  # Visual HUD Thumbnail Grid ON by default!
            self.zoom_key = "M"
            self._entries: list[Path] = []
            self._grid_map: dict[str, QListWidgetItem] = {}
            self._table_map: dict[str, QTableWidgetItem] = {}
            self._icon_mem_cache: dict[tuple[str, int, int], QIcon] = {}
            self._thumb_gen = 0

            self.thumb_worker = ThumbnailWorker(self)
            self.thumb_worker.ready.connect(self._on_thumb_ready)
            self.thumb_worker.start()

            lay = QVBoxLayout(self)
            lay.setContentsMargins(6, 6, 6, 6)
            lay.setSpacing(5)

            # Navigation + Breadcrumb Row
            nav = QHBoxLayout()
            nav.setSpacing(4)
            self.btn_back = QPushButton("◀")
            self.btn_fwd = QPushButton("▶")
            self.btn_up = QPushButton("▲")
            self.btn_home = QPushButton("⌂")
            self.btn_ref = QPushButton("↻")
            for b, tip in (
                (self.btn_back, "Back"),
                (self.btn_fwd, "Forward"),
                (self.btn_up, "Parent Folder"),
                (self.btn_home, "Home (~)"),
                (self.btn_ref, "Refresh (F5)"),
            ):
                b.setFixedSize(28, 26)
                b.setToolTip(tip)
                nav.addWidget(b)

            self.path_edit = QLineEdit(str(self.current_dir))
            self.path_edit.setPlaceholderText("Enter directory path and press Enter...")
            self.path_edit.returnPressed.connect(self._on_path_entered)
            nav.addWidget(self.path_edit, 3)

            self.filter_edit = QLineEdit()
            self.filter_edit.setPlaceholderText("🔍 Filter...")
            self.filter_edit.setFixedWidth(145)
            self.filter_edit.textChanged.connect(lambda _t: self._render_entries())
            nav.addWidget(self.filter_edit)
            lay.addLayout(nav)

            # Clickable Breadcrumb Trail Bar
            self.crumb_bar = QHBoxLayout()
            self.crumb_bar.setSpacing(3)
            self.crumb_bar.setContentsMargins(0, 0, 0, 0)
            crumb_wrap = QWidget()
            crumb_wrap.setLayout(self.crumb_bar)
            crumb_wrap.setFixedHeight(24)
            lay.addWidget(crumb_wrap)

            # Table View (Detailed Telemetry List WITH Live 48x30 Thumbnails!)
            self.table = QTableWidget(0, 5)
            self.table.setHorizontalHeaderLabels(["PREVIEW / NAME", "SIZE", "TYPE", "PERMISSIONS", "MODIFIED"])
            self.table.verticalHeader().setVisible(False)
            self.table.verticalHeader().setDefaultSectionSize(38)
            self.table.setIconSize(QSize(52, 32))
            self.table.setSelectionBehavior(QAbstractItemView.SelectionBehavior.SelectRows)
            self.table.setSelectionMode(QAbstractItemView.SelectionMode.ExtendedSelection)
            self.table.setEditTriggers(QAbstractItemView.EditTrigger.NoEditTriggers)
            self.table.setShowGrid(False)
            self.table.setAlternatingRowColors(True)
            self.table.setMouseTracking(True)
            hdr = self.table.horizontalHeader()
            hdr.setSectionResizeMode(0, QHeaderView.ResizeMode.Stretch)
            hdr.setSectionResizeMode(1, QHeaderView.ResizeMode.ResizeToContents)
            hdr.setSectionResizeMode(2, QHeaderView.ResizeMode.ResizeToContents)
            hdr.setSectionResizeMode(3, QHeaderView.ResizeMode.ResizeToContents)
            hdr.setSectionResizeMode(4, QHeaderView.ResizeMode.ResizeToContents)
            self.table.itemSelectionChanged.connect(self._emit_selection)
            self.table.cellDoubleClicked.connect(self._on_table_dblclick)
            self.table.cellEntered.connect(self._on_table_hover)
            self.table.setContextMenuPolicy(Qt.ContextMenuPolicy.CustomContextMenu)
            self.table.customContextMenuRequested.connect(self._show_context_menu)
            self.table.hide()
            lay.addWidget(self.table, 1)

            # Grid View (Large Live Holographic Media & File Preview Cards!)
            self.grid = QListWidget()
            self.grid.setViewMode(QListWidget.ViewMode.IconMode)
            self.grid.setResizeMode(QListWidget.ResizeMode.Adjust)
            self.grid.setMovement(QListWidget.Movement.Static)
            self.grid.setFlow(QListWidget.Flow.LeftToRight)
            self.grid.setWrapping(True)
            self.grid.setUniformItemSizes(True)
            self.grid.setSpacing(10)
            self.grid.setWordWrap(True)
            self.grid.setMouseTracking(True)
            self.grid.setSelectionMode(QAbstractItemView.SelectionMode.ExtendedSelection)
            self.grid.itemSelectionChanged.connect(self._emit_selection)
            self.grid.itemDoubleClicked.connect(self._on_grid_dblclick)
            self.grid.itemEntered.connect(self._on_grid_hover)
            self.grid.setContextMenuPolicy(Qt.ContextMenuPolicy.CustomContextMenu)
            self.grid.customContextMenuRequested.connect(self._show_context_menu)
            self._apply_zoom_geometry()
            lay.addWidget(self.grid, 1)

            # Signals
            self.btn_back.clicked.connect(self.go_back)
            self.btn_fwd.clicked.connect(self.go_forward)
            self.btn_up.clicked.connect(self.go_up)
            self.btn_home.clicked.connect(lambda: self.navigate(Path.home()))
            self.btn_ref.clicked.connect(self.refresh)

            self.navigate(self.current_dir, record=False)

        def set_palette(self, c1: str, c2: str):
            self.c1 = c1
            self.c2 = c2
            self._icon_mem_cache.clear()
            self._render_entries()

        def set_zoom(self, zoom_key: str):
            if zoom_key not in ZOOM_PRESETS:
                return
            self.zoom_key = zoom_key
            self._apply_zoom_geometry()
            self._render_entries()

        def _apply_zoom_geometry(self):
            iw, ih, gw, gh = ZOOM_PRESETS.get(self.zoom_key, ZOOM_PRESETS["M"])
            self.grid.setIconSize(QSize(iw, ih))
            self.grid.setGridSize(QSize(gw, gh))

        def set_view_mode(self, mode: str):
            self.view_mode = "grid" if mode == "grid" else "list"
            self.table.setVisible(self.view_mode == "list")
            self.grid.setVisible(self.view_mode == "grid")
            self._render_entries()

        def set_show_hidden(self, show: bool):
            self.show_hidden = bool(show)
            self.refresh()

        def shutdown(self):
            self.thumb_worker.stop_worker()

        def _placeholder_icon(self, p: Path, is_dir: bool, w: int, h: int) -> QIcon:
            ext = p.suffix.lower()
            if is_dir:
                key = ("__DIR__", w, h)
                if key not in self._icon_mem_cache:
                    img = render_hud_card(None, w, h, self.c1, self.c2, is_dir=True, badge="DIR")
                    self._icon_mem_cache[key] = QIcon(QPixmap.fromImage(img))
                return self._icon_mem_cache[key]

            if ext in IMAGE_EXTS:
                tag = ext.lstrip(".").upper()[:5] or "IMG"
                key = (f"__IMG_{tag}", w, h)
                if key not in self._icon_mem_cache:
                    img = render_hud_card(None, w, h, self.c1, self.c2, badge=tag, fallback_tag=tag)
                    self._icon_mem_cache[key] = QIcon(QPixmap.fromImage(img))
                return self._icon_mem_cache[key]

            if ext in VIDEO_EXTS:
                tag = ext.lstrip(".").upper()[:5] or "VID"
                key = (f"__VID_{tag}", w, h)
                if key not in self._icon_mem_cache:
                    img = render_hud_card(None, w, h, self.c1, self.c2, badge=tag, is_video=True, fallback_tag="VIDEO")
                    self._icon_mem_cache[key] = QIcon(QPixmap.fromImage(img))
                return self._icon_mem_cache[key]

            if ext in AUDIO_EXTS:
                tag = ext.lstrip(".").upper()[:5] or "AUD"
                key = (f"__AUD_{tag}", w, h)
                if key not in self._icon_mem_cache:
                    img = render_hud_card(None, w, h, self.c1, self.c2, badge=tag, is_audio=True, fallback_tag="AUDIO")
                    self._icon_mem_cache[key] = QIcon(QPixmap.fromImage(img))
                return self._icon_mem_cache[key]

            tag = ext.lstrip(".").upper()[:5] or "FILE"
            key = (f"__FILE_{tag}", w, h)
            if key not in self._icon_mem_cache:
                img = render_hud_card(None, w, h, self.c1, self.c2, fallback_tag=tag)
                self._icon_mem_cache[key] = QIcon(QPixmap.fromImage(img))
            return self._icon_mem_cache[key]

        def _on_thumb_ready(self, gen: int, path_str: str, card_img: QImage, _meta: str):
            if gen != self._thumb_gen or card_img.isNull():
                return
            icon = QIcon(QPixmap.fromImage(card_img))
            if self.view_mode == "grid":
                iw, ih, _, _ = ZOOM_PRESETS.get(self.zoom_key, ZOOM_PRESETS["M"])
                self._icon_mem_cache[(path_str, iw, ih)] = icon
                it = self._grid_map.get(path_str)
                if it is not None:
                    it.setIcon(icon)
            else:
                self._icon_mem_cache[(path_str, 52, 32)] = icon
                it = self._table_map.get(path_str)
                if it is not None:
                    it.setIcon(icon)

        def _rebuild_breadcrumbs(self):
            while self.crumb_bar.count():
                item = self.crumb_bar.takeAt(0)
                w = item.widget()
                if w:
                    w.deleteLater()
            parts = self.current_dir.parts
            acc = Path("/")
            for idx, part in enumerate(parts):
                acc = Path("/") if idx == 0 else (acc / part)
                target = acc
                lbl = "/" if part == "/" else part
                b = QPushButton(lbl)
                b.setObjectName("crumbBtn")
                b.setFixedHeight(21)
                b.clicked.connect(lambda _checked=False, p=target: self.navigate(p))
                self.crumb_bar.addWidget(b)
                if idx < len(parts) - 1:
                    sep = QLabel("›")
                    sep.setStyleSheet("color: #4f7b96; font-weight: 700;")
                    self.crumb_bar.addWidget(sep)
            self.crumb_bar.addStretch(1)

        def navigate(self, target: Path, record: bool = True):
            try:
                resolved = target.expanduser().resolve()
            except Exception:
                resolved = target
            if not resolved.exists() or not resolved.is_dir():
                self.request_status.emit(f"Cannot open directory: {target}")
                return
            self.current_dir = resolved
            if record:
                if self.hist_idx < len(self.history) - 1:
                    self.history = self.history[: self.hist_idx + 1]
                if not self.history or self.history[-1] != resolved:
                    self.history.append(resolved)
                    self.hist_idx = len(self.history) - 1
            self.path_edit.setText(str(self.current_dir))
            self.btn_back.setEnabled(self.hist_idx > 0)
            self.btn_fwd.setEnabled(self.hist_idx < len(self.history) - 1)
            self._rebuild_breadcrumbs()
            self.refresh()
            self.path_changed.emit(self.current_dir)

        def go_back(self):
            if self.hist_idx > 0:
                self.hist_idx -= 1
                self.navigate(self.history[self.hist_idx], record=False)

        def go_forward(self):
            if self.hist_idx < len(self.history) - 1:
                self.hist_idx += 1
                self.navigate(self.history[self.hist_idx], record=False)

        def go_up(self):
            if self.current_dir.parent != self.current_dir:
                self.navigate(self.current_dir.parent)

        def _on_path_entered(self):
            raw = self.path_edit.text().strip()
            if raw:
                self.navigate(Path(raw))

        def refresh(self):
            entries: list[Path] = []
            try:
                for p in self.current_dir.iterdir():
                    if not self.show_hidden and p.name.startswith("."):
                        continue
                    entries.append(p)
            except PermissionError:
                self.request_status.emit(f"Permission restricted: {self.current_dir}")
            except Exception as exc:
                self.request_status.emit(f"Read error: {exc}")
            entries.sort(key=lambda x: (not x.is_dir(), x.name.lower()))
            self._entries = entries
            self._render_entries()

        def _filtered(self) -> list[Path]:
            q = self.filter_edit.text().strip().lower()
            if not q:
                return self._entries
            return [p for p in self._entries if q in p.name.lower()]

        def _render_entries(self):
            items = self._filtered()
            self._thumb_gen = self.thumb_worker.reset_generation()
            self._grid_map.clear()
            self._table_map.clear()

            # Keep in-memory icon cache bounded so RAM stays feather-light
            if len(self._icon_mem_cache) > 600:
                self._icon_mem_cache.clear()

            if self.view_mode == "list":
                tw, th = 52, 32
                self.table.setRowCount(len(items))
                for row, p in enumerate(items):
                    is_dir = p.is_dir()
                    p_str = str(p)
                    try:
                        st = p.lstat()
                        sz = "<DIR>" if is_dir else human_size(st.st_size)
                        mode = file_mode_str(st)
                        mtime = datetime.fromtimestamp(st.st_mtime).strftime("%Y-%m-%d %H:%M")
                    except Exception:
                        sz, mode, mtime = "--", "----------", "--"
                    ftype = "Folder" if is_dir else ((p.suffix.lstrip(".").upper() + " File") if p.suffix else "File")

                    cached = self._icon_mem_cache.get((p_str, tw, th))
                    icon = cached if cached is not None else self._placeholder_icon(p, is_dir, tw, th)
                    name_it = QTableWidgetItem(icon, p.name)
                    name_it.setData(Qt.ItemDataRole.UserRole, p_str)
                    if is_dir:
                        name_it.setForeground(QColor(self.c2))
                    self.table.setItem(row, 0, name_it)
                    self.table.setItem(row, 1, QTableWidgetItem(sz))
                    self.table.setItem(row, 2, QTableWidgetItem(ftype))
                    self.table.setItem(row, 3, QTableWidgetItem(mode))
                    self.table.setItem(row, 4, QTableWidgetItem(mtime))
                    self._table_map[p_str] = name_it

                    if cached is None and not is_dir and p.suffix.lower() in (IMAGE_EXTS | VIDEO_EXTS | AUDIO_EXTS):
                        self.thumb_worker.enqueue(self._thumb_gen, p, tw, th, self.c1, self.c2)
            else:
                iw, ih, _, _ = ZOOM_PRESETS.get(self.zoom_key, ZOOM_PRESETS["M"])
                max_chars = 16 if self.zoom_key == "S" else (21 if self.zoom_key == "M" else 28)
                self.grid.clear()
                for p in items:
                    is_dir = p.is_dir()
                    p_str = str(p)
                    short = p.name if len(p.name) <= max_chars else (p.name[: max_chars - 3] + "...")
                    cached = self._icon_mem_cache.get((p_str, iw, ih))
                    icon = cached if cached is not None else self._placeholder_icon(p, is_dir, iw, ih)
                    it = QListWidgetItem(icon, short)
                    it.setData(Qt.ItemDataRole.UserRole, p_str)
                    it.setToolTip(f"{p.name}\n{p_str}")
                    it.setTextAlignment(Qt.AlignmentFlag.AlignHCenter | Qt.AlignmentFlag.AlignTop)
                    if is_dir:
                        it.setForeground(QColor(self.c2))
                    self.grid.addItem(it)
                    self._grid_map[p_str] = it

                    if cached is None and not is_dir and p.suffix.lower() in (IMAGE_EXTS | VIDEO_EXTS | AUDIO_EXTS):
                        self.thumb_worker.enqueue(self._thumb_gen, p, iw, ih, self.c1, self.c2)

            dirs = sum(1 for x in items if x.is_dir())
            files = len(items) - dirs
            media_cnt = sum(1 for x in items if (not x.is_dir()) and x.suffix.lower() in (IMAGE_EXTS | VIDEO_EXTS | AUDIO_EXTS))
            extra = f" • {media_cnt} live previews" if media_cnt else ""
            self.request_status.emit(f"{len(items)} items ({dirs} folders, {files} files{extra}) — {self.current_dir}")

        def selected_paths(self) -> list[Path]:
            paths: list[Path] = []
            if self.view_mode == "list":
                rows = sorted({idx.row() for idx in self.table.selectedIndexes()})
                for r in rows:
                    it = self.table.item(r, 0)
                    if it and it.data(Qt.ItemDataRole.UserRole):
                        paths.append(Path(it.data(Qt.ItemDataRole.UserRole)))
            else:
                for it in self.grid.selectedItems():
                    if it.data(Qt.ItemDataRole.UserRole):
                        paths.append(Path(it.data(Qt.ItemDataRole.UserRole)))
            return paths

        def _emit_selection(self):
            sel = self.selected_paths()
            self.selection_changed.emit(sel[0] if sel else None)

        def _on_grid_hover(self, item: QListWidgetItem):
            if item and item.data(Qt.ItemDataRole.UserRole):
                self.hover_changed.emit(Path(item.data(Qt.ItemDataRole.UserRole)))

        def _on_table_hover(self, row: int, _col: int):
            it = self.table.item(row, 0)
            if it and it.data(Qt.ItemDataRole.UserRole):
                self.hover_changed.emit(Path(it.data(Qt.ItemDataRole.UserRole)))

        def open_path(self, p: Path):
            if p.is_dir():
                self.navigate(p)
                return
            try:
                ext = p.suffix.lower()
                if ext in (VIDEO_EXTS | AUDIO_EXTS) and shutil.which("mpv"):
                    subprocess.Popen(["mpv", "--force-window=yes", str(p)], start_new_session=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
                elif shutil.which("xdg-open"):
                    subprocess.Popen(["xdg-open", str(p)], start_new_session=True, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
                else:
                    self.request_status.emit(f"Selected: {p}")
            except Exception as exc:
                self.request_status.emit(f"Open error: {exc}")

        def _on_table_dblclick(self, row: int, _col: int):
            it = self.table.item(row, 0)
            if it and it.data(Qt.ItemDataRole.UserRole):
                self.open_path(Path(it.data(Qt.ItemDataRole.UserRole)))

        def _on_grid_dblclick(self, item: QListWidgetItem):
            if item and item.data(Qt.ItemDataRole.UserRole):
                self.open_path(Path(item.data(Qt.ItemDataRole.UserRole)))

        def create_folder(self):
            name, ok = QInputDialog.getText(self, "New Folder", "Enter new folder name:")
            if ok and name.strip():
                try:
                    (self.current_dir / name.strip()).mkdir(parents=False, exist_ok=False)
                    self.refresh()
                except Exception as exc:
                    QMessageBox.warning(self, "Create Folder Error", str(exc))

        def create_file(self):
            name, ok = QInputDialog.getText(self, "New File", "Enter new filename (e.g. notes.txt, script.py):")
            if ok and name.strip():
                try:
                    (self.current_dir / name.strip()).touch(exist_ok=False)
                    self.refresh()
                except Exception as exc:
                    QMessageBox.warning(self, "Create File Error", str(exc))

        def rename_selected(self):
            sel = self.selected_paths()
            if len(sel) != 1:
                return
            src = sel[0]
            new_name, ok = QInputDialog.getText(self, "Rename", "New name:", text=src.name)
            if ok and new_name.strip() and new_name.strip() != src.name:
                try:
                    src.rename(src.parent / new_name.strip())
                    self.refresh()
                except Exception as exc:
                    QMessageBox.warning(self, "Rename Error", str(exc))

        def delete_selected(self):
            sel = self.selected_paths()
            if not sel:
                return
            names = "\n".join(f"  • {p.name}" for p in sel[:8])
            if len(sel) > 8:
                names += f"\n  ... (+{len(sel) - 8} more)"
            ans = QMessageBox.question(
                self,
                "Confirm Delete",
                f"Permanently delete {len(sel)} selected item(s)?\n\n{names}",
                QMessageBox.StandardButton.Yes | QMessageBox.StandardButton.No,
            )
            if ans != QMessageBox.StandardButton.Yes:
                return
            for p in sel:
                try:
                    if p.is_dir() and not p.is_symlink():
                        shutil.rmtree(p)
                    else:
                        p.unlink()
                except Exception as exc:
                    QMessageBox.warning(self, "Delete Error", f"{p.name}: {exc}")
            self.refresh()

        def _show_context_menu(self, pos):
            widget = self.table if self.view_mode == "list" else self.grid
            sel = self.selected_paths()
            menu = QMenu(self)

            if len(sel) == 1:
                p = sel[0]
                a_open = QAction("▶ Open / Play", self)
                a_open.triggered.connect(lambda: self.open_path(p))
                menu.addAction(a_open)
                if p.is_file() and p.suffix.lower() in IMAGE_EXTS:
                    a_wp = QAction("★ Set As Desktop Wallpaper", self)
                    a_wp.triggered.connect(lambda: self.request_set_wallpaper.emit(p))
                    menu.addAction(a_wp)
                if p.is_file() and shutil.which("code"):
                    a_code = QAction("💻 Open in VS Code", self)
                    a_code.triggered.connect(lambda: subprocess.Popen(["code", str(p)], start_new_session=True))
                    menu.addAction(a_code)
                menu.addSeparator()

            if sel:
                a_cp = QAction("📋 Copy", self)
                a_cp.triggered.connect(lambda: self.request_clipboard.emit("copy", sel))
                menu.addAction(a_cp)
                a_ct = QAction("✂ Cut", self)
                a_ct.triggered.connect(lambda: self.request_clipboard.emit("cut", sel))
                menu.addAction(a_ct)
            a_pa = QAction("📥 Paste Here", self)
            a_pa.triggered.connect(lambda: self.request_clipboard.emit("paste", [self.current_dir]))
            menu.addAction(a_pa)

            if len(sel) == 1:
                a_rn = QAction("✏ Rename (F2)", self)
                a_rn.triggered.connect(self.rename_selected)
                menu.addAction(a_rn)
            if sel:
                a_dl = QAction("🗑 Delete", self)
                a_dl.triggered.connect(self.delete_selected)
                menu.addAction(a_dl)

            menu.addSeparator()
            a_nf = QAction("📁 + New Folder", self)
            a_nf.triggered.connect(self.create_folder)
            menu.addAction(a_nf)
            a_nfl = QAction("📄 + New File", self)
            a_nfl.triggered.connect(self.create_file)
            menu.addAction(a_nfl)
            a_trm = QAction(">_ Open CyberTerminal Here", self)
            a_trm.triggered.connect(lambda: self.request_open_terminal.emit(self.current_dir))
            menu.addAction(a_trm)

            menu.exec(widget.viewport().mapToGlobal(pos))

    class InspectorPreviewLoader(QThread):
        """Non-blocking inspector frame extractor for large 4K images & multi-frame video preview."""
        frame_ready = pyqtSignal(int, QImage, str)  # (token, image, extra_info)

        def __init__(self, parent=None):
            super().__init__(parent)
            self._queue: queue.Queue = queue.Queue()
            self._token = 0
            self._stop = False
            self._lock = threading.Lock()

        def request(self, path: Path) -> int:
            with self._lock:
                self._token += 1
                tok = self._token
            while True:
                try:
                    self._queue.get_nowait()
                except queue.Empty:
                    break
            self._queue.put((tok, path))
            return tok

        def stop_worker(self):
            self._stop = True
            self._queue.put(None)
            self.wait(1000)

        def run(self):
            tmp_dir = Path(tempfile.gettempdir()) / f"cd_insp_{os.getpid()}"
            tmp_dir.mkdir(parents=True, exist_ok=True)
            while not self._stop:
                item = self._queue.get()
                if item is None or self._stop:
                    break
                tok, path = item
                with self._lock:
                    if tok != self._token:
                        continue
                try:
                    ext = path.suffix.lower()
                    if ext in IMAGE_EXTS:
                        img = load_image_fast(path, 340, 220)
                        if img is not None and not img.isNull():
                            reader = QImageReader(str(path))
                            sz = reader.size()
                            dim = f"{sz.width()}×{sz.height()}" if sz.isValid() else f"{img.width()}×{img.height()}"
                            with self._lock:
                                if tok == self._token:
                                    self.frame_ready.emit(tok, img, f"RES  : {dim}")
                    elif ext in VIDEO_EXTS:
                        dur_s, dim = probe_media_info(path)
                        info_parts = []
                        if dim:
                            info_parts.append(f"RES  : {dim}")
                        if dur_s > 0:
                            info_parts.append(f"TIME : {format_duration(dur_s)}")
                        extra = "\n".join(info_parts)
                        # Extract up to 3 scrub keyframes (12%, 45%, 75%)
                        seeks = [0.5] if dur_s < 2.5 else [dur_s * 0.12, dur_s * 0.45, dur_s * 0.75]
                        for idx, ss in enumerate(seeks):
                            with self._lock:
                                if tok != self._token or self._stop:
                                    break
                            out_jpg = tmp_dir / f"v_{tok}_{idx}.jpg"
                            if extract_video_frame(path, out_jpg, seek_sec=ss, max_w=420):
                                img = QImage(str(out_jpg))
                                out_jpg.unlink(missing_ok=True)
                                if not img.isNull():
                                    with self._lock:
                                        if tok == self._token:
                                            self.frame_ready.emit(tok, img, extra)
                    elif ext in AUDIO_EXTS:
                        dur_s, _ = probe_media_info(path)
                        extra = f"TIME : {format_duration(dur_s)}" if dur_s > 0 else ""
                        out_jpg = tmp_dir / f"a_{tok}.jpg"
                        if extract_audio_cover(path, out_jpg):
                            img = QImage(str(out_jpg))
                            out_jpg.unlink(missing_ok=True)
                            if not img.isNull():
                                with self._lock:
                                    if tok == self._token:
                                        self.frame_ready.emit(tok, img, extra)
                except Exception:
                    continue

    class CyberExplorerWindow(QMainWindow):
        def __init__(self, initial: Path):
            super().__init__()
            self.setWindowTitle(f"CyberExplorer v{APP_VERSION} // CyberDeckOS Holographic Media & File Explorer")
            self.resize(1280, 760)
            self.c1, self.c2, self.tname = read_theme_palette()
            self._theme_mtime = 0.0
            self._clip_mode = ""
            self._clip_paths: list[Path] = []
            self._selected_file: Path | None = None
            self._inspected_file: Path | None = None
            self._insp_token = 0
            self._video_frames: list[QPixmap] = []
            self._video_frame_idx = 0
            self._active_movie: QMovie | None = None

            self.insp_loader = InspectorPreviewLoader(self)
            self.insp_loader.frame_ready.connect(self._on_inspector_frame)
            self.insp_loader.start()

            root = QWidget()
            self.setCentralWidget(root)
            main_v = QVBoxLayout(root)
            main_v.setContentsMargins(0, 0, 0, 0)
            main_v.setSpacing(0)

            # 1. Animated Holographic Header
            self.header = HudAnimatedHeader(self.c1, self.c2)
            main_v.addWidget(self.header)

            # 2. Tactical Action Toolbar
            tb = QFrame()
            tb.setObjectName("actionBar")
            tbl = QHBoxLayout(tb)
            tbl.setContentsMargins(8, 5, 8, 5)
            tbl.setSpacing(5)

            self.btn_nf = QPushButton("📁 + FOLDER")
            self.btn_nfile = QPushButton("📄 + FILE")
            self.btn_copy = QPushButton("📋 COPY")
            self.btn_cut = QPushButton("✂ CUT")
            self.btn_paste = QPushButton("📥 PASTE")
            self.btn_ren = QPushButton("✏ RENAME")
            self.btn_del = QPushButton("🗑 DELETE")
            self.btn_term = QPushButton(">_ TERMINAL")

            self.btn_zoom_s = QPushButton("S")
            self.btn_zoom_m = QPushButton("M")
            self.btn_zoom_l = QPushButton("L")
            for zb, tip in (
                (self.btn_zoom_s, "Small Live Thumbnails"),
                (self.btn_zoom_m, "Medium Live Thumbnails (Default)"),
                (self.btn_zoom_l, "Large 4K Gallery Thumbnails"),
            ):
                zb.setCheckable(True)
                zb.setFixedWidth(28)
                zb.setToolTip(tip)
            self.btn_zoom_m.setChecked(True)

            self.btn_view = QPushButton("☰ LIST VIEW")
            self.btn_split = QPushButton("◫ SPLIT PANE")
            self.btn_hidden = QPushButton("👁 .HIDDEN")
            self.btn_hidden.setCheckable(True)
            self.btn_split.setCheckable(True)

            for b in (
                self.btn_nf, self.btn_nfile, self.btn_copy, self.btn_cut,
                self.btn_paste, self.btn_ren, self.btn_del, self.btn_term,
            ):
                tbl.addWidget(b)
            tbl.addStretch(1)
            z_lbl = QLabel("THUMB:")
            z_lbl.setStyleSheet("font-size: 9px; color: #7eb6d4; font-weight: 700;")
            tbl.addWidget(z_lbl)
            for zb in (self.btn_zoom_s, self.btn_zoom_m, self.btn_zoom_l):
                tbl.addWidget(zb)
            for b in (self.btn_hidden, self.btn_view, self.btn_split):
                tbl.addWidget(b)
            main_v.addWidget(tb)

            # 3. Main 3-Column HUD Splitter: [Sidebar] | [Primary + Split Pane] | [Live Inspector]
            self.splitter = QSplitter(Qt.Orientation.Horizontal)
            main_v.addWidget(self.splitter, 1)

            # --- Left Sidebar ---
            side = QFrame()
            side.setObjectName("sidePanel")
            side.setMinimumWidth(195)
            side.setMaximumWidth(255)
            sv = QVBoxLayout(side)
            sv.setContentsMargins(7, 7, 7, 7)
            sv.setSpacing(4)

            s_lbl = QLabel("◈ QUICK ACCESS")
            s_lbl.setObjectName("secHdr")
            sv.addWidget(s_lbl)

            self.places_list = QListWidget()
            self.places_list.setObjectName("placesList")
            self.places_list.itemClicked.connect(self._on_place_clicked)
            sv.addWidget(self.places_list, 1)

            d_lbl = QLabel("◈ STORAGE TELEMETRY")
            d_lbl.setObjectName("secHdr")
            sv.addWidget(d_lbl)
            self.disk_bar = QProgressBar()
            self.disk_bar.setFormat("DISK %p%")
            sv.addWidget(self.disk_bar)
            self.disk_txt = QLabel("Calculating storage...")
            self.disk_txt.setStyleSheet("font-size: 9.5px; color: #9dd9f0;")
            sv.addWidget(self.disk_txt)
            self.splitter.addWidget(side)

            # --- Center Panes Splitter ---
            self.panes_split = QSplitter(Qt.Orientation.Horizontal)
            self.pane_left = ExplorerPane(initial, self.c1, self.c2)
            bg_dir = Path("/usr/share/backgrounds/cyberdeckos")
            self.pane_right = ExplorerPane(bg_dir if bg_dir.exists() else Path.home(), self.c1, self.c2)
            self.pane_right.hide()
            self.active_pane = self.pane_left

            for pane in (self.pane_left, self.pane_right):
                pane.path_changed.connect(lambda p, pn=pane: self._on_pane_nav(pn, p))
                pane.selection_changed.connect(lambda p, pn=pane: self._on_pane_sel(pn, p))
                pane.hover_changed.connect(lambda p, pn=pane: self._on_pane_hover(pn, p))
                pane.request_open_terminal.connect(self._open_terminal_at)
                pane.request_set_wallpaper.connect(self._apply_wallpaper)
                pane.request_clipboard.connect(self._handle_clipboard)
                pane.request_status.connect(self._set_status)

            self.panes_split.addWidget(self.pane_left)
            self.panes_split.addWidget(self.pane_right)
            self.splitter.addWidget(self.panes_split)

            # --- Right Live Holographic Inspector & Preview Pane ---
            insp = QFrame()
            insp.setObjectName("inspectorPanel")
            insp.setMinimumWidth(265)
            insp.setMaximumWidth(390)
            iv = QVBoxLayout(insp)
            iv.setContentsMargins(8, 8, 8, 8)
            iv.setSpacing(6)

            ilbl = QLabel("◈ LIVE HUD INSPECTOR (HOVER / CLICK)")
            ilbl.setObjectName("secHdr")
            iv.addWidget(ilbl)

            self.prev_img = QLabel("Hover or click any image,\nvideo, audio or code file\nfor instant live preview")
            self.prev_img.setAlignment(Qt.AlignmentFlag.AlignCenter)
            self.prev_img.setFixedHeight(205)
            self.prev_img.setObjectName("previewBox")
            self.prev_img.setWordWrap(True)
            iv.addWidget(self.prev_img)

            self.prev_txt = QPlainTextEdit()
            self.prev_txt.setReadOnly(True)
            self.prev_txt.setObjectName("codePreview")
            self.prev_txt.hide()
            iv.addWidget(self.prev_txt, 1)

            self.meta_lbl = QLabel("Live thumbnails active for all images & videos")
            self.meta_lbl.setWordWrap(True)
            self.meta_lbl.setStyleSheet("font-size: 10px; color: #cdefff;")
            iv.addWidget(self.meta_lbl)

            btn_row1 = QHBoxLayout()
            self.btn_insp_open = QPushButton("▶ OPEN / PLAY")
            self.btn_insp_wp = QPushButton("★ SET WALLPAPER")
            self.btn_insp_wp.hide()
            btn_row1.addWidget(self.btn_insp_open)
            btn_row1.addWidget(self.btn_insp_wp)
            iv.addLayout(btn_row1)

            btn_row2 = QHBoxLayout()
            self.btn_insp_sha = QPushButton("# SHA-256")
            self.btn_insp_cp = QPushButton("📋 COPY PATH")
            btn_row2.addWidget(self.btn_insp_sha)
            btn_row2.addWidget(self.btn_insp_cp)
            iv.addLayout(btn_row2)

            self.sha_out = QLineEdit()
            self.sha_out.setReadOnly(True)
            self.sha_out.setPlaceholderText("SHA-256 cryptographic digest...")
            self.sha_out.hide()
            iv.addWidget(self.sha_out)
            iv.addStretch(1)
            self.splitter.addWidget(insp)
            self.splitter.setSizes([205, 765, 310])

            # 4. Bottom HUD Telemetry Status Bar
            self.status_lbl = QLabel("CyberExplorer v1.2.0 READY — Live Image & Video Thumbnails Enabled")
            self.status_lbl.setObjectName("statusBar")
            self.status_lbl.setFixedHeight(24)
            main_v.addWidget(self.status_lbl)

            # Connect Toolbar Actions
            self.btn_nf.clicked.connect(lambda: self.active_pane.create_folder())
            self.btn_nfile.clicked.connect(lambda: self.active_pane.create_file())
            self.btn_copy.clicked.connect(lambda: self._handle_clipboard("copy", self.active_pane.selected_paths()))
            self.btn_cut.clicked.connect(lambda: self._handle_clipboard("cut", self.active_pane.selected_paths()))
            self.btn_paste.clicked.connect(lambda: self._handle_clipboard("paste", [self.active_pane.current_dir]))
            self.btn_ren.clicked.connect(lambda: self.active_pane.rename_selected())
            self.btn_del.clicked.connect(lambda: self.active_pane.delete_selected())
            self.btn_term.clicked.connect(lambda: self._open_terminal_at(self.active_pane.current_dir))
            self.btn_zoom_s.clicked.connect(lambda: self._set_zoom("S"))
            self.btn_zoom_m.clicked.connect(lambda: self._set_zoom("M"))
            self.btn_zoom_l.clicked.connect(lambda: self._set_zoom("L"))
            self.btn_view.clicked.connect(self._toggle_view_mode)
            self.btn_split.toggled.connect(self._toggle_split)
            self.btn_hidden.toggled.connect(self._toggle_hidden)

            self.btn_insp_open.clicked.connect(lambda: self._inspected_file and self.active_pane.open_path(self._inspected_file))
            self.btn_insp_wp.clicked.connect(lambda: self._inspected_file and self._apply_wallpaper(self._inspected_file))
            self.btn_insp_sha.clicked.connect(self._compute_sha256)
            self.btn_insp_cp.clicked.connect(self._copy_selected_path)

            # Keyboard Shortcuts
            QShortcut(QKeySequence("F5"), self, activated=lambda: self.active_pane.refresh())
            QShortcut(QKeySequence("F2"), self, activated=lambda: self.active_pane.rename_selected())
            QShortcut(QKeySequence("F4"), self, activated=lambda: self._open_terminal_at(self.active_pane.current_dir))
            QShortcut(QKeySequence("Delete"), self, activated=lambda: self.active_pane.delete_selected())
            QShortcut(QKeySequence("Ctrl+C"), self, activated=lambda: self._handle_clipboard("copy", self.active_pane.selected_paths()))
            QShortcut(QKeySequence("Ctrl+X"), self, activated=lambda: self._handle_clipboard("cut", self.active_pane.selected_paths()))
            QShortcut(QKeySequence("Ctrl+V"), self, activated=lambda: self._handle_clipboard("paste", [self.active_pane.current_dir]))
            QShortcut(QKeySequence("Ctrl+H"), self, activated=lambda: self.btn_hidden.toggle())

            self._populate_places()
            self._update_disk_stats()
            self._apply_style()

            self.t_anim = QTimer(self)
            self.t_anim.timeout.connect(self.header.step_anim)
            self.t_anim.start(45)

            self.t_theme = QTimer(self)
            self.t_theme.timeout.connect(self._check_theme_sync)
            self.t_theme.start(2500)

            self.t_vid_scrub = QTimer(self)
            self.t_vid_scrub.timeout.connect(self._cycle_video_frame)
            self.t_vid_scrub.start(1350)

        def closeEvent(self, event):
            try:
                self.pane_left.shutdown()
                self.pane_right.shutdown()
                self.insp_loader.stop_worker()
            except Exception:
                pass
            super().closeEvent(event)

        def _populate_places(self):
            self.places_list.clear()
            home = Path.home()
            places = [
                ("🏠 Home", home),
                ("🖥 Desktop", home / "Desktop"),
                ("⬇ Downloads", home / "Downloads"),
                ("🖼 Pictures", home / "Pictures"),
                ("🎬 Videos", home / "Videos"),
                ("🎵 Music", home / "Music"),
                ("📄 Documents", home / "Documents"),
                ("🖼 4K Wallpapers", Path("/usr/share/backgrounds/cyberdeckos")),
                ("✨ Live Wallpapers", Path("/usr/share/plasma/wallpapers")),
                ("⚡ CyberDeck Apps", Path("/opt/cyberdeck")),
                ("🔐 Security Seals", Path("/etc/cyberdeck")),
                ("💿 File System (/)", Path("/")),
            ] + detect_mounts()
            for label, path in places:
                if path.exists():
                    it = QListWidgetItem(label)
                    it.setData(Qt.ItemDataRole.UserRole, str(path))
                    self.places_list.addItem(it)

        def _update_disk_stats(self):
            try:
                du = shutil.disk_usage(str(self.active_pane.current_dir))
                pct = int((du.used / max(1, du.total)) * 100)
                self.disk_bar.setValue(pct)
                self.disk_txt.setText(f"Free: {human_size(du.free)} / {human_size(du.total)}")
            except Exception:
                self.disk_txt.setText("Storage Ready")

        def _on_place_clicked(self, item: QListWidgetItem):
            target = item.data(Qt.ItemDataRole.UserRole)
            if target:
                self.active_pane.navigate(Path(target))

        def _on_pane_nav(self, pane: ExplorerPane, path: Path):
            self.active_pane = pane
            self.header.trigger_transition()
            self.header.status_right = str(path)[-38:]
            self._update_disk_stats()

        def _on_pane_sel(self, pane: ExplorerPane, path: Path | None):
            self.active_pane = pane
            self._selected_file = path
            self._inspect_path(path)

        def _on_pane_hover(self, pane: ExplorerPane, path: Path | None):
            # Live instant hover preview when nothing is explicitly clicked/locked
            if self._selected_file is not None:
                return
            if path is not None and path != self._inspected_file:
                self.active_pane = pane
                self._inspect_path(path)

        def _stop_active_movie(self):
            if self._active_movie is not None:
                try:
                    self._active_movie.stop()
                except Exception:
                    pass
                self._active_movie = None
            self._video_frames.clear()
            self._video_frame_idx = 0

        def _cycle_video_frame(self):
            if len(self._video_frames) > 1 and self.prev_img.isVisible():
                self._video_frame_idx = (self._video_frame_idx + 1) % len(self._video_frames)
                self.prev_img.setPixmap(self._video_frames[self._video_frame_idx])

        def _on_inspector_frame(self, tok: int, img: QImage, extra_meta: str):
            if tok != self._insp_token or img.isNull():
                return
            pm = QPixmap.fromImage(img).scaled(
                max(220, self.prev_img.width() - 12),
                max(160, self.prev_img.height() - 12),
                Qt.AspectRatioMode.KeepAspectRatio,
                Qt.TransformationMode.SmoothTransformation,
            )
            if not self._video_frames:
                self.prev_img.setText("")
                self.prev_img.setPixmap(pm)
            self._video_frames.append(pm)
            if extra_meta and extra_meta not in self.meta_lbl.text():
                self.meta_lbl.setText(self.meta_lbl.text() + "\n" + extra_meta)

        def _inspect_path(self, path: Path | None):
            self._inspected_file = path
            self._stop_active_movie()
            self.sha_out.hide()
            self.sha_out.clear()
            self.prev_txt.hide()
            self.prev_img.show()
            self.btn_insp_wp.hide()

            if path is None or not path.exists():
                self.prev_img.setPixmap(QPixmap())
                self.prev_img.setText("Hover or click any image,\nvideo, audio or code file\nfor instant live preview")
                self.meta_lbl.setText("No selection")
                return

            try:
                st = path.lstat()
                owner = pwd.getpwuid(st.st_uid).pw_name if (pwd and hasattr(pwd, "getpwuid")) else str(st.st_uid)
                mtime = datetime.fromtimestamp(st.st_mtime).strftime("%Y-%m-%d %H:%M:%S")
                octal = oct(st.st_mode & 0o777)[2:]
                kind = "Directory" if path.is_dir() else (path.suffix.lstrip(".").upper() or "Binary / File")
                self.meta_lbl.setText(
                    f"NAME : {path.name}\n"
                    f"TYPE : {kind}\n"
                    f"SIZE : {'<DIR>' if path.is_dir() else human_size(st.st_size)}\n"
                    f"PERM : {file_mode_str(st)} ({octal})\n"
                    f"OWNER: {owner}\n"
                    f"MOD  : {mtime}"
                )
            except Exception as exc:
                self.meta_lbl.setText(f"NAME: {path.name}\nInfo error: {exc}")

            if path.is_dir():
                try:
                    cnt = sum(1 for _ in path.iterdir())
                    self.prev_img.setPixmap(QPixmap())
                    self.prev_img.setText(f"📁 FOLDER\n{path.name}\n\n{cnt} item(s)")
                except Exception:
                    self.prev_img.setPixmap(QPixmap())
                    self.prev_img.setText(f"📁 FOLDER\n{path.name}")
                return

            ext = path.suffix.lower()
            if ext == ".gif":
                mov = QMovie(str(path))
                if mov.isValid():
                    mov.setScaledSize(QSize(260, 180))
                    self.prev_img.setMovie(mov)
                    mov.start()
                    self._active_movie = mov
                    self.btn_insp_wp.show()
                    return

            if ext in IMAGE_EXTS:
                self.btn_insp_wp.show()
                self.prev_img.setText("Rendering live image preview...")
                self._insp_token = self.insp_loader.request(path)
                return

            if ext in VIDEO_EXTS:
                self.prev_img.setPixmap(QPixmap())
                self.prev_img.setText(f"🎬 Extracting live video frames...\n{path.name}")
                self._insp_token = self.insp_loader.request(path)
                return

            if ext in AUDIO_EXTS:
                self.prev_img.setPixmap(QPixmap())
                self.prev_img.setText(f"🎵 AUDIO MEDIA\n{path.name}\n\nDouble-click to play in MPV")
                self._insp_token = self.insp_loader.request(path)
                return

            if ext in TEXT_EXTS or (path.stat().st_size < 32768 and ext == ""):
                try:
                    raw = path.read_bytes()[:12288]
                    if b"\x00" not in raw:
                        self.prev_img.hide()
                        self.prev_txt.setPlainText(raw.decode("utf-8", errors="replace"))
                        self.prev_txt.show()
                        return
                except Exception:
                    pass

            self.prev_img.setPixmap(QPixmap())
            self.prev_img.setText(f"{entry_glyph(path, False)}\n{path.name}\n\nDouble-click to open")

        def _set_zoom(self, zkey: str):
            self.btn_zoom_s.setChecked(zkey == "S")
            self.btn_zoom_m.setChecked(zkey == "M")
            self.btn_zoom_l.setChecked(zkey == "L")
            self.pane_left.set_zoom(zkey)
            self.pane_right.set_zoom(zkey)
            self._set_status(f"Live thumbnail scale set to {zkey}")

        def _toggle_view_mode(self):
            nxt = "list" if self.pane_left.view_mode == "grid" else "grid"
            self.pane_left.set_view_mode(nxt)
            self.pane_right.set_view_mode(nxt)
            self.btn_view.setText("☰ LIST VIEW" if nxt == "grid" else "⊞ GRID VIEW")
            self.header.trigger_transition()

        def _toggle_split(self, enabled: bool):
            self.pane_right.setVisible(enabled)
            if not enabled:
                self.active_pane = self.pane_left
            self.header.trigger_transition()

        def _toggle_hidden(self, enabled: bool):
            self.pane_left.set_show_hidden(enabled)
            self.pane_right.set_show_hidden(enabled)

        def _handle_clipboard(self, action: str, paths: list[Path]):
            if action in ("copy", "cut"):
                if not paths:
                    return
                self._clip_mode = action
                self._clip_paths = list(paths)
                self._set_status(f"{action.upper()} queued: {len(paths)} item(s) — press Ctrl+V or PASTE")
            elif action == "paste" and self._clip_paths:
                dest_dir = paths[0] if paths else self.active_pane.current_dir
                ok_cnt = 0
                for src in self._clip_paths:
                    if not src.exists():
                        continue
                    dst = dest_dir / src.name
                    if dst == src and self._clip_mode == "copy":
                        dst = dest_dir / f"{src.stem}_copy{src.suffix}"
                    try:
                        if self._clip_mode == "cut":
                            shutil.move(str(src), str(dst))
                        else:
                            if src.is_dir():
                                shutil.copytree(src, dst, dirs_exist_ok=True)
                            else:
                                shutil.copy2(src, dst)
                        ok_cnt += 1
                    except Exception as exc:
                        QMessageBox.warning(self, "Paste Error", f"{src.name}: {exc}")
                if self._clip_mode == "cut":
                    self._clip_paths = []
                    self._clip_mode = ""
                self.pane_left.refresh()
                if self.pane_right.isVisible():
                    self.pane_right.refresh()
                self._set_status(f"Pasted {ok_cnt} item(s) into {dest_dir}")

        def _open_terminal_at(self, directory: Path):
            if shutil.which("konsole"):
                subprocess.Popen(["konsole", "--workdir", str(directory)], start_new_session=True)
            elif shutil.which("x-terminal-emulator"):
                subprocess.Popen(["x-terminal-emulator"], cwd=str(directory), start_new_session=True)

        def _apply_wallpaper(self, img_path: Path):
            if shutil.which("plasma-apply-wallpaperimage"):
                res = subprocess.run(["plasma-apply-wallpaperimage", str(img_path)], capture_output=True, text=True)
                if res.returncode == 0:
                    self._set_status(f"★ Wallpaper applied live: {img_path.name}")
                    return
            self._set_status(f"Wallpaper ready: {img_path}")

        def _compute_sha256(self):
            p = self._inspected_file or self._selected_file
            if not p or not p.is_file():
                self._set_status("Select or hover a file to verify SHA-256.")
                return
            try:
                h = hashlib.sha256()
                with p.open("rb") as fh:
                    for chunk in iter(lambda: fh.read(65536), b""):
                        h.update(chunk)
                self.sha_out.setText(h.hexdigest())
                self.sha_out.show()
                self._set_status(f"SHA-256 computed for {p.name}")
            except Exception as exc:
                self._set_status(f"Hash error: {exc}")

        def _copy_selected_path(self):
            p = self._inspected_file or self._selected_file or self.active_pane.current_dir
            QApplication.clipboard().setText(str(p))
            self._set_status(f"Copied path: {p}")

        def _set_status(self, msg: str):
            self.status_lbl.setText(f"  ◈ {msg}")

        def _check_theme_sync(self):
            try:
                if not THEME_STATE_PATH.exists():
                    return
                mt = THEME_STATE_PATH.stat().st_mtime
                if mt != self._theme_mtime:
                    self._theme_mtime = mt
                    self.c1, self.c2, self.tname = read_theme_palette()
                    self.header.set_palette(self.c1, self.c2, self.tname)
                    self.pane_left.set_palette(self.c1, self.c2)
                    self.pane_right.set_palette(self.c1, self.c2)
                    self._apply_style()
            except Exception:
                pass

        def _apply_style(self):
            pal = read_theme_full()
            c1, c2 = pal["primary"], pal["secondary"]
            bg, bg2, fg, muted, tbg = pal["bg"], pal["bg2"], pal["font"], pal["muted"], pal["title_bg"]
            self.c1, self.c2 = c1, c2
            self.setStyleSheet(f"""
                QMainWindow, QWidget {{
                    background: {bg};
                    color: {fg};
                    font-family: 'JetBrains Mono', 'Fira Code', monospace;
                    font-size: 10.5px;
                }}
                QFrame#actionBar {{
                    background: {tbg};
                    border-bottom: 1px solid {c1};
                }}
                QFrame#sidePanel, QFrame#inspectorPanel, QFrame#explorerPane {{
                    background: {bg2};
                    border: 1px solid {c1};
                }}
                QLabel#secHdr {{
                    color: {c2};
                    font-weight: 700;
                    font-size: 10px;
                    letter-spacing: 0.8px;
                    padding: 2px 0;
                    border-bottom: 1px solid {c2};
                }}
                QLabel#previewBox {{
                    background: {bg};
                    border: 1px solid {c1};
                    border-radius: 5px;
                    color: {muted};
                    padding: 6px;
                }}
                QLabel#statusBar {{
                    background: {tbg};
                    color: {c1};
                    border-top: 1px solid {c1};
                    font-size: 10px;
                }}
                QPushButton {{
                    background: {bg2};
                    color: {fg};
                    border: 1px solid {c1};
                    border-radius: 4px;
                    padding: 4px 8px;
                    font-weight: 700;
                    font-size: 10px;
                }}
                QPushButton:hover {{
                    background: {tbg};
                    border-color: {c2};
                    color: #ffffff;
                }}
                QPushButton:checked {{
                    background: {tbg};
                    border-color: {c2};
                    color: {c2};
                }}
                QPushButton#crumbBtn {{
                    background: {bg2};
                    border: 1px solid {c1};
                    padding: 1px 7px;
                    font-size: 9.5px;
                    color: {c1};
                }}
                QLineEdit, QPlainTextEdit {{
                    background: {bg};
                    color: {fg};
                    border: 1px solid {c1};
                    border-radius: 4px;
                    padding: 4px 7px;
                    selection-background-color: {c1};
                    selection-color: {bg};
                }}
                QTableWidget, QListWidget {{
                    background: {bg};
                    alternate-background-color: {bg2};
                    color: {fg};
                    border: 1px solid {c1};
                    border-radius: 4px;
                    outline: 0;
                }}
                QListWidget::item {{
                    padding: 4px;
                    border-radius: 6px;
                }}
                QListWidget::item:hover {{
                    background: {bg2};
                    border: 1px solid {c1};
                }}
                QTableWidget::item:selected, QListWidget::item:selected {{
                    background: {tbg};
                    color: {c2};
                    border: 1px solid {c2};
                }}
                QHeaderView::section {{
                    background: {tbg};
                    color: {c1};
                    padding: 4px 6px;
                    border: none;
                    border-bottom: 1px solid {c1};
                    font-weight: 700;
                    font-size: 9.5px;
                }}
                QProgressBar {{
                    background: {bg2};
                    border: 1px solid {c1};
                    border-radius: 3px;
                    text-align: center;
                    color: {fg};
                    height: 14px;
                    font-size: 9px;
                }}
                QProgressBar::chunk {{
                    background: {c2};
                }}
                QMenu {{
                    background: {tbg};
                    color: {fg};
                    border: 1px solid {c1};
                }}
                QMenu::item:selected {{
                    background: {bg2};
                    color: {c2};
                }}
            """)

    app = QApplication(sys.argv)
    app.setApplicationName("cyberdeck-explorer")
    app.setDesktopFileName("cyberdeck-explorer")
    from PyQt6.QtGui import QIcon
    for _ic in ("/usr/share/pixmaps/cyberdeckos-logo.png", "/usr/share/pixmaps/cyberdeckos-logo.svg"):
        if os.path.isfile(_ic):
            app.setWindowIcon(QIcon(_ic))
            break
    initial = Path(start_dir).expanduser() if start_dir else Path.home()
    if initial.is_file():
        initial = initial.parent
    win = CyberExplorerWindow(initial)
    if not app.windowIcon().isNull():
        win.setWindowIcon(app.windowIcon())
    win.show()
    return app.exec()


if __name__ == "__main__":
    arg_dir = sys.argv[1] if len(sys.argv) > 1 else None
    sys.exit(run_gui(arg_dir))
