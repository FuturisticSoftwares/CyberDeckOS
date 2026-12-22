#!/usr/bin/env python3
"""
=============================================================================
CyberExplorer v1.0.0 — Futuristic Sci-Fi HUD File & Folder Explorer
Platform   : CyberDeckOS PROFESSIONAL (KDE Plasma 6 / Native PyQt6)
Repository : https://github.com/FuturisticSoftwares/CyberDeckOS
Features   :
  • Animated Holographic Radar Header & Smooth HUD Transition Sweep
  • Live Auto-Sync across ALL 16 CyberDeckOS Themes (~/.config/cyberdeck-theme.conf)
  • Dual Mode Views: Tactical HUD Icon Grid + Detailed Telemetry Table
  • Split-Pane Dual Folder Explorer Mode + Live Search Filter + Hidden Dotfiles
  • Right-Side Holographic Inspector: Image/4K Wallpaper Preview, Code/Text
    Preview, Live SHA-256 Hash Verifier, Permissions, Size & 1-Click Wallpaper Set
  • Full Native File Ops: Open, New Folder, New File, Rename, Copy/Cut/Paste,
    Delete, Open Terminal Here, Open in VS Code, Quick Places + USB/Drives
=============================================================================
"""

import hashlib
import os
import pwd
import shutil
import stat
import subprocess
import sys
import time
from datetime import datetime
from pathlib import Path

if sys.platform.startswith("linux") and not os.environ.get("QT_QPA_PLATFORM"):
    disp = os.environ.get("DISPLAY", "")
    if disp and disp.startswith(":"):
        snum = disp[1:].split(".")[0]
        if Path(f"/tmp/.X11-unix/X{snum}").exists():
            os.environ["QT_QPA_PLATFORM"] = "xcb"
    elif os.environ.get("WAYLAND_DISPLAY"):
        os.environ["QT_QPA_PLATFORM"] = "wayland"

APP_VERSION = "1.0.0"
THEME_STATE_PATH = Path.home() / ".config" / "cyberdeck-theme.conf"

IMAGE_EXTS = {".png", ".jpg", ".jpeg", ".webp", ".gif", ".bmp", ".svg", ".ico"}
TEXT_EXTS = {
    ".py", ".sh", ".bash", ".zsh", ".js", ".mjs", ".ts", ".json", ".html",
    ".css", ".md", ".txt", ".conf", ".cfg", ".ini", ".yml", ".yaml", ".toml",
    ".xml", ".qml", ".desktop", ".list", ".colors", ".conkyrc", ".service",
    ".c", ".h", ".cpp", ".rs", ".go", ".java", ".sql", ".csv", ".log",
}
ARCHIVE_EXTS = {".zip", ".tar", ".gz", ".bz2", ".xz", ".7z", ".rar", ".zst", ".deb", ".iso"}
MEDIA_EXTS = {".mp4", ".webm", ".mkv", ".avi", ".mov", ".mp3", ".ogg", ".wav", ".flac", ".m4a"}


def read_theme_palette() -> tuple[str, str, str]:
    c1, c2, name = "#38ecff", "#6aff9c", "cryo-cyan"
    try:
        if THEME_STATE_PATH.exists():
            for ln in THEME_STATE_PATH.read_text(encoding="utf-8", errors="ignore").splitlines():
                if ln.startswith("PRIMARY_HEX="):
                    c1 = ln.split("=", 1)[1].strip() or c1
                elif ln.startswith("SECONDARY_HEX="):
                    c2 = ln.split("=", 1)[1].strip() or c2
                elif ln.startswith("CYBERDECK_THEME="):
                    name = ln.split("=", 1)[1].strip() or name
    except Exception:
        pass
    return c1, c2, name


def human_size(num_bytes: int) -> str:
    val = float(max(0, num_bytes))
    for unit in ("B", "KB", "MB", "GB", "TB"):
        if val < 1024.0 or unit == "TB":
            return f"{val:.0f} {unit}" if unit == "B" else f"{val:.1f} {unit}"
        val /= 1024.0
    return "0 B"


def entry_glyph(p: Path, is_dir: bool) -> str:
    if is_dir:
        return "📁"
    ext = p.suffix.lower()
    if ext in IMAGE_EXTS:
        return "🖼"
    if ext in MEDIA_EXTS:
        return "🎬"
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


def run_gui(start_dir: str | None = None) -> int:
    from PyQt6.QtCore import QRectF, QSize, Qt, QTimer, pyqtSignal
    from PyQt6.QtGui import QAction, QColor, QFont, QKeySequence, QLinearGradient, QPainter, QPen, QPixmap, QShortcut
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

    class HudAnimatedHeader(QWidget):
        """Animated Sci-Fi Scanning Bar & Holographic Telemetry Banner."""
        def __init__(self, c1: str, c2: str):
            super().__init__()
            self.c1 = QColor(c1)
            self.c2 = QColor(c2)
            self.theme_name = "cryo-cyan"
            self._phase = 0.0
            self._sweep = 0.0
            self.status_right = "READY"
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

            # Deep obsidian HUD gradient backdrop
            grad = QLinearGradient(0, 0, w, 0)
            grad.setColorAt(0.0, QColor(4, 12, 24))
            grad.setColorAt(0.5, QColor(7, 22, 38))
            grad.setColorAt(1.0, QColor(4, 12, 24))
            p.fillRect(0, 0, w, h, grad)

            # Animated subtle telemetry grid ticks
            p.setPen(QPen(QColor(self.c1.red(), self.c1.green(), self.c1.blue(), 28), 1))
            for x in range(0, w, 24):
                p.drawLine(x, 0, x, h)

            # Traveling radar scan pulse bar along bottom border
            scan_x = int(self._phase * w)
            p.setPen(QPen(QColor(self.c1.red(), self.c1.green(), self.c1.blue(), 95), 1.2))
            p.drawLine(0, h - 1, w, h - 1)
            pulse = QLinearGradient(scan_x - 120, 0, scan_x + 120, 0)
            pulse.setColorAt(0.0, QColor(self.c1.red(), self.c1.green(), self.c1.blue(), 0))
            pulse.setColorAt(0.5, self.c2)
            pulse.setColorAt(1.0, QColor(self.c1.red(), self.c1.green(), self.c1.blue(), 0))
            p.fillRect(scan_x - 120, h - 3, 240, 3, pulse)

            # Navigation flash sweep transition effect
            if self._sweep > 0.01:
                sw_alpha = int(self._sweep * 62)
                sw_w = int((1.0 - self._sweep) * w)
                p.fillRect(0, 0, sw_w, h, QColor(self.c1.red(), self.c1.green(), self.c1.blue(), sw_alpha))

            # Left Brand & HUD Glyph
            p.setPen(self.c1)
            p.setFont(QFont("JetBrains Mono", 11, QFont.Weight.Bold))
            p.drawText(QRectF(14, 0, 440, h), Qt.AlignmentFlag.AlignVCenter | Qt.AlignmentFlag.AlignLeft,
                       f"◈ CYBEREXPLORER v{APP_VERSION}  //  HOLOGRAPHIC FILE & OS EXPLORER")

            # Right live status telemetry
            p.setPen(self.c2)
            p.setFont(QFont("JetBrains Mono", 9, QFont.Weight.Bold))
            p.drawText(QRectF(w - 430, 0, 416, h), Qt.AlignmentFlag.AlignVCenter | Qt.AlignmentFlag.AlignRight,
                       f"THEME: {self.theme_name.upper()}  •  {self.status_right}")
            p.end()

    class ExplorerPane(QFrame):
        """Single interactive HUD directory pane supporting Grid/Table view, filter & context menu."""
        path_changed = pyqtSignal(Path)
        selection_changed = pyqtSignal(object)  # Path or None
        request_open_terminal = pyqtSignal(Path)
        request_set_wallpaper = pyqtSignal(Path)
        request_clipboard = pyqtSignal(str, list)  # ('copy'|'cut'|'paste', [Path])
        request_status = pyqtSignal(str)

        def __init__(self, initial_dir: Path):
            super().__init__()
            self.setObjectName("explorerPane")
            self.current_dir = initial_dir if initial_dir.exists() else Path.home()
            self.history: list[Path] = [self.current_dir]
            self.hist_idx = 0
            self.show_hidden = False
            self.view_mode = "list"  # "list" | "grid"
            self._entries: list[Path] = []
            self._flash_alpha = 0.0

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
            self.filter_edit.setFixedWidth(155)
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

            # Table View (Detailed Telemetry List)
            self.table = QTableWidget(0, 5)
            self.table.setHorizontalHeaderLabels(["NAME", "SIZE", "TYPE", "PERMISSIONS", "MODIFIED"])
            self.table.verticalHeader().setVisible(False)
            self.table.setSelectionBehavior(QAbstractItemView.SelectionBehavior.SelectRows)
            self.table.setSelectionMode(QAbstractItemView.SelectionMode.ExtendedSelection)
            self.table.setEditTriggers(QAbstractItemView.EditTrigger.NoEditTriggers)
            self.table.setShowGrid(False)
            self.table.setAlternatingRowColors(True)
            hdr = self.table.horizontalHeader()
            hdr.setSectionResizeMode(0, QHeaderView.ResizeMode.Stretch)
            hdr.setSectionResizeMode(1, QHeaderView.ResizeMode.ResizeToContents)
            hdr.setSectionResizeMode(2, QHeaderView.ResizeMode.ResizeToContents)
            hdr.setSectionResizeMode(3, QHeaderView.ResizeMode.ResizeToContents)
            hdr.setSectionResizeMode(4, QHeaderView.ResizeMode.ResizeToContents)
            self.table.itemSelectionChanged.connect(self._emit_selection)
            self.table.cellDoubleClicked.connect(self._on_table_dblclick)
            self.table.setContextMenuPolicy(Qt.ContextMenuPolicy.CustomContextMenu)
            self.table.customContextMenuRequested.connect(self._show_context_menu)
            lay.addWidget(self.table, 1)

            # Grid View (Tactical HUD Icon Cards)
            self.grid = QListWidget()
            self.grid.setViewMode(QListWidget.ViewMode.IconMode)
            self.grid.setResizeMode(QListWidget.ResizeMode.Adjust)
            self.grid.setMovement(QListWidget.Movement.Static)
            self.grid.setSpacing(8)
            self.grid.setGridSize(QSize(112, 78))
            self.grid.setWordWrap(True)
            self.grid.setSelectionMode(QAbstractItemView.SelectionMode.ExtendedSelection)
            self.grid.itemSelectionChanged.connect(self._emit_selection)
            self.grid.itemDoubleClicked.connect(self._on_grid_dblclick)
            self.grid.setContextMenuPolicy(Qt.ContextMenuPolicy.CustomContextMenu)
            self.grid.customContextMenuRequested.connect(self._show_context_menu)
            self.grid.hide()
            lay.addWidget(self.grid, 1)

            # Signals
            self.btn_back.clicked.connect(self.go_back)
            self.btn_fwd.clicked.connect(self.go_forward)
            self.btn_up.clicked.connect(self.go_up)
            self.btn_home.clicked.connect(lambda: self.navigate(Path.home()))
            self.btn_ref.clicked.connect(self.refresh)

            self.navigate(self.current_dir, record=False)

        def set_view_mode(self, mode: str):
            self.view_mode = "grid" if mode == "grid" else "list"
            self.table.setVisible(self.view_mode == "list")
            self.grid.setVisible(self.view_mode == "grid")
            self._render_entries()

        def set_show_hidden(self, show: bool):
            self.show_hidden = bool(show)
            self.refresh()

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
            if self.view_mode == "list":
                self.table.setRowCount(len(items))
                for row, p in enumerate(items):
                    is_dir = p.is_dir()
                    try:
                        st = p.lstat()
                        sz = "<DIR>" if is_dir else human_size(st.st_size)
                        mode = file_mode_str(st)
                        mtime = datetime.fromtimestamp(st.st_mtime).strftime("%Y-%m-%d %H:%M")
                    except Exception:
                        sz, mode, mtime = "--", "----------", "--"
                    ftype = "Folder" if is_dir else ((p.suffix.lstrip(".").upper() + " File") if p.suffix else "File")
                    name_it = QTableWidgetItem(f"{entry_glyph(p, is_dir)}  {p.name}")
                    name_it.setData(Qt.ItemDataRole.UserRole, str(p))
                    if is_dir:
                        name_it.setForeground(QColor("#6aff9c"))
                    self.table.setItem(row, 0, name_it)
                    self.table.setItem(row, 1, QTableWidgetItem(sz))
                    self.table.setItem(row, 2, QTableWidgetItem(ftype))
                    self.table.setItem(row, 3, QTableWidgetItem(mode))
                    self.table.setItem(row, 4, QTableWidgetItem(mtime))
            else:
                self.grid.clear()
                for p in items:
                    is_dir = p.is_dir()
                    short = p.name if len(p.name) <= 18 else (p.name[:15] + "...")
                    it = QListWidgetItem(f"{entry_glyph(p, is_dir)}\n{short}")
                    it.setData(Qt.ItemDataRole.UserRole, str(p))
                    it.setToolTip(p.name)
                    it.setTextAlignment(Qt.AlignmentFlag.AlignCenter)
                    if is_dir:
                        it.setForeground(QColor("#6aff9c"))
                    self.grid.addItem(it)

            dirs = sum(1 for x in items if x.is_dir())
            files = len(items) - dirs
            self.request_status.emit(f"{len(items)} items ({dirs} folders, {files} files) — {self.current_dir}")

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

        def open_path(self, p: Path):
            if p.is_dir():
                self.navigate(p)
                return
            try:
                if shutil.which("xdg-open"):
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
                a_open = QAction("▶ Open", self)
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

    class CyberExplorerWindow(QMainWindow):
        def __init__(self, initial: Path):
            super().__init__()
            self.setWindowTitle(f"CyberExplorer v{APP_VERSION} // CyberDeckOS Holographic File Explorer")
            self.resize(1240, 740)
            self.c1, self.c2, self.tname = read_theme_palette()
            self._theme_mtime = 0.0
            self._clip_mode = ""
            self._clip_paths: list[Path] = []
            self._selected_file: Path | None = None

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
            self.btn_view = QPushButton("⊞ GRID VIEW")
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
            for b in (self.btn_hidden, self.btn_view, self.btn_split):
                tbl.addWidget(b)
            main_v.addWidget(tb)

            # 3. Main 3-Column HUD Splitter: [Sidebar] | [Primary + Optional Split Pane] | [Inspector]
            self.splitter = QSplitter(Qt.Orientation.Horizontal)
            main_v.addWidget(self.splitter, 1)

            # --- Left Sidebar (Quick Places + Drives + Disk Telemetry) ---
            side = QFrame()
            side.setObjectName("sidePanel")
            side.setMinimumWidth(195)
            side.setMaximumWidth(260)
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
            self.pane_left = ExplorerPane(initial)
            self.pane_right = ExplorerPane(Path("/usr/share/backgrounds/cyberdeckos") if Path("/usr/share/backgrounds/cyberdeckos").exists() else Path.home())
            self.pane_right.hide()
            self.active_pane = self.pane_left

            for pane in (self.pane_left, self.pane_right):
                pane.path_changed.connect(lambda p, pn=pane: self._on_pane_nav(pn, p))
                pane.selection_changed.connect(lambda p, pn=pane: self._on_pane_sel(pn, p))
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
            insp.setMinimumWidth(250)
            insp.setMaximumWidth(360)
            iv = QVBoxLayout(insp)
            iv.setContentsMargins(8, 8, 8, 8)
            iv.setSpacing(6)

            ilbl = QLabel("◈ LIVE HUD INSPECTOR")
            ilbl.setObjectName("secHdr")
            iv.addWidget(ilbl)

            self.prev_img = QLabel("Select any file or wallpaper\nto inspect & preview live")
            self.prev_img.setAlignment(Qt.AlignmentFlag.AlignCenter)
            self.prev_img.setFixedHeight(175)
            self.prev_img.setObjectName("previewBox")
            self.prev_img.setWordWrap(True)
            iv.addWidget(self.prev_img)

            self.prev_txt = QPlainTextEdit()
            self.prev_txt.setReadOnly(True)
            self.prev_txt.setObjectName("codePreview")
            self.prev_txt.hide()
            iv.addWidget(self.prev_txt, 1)

            self.meta_lbl = QLabel("No selection")
            self.meta_lbl.setWordWrap(True)
            self.meta_lbl.setStyleSheet("font-size: 10px; color: #cdefff;")
            iv.addWidget(self.meta_lbl)

            btn_row1 = QHBoxLayout()
            self.btn_insp_open = QPushButton("▶ OPEN")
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
            self.splitter.setSizes([210, 740, 290])

            # 4. Bottom HUD Telemetry Status Bar
            self.status_lbl = QLabel("CyberExplorer READY")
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
            self.btn_view.clicked.connect(self._toggle_view_mode)
            self.btn_split.toggled.connect(self._toggle_split)
            self.btn_hidden.toggled.connect(self._toggle_hidden)

            self.btn_insp_open.clicked.connect(lambda: self._selected_file and self.active_pane.open_path(self._selected_file))
            self.btn_insp_wp.clicked.connect(lambda: self._selected_file and self._apply_wallpaper(self._selected_file))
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

        def _populate_places(self):
            self.places_list.clear()
            home = Path.home()
            places = [
                ("🏠 Home", home),
                ("🖥 Desktop", home / "Desktop"),
                ("⬇ Downloads", home / "Downloads"),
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
            self.sha_out.hide()
            self.sha_out.clear()
            self.prev_txt.hide()
            self.prev_img.show()
            self.btn_insp_wp.hide()

            if path is None or not path.exists():
                self.prev_img.setPixmap(QPixmap())
                self.prev_img.setText("Select any file or wallpaper\nto inspect & preview live")
                self.meta_lbl.setText("No selection")
                return

            try:
                st = path.lstat()
                owner = pwd.getpwuid(st.st_uid).pw_name if hasattr(pwd, "getpwuid") else str(st.st_uid)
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
            if ext in IMAGE_EXTS:
                pm = QPixmap(str(path))
                if not pm.isNull():
                    self.prev_img.setPixmap(pm.scaled(260, 168, Qt.AspectRatioMode.KeepAspectRatio, Qt.TransformationMode.SmoothTransformation))
                    self.btn_insp_wp.show()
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

        def _toggle_view_mode(self):
            nxt = "grid" if self.pane_left.view_mode == "list" else "list"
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
            p = self._selected_file
            if not p or not p.is_file():
                self._set_status("Select a file to verify SHA-256.")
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
            p = self._selected_file or self.active_pane.current_dir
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
                    self._apply_style()
            except Exception:
                pass

        def _apply_style(self):
            c1, c2 = self.c1, self.c2
            self.setStyleSheet(f"""
                QMainWindow, QWidget {{
                    background: #030914;
                    color: #dff6ff;
                    font-family: 'JetBrains Mono', 'Fira Code', monospace;
                    font-size: 10.5px;
                }}
                QFrame#actionBar {{
                    background: #051122;
                    border-bottom: 1px solid {c1};
                }}
                QFrame#sidePanel, QFrame#inspectorPanel, QFrame#explorerPane {{
                    background: #040d1a;
                    border: 1px solid rgba(56, 236, 255, 0.25);
                }}
                QLabel#secHdr {{
                    color: {c2};
                    font-weight: 700;
                    font-size: 10px;
                    letter-spacing: 0.8px;
                    padding: 2px 0;
                    border-bottom: 1px solid rgba(106, 255, 156, 0.28);
                }}
                QLabel#previewBox {{
                    background: #02060e;
                    border: 1px solid rgba(56, 236, 255, 0.35);
                    border-radius: 5px;
                    color: #7eb6d4;
                    padding: 6px;
                }}
                QLabel#statusBar {{
                    background: #040e1c;
                    color: {c1};
                    border-top: 1px solid {c1};
                    font-size: 10px;
                }}
                QPushButton {{
                    background: #07192d;
                    color: #dff6ff;
                    border: 1px solid {c1};
                    border-radius: 4px;
                    padding: 4px 8px;
                    font-weight: 700;
                    font-size: 10px;
                }}
                QPushButton:hover {{
                    background: #0e2c4a;
                    border-color: {c2};
                    color: #ffffff;
                }}
                QPushButton:checked {{
                    background: rgba(56, 236, 255, 0.22);
                    border-color: {c2};
                    color: {c2};
                }}
                QPushButton#crumbBtn {{
                    background: rgba(8, 24, 42, 0.85);
                    border: 1px solid rgba(56, 236, 255, 0.35);
                    padding: 1px 7px;
                    font-size: 9.5px;
                    color: {c1};
                }}
                QLineEdit, QPlainTextEdit {{
                    background: #020711;
                    color: #e6fbff;
                    border: 1px solid rgba(56, 236, 255, 0.45);
                    border-radius: 4px;
                    padding: 4px 7px;
                    selection-background-color: {c1};
                    selection-color: #020711;
                }}
                QTableWidget, QListWidget {{
                    background: #020711;
                    alternate-background-color: #040f1e;
                    color: #dff6ff;
                    border: 1px solid rgba(56, 236, 255, 0.22);
                    border-radius: 4px;
                    outline: 0;
                }}
                QTableWidget::item:selected, QListWidget::item:selected {{
                    background: rgba(56, 236, 255, 0.24);
                    color: #ffffff;
                    border: 1px solid {c2};
                }}
                QHeaderView::section {{
                    background: #061629;
                    color: {c1};
                    padding: 4px 6px;
                    border: none;
                    border-bottom: 1px solid {c1};
                    font-weight: 700;
                    font-size: 9.5px;
                }}
                QProgressBar {{
                    background: #061628;
                    border: 1px solid {c1};
                    border-radius: 3px;
                    text-align: center;
                    color: #ffffff;
                    height: 14px;
                    font-size: 9px;
                }}
                QProgressBar::chunk {{
                    background: {c2};
                }}
                QMenu {{
                    background: #051224;
                    color: #dff6ff;
                    border: 1px solid {c1};
                }}
                QMenu::item:selected {{
                    background: rgba(56, 236, 255, 0.25);
                    color: #ffffff;
                }}
            """)

    app = QApplication(sys.argv)
    app.setApplicationName("cyberdeck-explorer")
    app.setDesktopFileName("cyberdeck-explorer")
    initial = Path(start_dir).expanduser() if start_dir else Path.home()
    if initial.is_file():
        initial = initial.parent
    win = CyberExplorerWindow(initial)
    win.show()
    return app.exec()


if __name__ == "__main__":
    arg_dir = sys.argv[1] if len(sys.argv) > 1 else None
    sys.exit(run_gui(arg_dir))
