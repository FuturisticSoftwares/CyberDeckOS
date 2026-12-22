#!/usr/bin/env python3
"""
=============================================================================
CyberDeckOS — Standalone International WebRadio Stream HUD App v2.3.0
Powered by PinoyUnknown / WebRadio-Extension (250 Countries) + Native MPV Audio
Features:
  • Completely separated standalone Desktop & Utilities app (NOT inside CyberBrowser)
  • Native MPV / FFmpeg Audio Engine (decodes 100% of world radio codecs:
    MP3, AAC, AAC+, HE-AAC, OGG, Opus, FLAC, HLS, Icecast, Shoutcast!)
    — bypasses Debian Qt6 WebEngine's lack of proprietary AAC/MP3 codecs!
  • Embedded 127.0.0.1 HTTP loopback server serving player.html + auto-injected
    /cyberdeck-mpv-bridge.js wiring window.WebRadioNative directly to MPV IPC
  • Built-in 🔊 TEST SOUND button (auto-unmutes PipeWire/ALSA + plays crisp chime)
  • Holographic Lower-Third Collapsible/Expandable Bar + Full 250-Country Tuner
=============================================================================
"""

import http.server
import json
import math
import os
import shutil
import socket
import socketserver
import struct
import subprocess
import sys
import threading
import time
import urllib.parse
import wave
from pathlib import Path

if sys.platform.startswith("linux") and not os.environ.get("QT_QPA_PLATFORM"):
    if os.environ.get("DISPLAY"):
        os.environ["QT_QPA_PLATFORM"] = "xcb"

APP_VERSION = "2.3.0"


def resolve_extension_dir() -> Path | None:
    here = Path(__file__).resolve().parent
    candidates = [
        Path("/opt/cyberdeck/extensions/webradio"),
        here.parent / "webradio-extension",
        here.parent.parent / "apps" / "webradio-extension",
    ]
    for p in candidates:
        if (p / "player.html").exists():
            return p
    return None


def ensure_test_chime_wav() -> Path:
    wav_path = Path(f"/tmp/cyberdeck-radio-chime-{os.getuid() if hasattr(os, 'getuid') else 0}.wav")
    if wav_path.exists() and wav_path.stat().st_size > 1000:
        return wav_path
    sr = 44100
    dur = 0.55
    n = int(sr * dur)
    frames = bytearray()
    for i in range(n):
        t = i / sr
        env = min(1.0, t / 0.02) * max(0.0, 1.0 - (t / dur) ** 1.4)
        freq = 523.25 if t < 0.22 else 783.99
        sample = 0.42 * env * (math.sin(2 * math.pi * freq * t) + 0.35 * math.sin(2 * math.pi * (freq * 1.5) * t))
        val = max(-32767, min(32767, int(sample * 32767)))
        frames.extend(struct.pack("<hh", val, val))
    with wave.open(str(wav_path), "wb") as wf:
        wf.setnchannels(2)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        wf.writeframes(bytes(frames))
    return wav_path


class NativeMpvRadioEngine:
    def __init__(self):
        self.lock = threading.Lock()
        self.proc: subprocess.Popen | None = None
        self.ipc_sock = f"/tmp/cyberdeck-webradio-mpv-{os.getpid()}.sock"
        self.state = {
            "station": None,
            "isPlaying": False,
            "isBuffering": False,
            "status": "READY · MPV NATIVE AUDIO",
            "playingSinceMs": 0,
            "volume": 0.85,
            "muted": False,
            "backend": "mpv-native",
        }
        self._stop_mon = False

    def _wake_system_audio(self):
        if sys.platform.startswith("linux") and Path("/usr/local/bin/cyberdeck-audio-init").exists():
            try:
                subprocess.run(["/usr/local/bin/cyberdeck-audio-init", "--quick"], timeout=4, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            except Exception:
                pass

    def _send_ipc(self, cmd_list: list) -> bool:
        if not sys.platform.startswith("linux") or not Path(self.ipc_sock).exists():
            return False
        try:
            s = socket.socket(socket.AF_UNIX, socket.SOCK_STREAM)
            s.settimeout(0.8)
            s.connect(self.ipc_sock)
            payload = (json.dumps({"command": cmd_list}) + "\n").encode("utf-8")
            s.sendall(payload)
            s.close()
            return True
        except Exception:
            return False

    def _kill_proc_unlocked(self):
        if self.proc is not None:
            try:
                self.proc.terminate()
                self.proc.wait(timeout=1.2)
            except Exception:
                try:
                    self.proc.kill()
                except Exception:
                    pass
            self.proc = None
        try:
            if os.path.exists(self.ipc_sock):
                os.unlink(self.ipc_sock)
        except Exception:
            pass

    def play_station(self, st: dict) -> dict:
        url = str((st or {}).get("streamUrl") or (st or {}).get("url") or "").strip()
        if not url.startswith(("http://", "https://")):
            return self.get_state()

        self._wake_system_audio()
        with self.lock:
            self._kill_proc_unlocked()
            self.state["station"] = st
            self.state["isBuffering"] = True
            self.state["isPlaying"] = False
            self.state["playingSinceMs"] = 0
            self.state["status"] = f"TUNING ({st.get('countryCode', 'INT')}) · MPV..."

            vol_pct = 0 if self.state["muted"] else int(round(max(0.0, min(1.0, float(self.state["volume"]))) * 100))
            mpv_bin = shutil.which("mpv")
            ffplay_bin = shutil.which("ffplay")
            cmd = None
            if mpv_bin:
                cmd = [
                    mpv_bin,
                    "--no-video",
                    "--audio-display=no",
                    "--no-terminal",
                    "--cache=yes",
                    "--demuxer-max-bytes=4MiB",
                    f"--volume={vol_pct}",
                    f"--input-ipc-server={self.ipc_sock}",
                    "--user-agent=CyberDeckOS-WebRadio/2.3",
                    url,
                ]
            elif ffplay_bin:
                cmd = [ffplay_bin, "-nodisp", "-loglevel", "quiet", "-volume", str(vol_pct), url]

            if not cmd:
                self.state["isBuffering"] = False
                self.state["status"] = "MPV MISSING · RUN UPDATE"
                return dict(self.state)

            try:
                proc = subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
                self.proc = proc
                threading.Thread(target=self._watch_proc, args=(proc, url), daemon=True).start()
            except Exception as e:
                self.state["isBuffering"] = False
                self.state["status"] = f"AUDIO ERROR: {str(e)[:28]}"
            return dict(self.state)

    def _watch_proc(self, proc: subprocess.Popen, url: str):
        time.sleep(1.1)
        with self.lock:
            if self.proc is proc and proc.poll() is None:
                self.state["isBuffering"] = False
                self.state["isPlaying"] = True
                self.state["playingSinceMs"] = int(time.time() * 1000)
                self.state["status"] = "ON AIR · MPV NATIVE AUDIO"
        proc.wait()
        with self.lock:
            if self.proc is proc:
                self.proc = None
                self.state["isPlaying"] = False
                self.state["isBuffering"] = False
                self.state["playingSinceMs"] = 0
                if self.state["status"].startswith("ON AIR") or self.state["status"].startswith("TUNING"):
                    self.state["status"] = "STREAM ENDED · TAP ▶ TO RETRY"

    def toggle_pause(self) -> dict:
        with self.lock:
            if self.proc is not None and self.proc.poll() is None:
                if self.state["isPlaying"]:
                    if self._send_ipc(["set_property", "pause", True]):
                        self.state["isPlaying"] = False
                        self.state["status"] = "PAUSED"
                    else:
                        self._kill_proc_unlocked()
                        self.state["isPlaying"] = False
                        self.state["status"] = "PAUSED"
                else:
                    if self._send_ipc(["set_property", "pause", False]):
                        self.state["isPlaying"] = True
                        self.state["status"] = "ON AIR · MPV NATIVE AUDIO"
                    elif self.state["station"]:
                        st = dict(self.state["station"])
                        self.lock.release()
                        try:
                            return self.play_station(st)
                        finally:
                            self.lock.acquire()
                return dict(self.state)
            st = dict(self.state["station"]) if self.state["station"] else None
        if st:
            return self.play_station(st)
        return self.get_state()

    def stop(self) -> dict:
        with self.lock:
            self._kill_proc_unlocked()
            self.state["isPlaying"] = False
            self.state["isBuffering"] = False
            self.state["playingSinceMs"] = 0
            self.state["status"] = "STOPPED"
            return dict(self.state)

    def set_volume(self, vol: float) -> dict:
        v = max(0.0, min(1.0, float(vol)))
        with self.lock:
            self.state["volume"] = v
            self.state["muted"] = (v <= 0.001)
            pct = int(round(v * 100))
            self._send_ipc(["set_property", "volume", pct])
            return dict(self.state)

    def play_test_chime(self) -> dict:
        self._wake_system_audio()
        wav = ensure_test_chime_wav()
        for cmd in (
            [shutil.which("mpv") or "", "--no-video", "--really-quiet", "--volume=95", str(wav)],
            [shutil.which("paplay") or "", str(wav)],
            [shutil.which("aplay") or "", "-q", str(wav)],
        ):
            if cmd[0]:
                try:
                    subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
                    break
                except Exception:
                    continue
        return {"ok": True, "chime": str(wav)}

    def get_state(self) -> dict:
        with self.lock:
            if self.proc is not None and self.proc.poll() is not None:
                self.proc = None
                self.state["isPlaying"] = False
                self.state["isBuffering"] = False
            return dict(self.state)

    def shutdown(self):
        with self.lock:
            self._kill_proc_unlocked()


MPV_BRIDGE_JS = r"""
(function () {
  'use strict';
  if (!window.WebRadioNative) window.WebRadioNative = {};

  function postApi(path, body) {
    return fetch(path, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(body || {})
    }).then(function (r) { return r.ok ? r.json() : null; }).then(function (st) {
      if (st && typeof window.onNativeRadioState === 'function') window.onNativeRadioState(st);
      return st;
    }).catch(function () { return null; });
  }

  window.WebRadioNative.isExtension = false;
  window.WebRadioNative.isCyberDeckMpv = true;
  window.WebRadioNative.playStationJson = function (jsonStr) {
    try {
      var st = JSON.parse(jsonStr);
      postApi('/api/audio/play', { station: st });
    } catch (_e) {}
  };
  window.WebRadioNative.togglePlayPause = function () {
    postApi('/api/audio/pause', {});
  };
  window.WebRadioNative.stopPlayback = function () {
    postApi('/api/audio/stop', {});
  };
  window.WebRadioNative.setVolume = function (vol) {
    postApi('/api/audio/volume', { volume: Number(vol) });
  };

  setInterval(function () {
    fetch('/api/audio/state').then(function (r) { return r.ok ? r.json() : null; }).then(function (st) {
      if (st && st.station && typeof window.onNativeRadioState === 'function') {
        window.onNativeRadioState(st);
      }
    }).catch(function () {});
  }, 1100);
})();
"""


class ThreadingHTTPServer(socketserver.ThreadingMixIn, http.server.HTTPServer):
    daemon_threads = True
    allow_reuse_address = True


def start_webradio_server(ext_dir: Path, engine: NativeMpvRadioEngine) -> tuple[ThreadingHTTPServer, int]:
    class RadioHandler(http.server.SimpleHTTPRequestHandler):
        def __init__(self, *args, **kwargs):
            super().__init__(*args, directory=str(ext_dir), **kwargs)

        def log_message(self, _fmt, *_args):
            pass

        def _send_json(self, obj, status=200):
            body = json.dumps(obj).encode("utf-8")
            self.send_response(status)
            self.send_header("Content-Type", "application/json; charset=utf-8")
            self.send_header("Cache-Control", "no-store")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)

        def do_GET(self):
            parsed = urllib.parse.urlparse(self.path)
            if parsed.path == "/cyberdeck-mpv-bridge.js":
                raw = MPV_BRIDGE_JS.encode("utf-8")
                self.send_response(200)
                self.send_header("Content-Type", "application/javascript; charset=utf-8")
                self.send_header("Cache-Control", "no-store")
                self.send_header("Content-Length", str(len(raw)))
                self.end_headers()
                self.wfile.write(raw)
                return
            if parsed.path == "/api/audio/state":
                return self._send_json(engine.get_state())
            if parsed.path in ("/", "/player.html"):
                html = (ext_dir / "player.html").read_text(encoding="utf-8", errors="ignore")
                inject = '<script src="chrome-bridge.js"></script>\n<script src="/cyberdeck-mpv-bridge.js"></script>'
                if 'src="chrome-bridge.js"></script>' in html and "/cyberdeck-mpv-bridge.js" not in html:
                    html = html.replace('<script src="chrome-bridge.js"></script>', inject, 1)
                raw = html.encode("utf-8")
                self.send_response(200)
                self.send_header("Content-Type", "text/html; charset=utf-8")
                self.send_header("Cache-Control", "no-store")
                self.send_header("Content-Length", str(len(raw)))
                self.end_headers()
                self.wfile.write(raw)
                return
            return super().do_GET()

        def do_POST(self):
            parsed = urllib.parse.urlparse(self.path)
            length = int(self.headers.get("Content-Length", "0") or 0)
            body = {}
            if length > 0 and length < 65536:
                try:
                    body = json.loads(self.rfile.read(length).decode("utf-8", "ignore"))
                except Exception:
                    body = {}
            if parsed.path == "/api/audio/play":
                return self._send_json(engine.play_station(body.get("station") or {}))
            if parsed.path == "/api/audio/pause":
                return self._send_json(engine.toggle_pause())
            if parsed.path == "/api/audio/stop":
                return self._send_json(engine.stop())
            if parsed.path == "/api/audio/volume":
                return self._send_json(engine.set_volume(float(body.get("volume", 0.85))))
            if parsed.path == "/api/audio/test":
                return self._send_json(engine.play_test_chime())
            return self._send_json({"error": "not_found"}, status=404)

    httpd = ThreadingHTTPServer(("127.0.0.1", 0), RadioHandler)
    port = httpd.server_address[1]
    threading.Thread(target=httpd.serve_forever, daemon=True).start()
    return httpd, port


def run_app() -> int:
    from PyQt6.QtCore import Qt, QUrl
    from PyQt6.QtGui import QIcon, QPixmap
    from PyQt6.QtWebEngineCore import QWebEngineSettings
    from PyQt6.QtWebEngineWidgets import QWebEngineView
    from PyQt6.QtWidgets import (
        QApplication,
        QFrame,
        QHBoxLayout,
        QLabel,
        QPushButton,
        QVBoxLayout,
        QWidget,
    )

    ICON_SVG = b"""<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64">
      <rect width="64" height="64" rx="12" fill="#040d1a"/>
      <circle cx="32" cy="34" r="18" fill="none" stroke="#38ecff" stroke-width="2.4"/>
      <circle cx="32" cy="34" r="10" fill="none" stroke="#6aff9c" stroke-width="2"/>
      <circle cx="32" cy="34" r="4" fill="#6aff9c"/>
      <path d="M18 14 L32 22 L46 14" fill="none" stroke="#38ecff" stroke-width="2.4" stroke-linecap="round"/>
    </svg>"""

    engine = NativeMpvRadioEngine()
    ext_dir = resolve_extension_dir()
    httpd = None
    port = 0
    if ext_dir:
        httpd, port = start_webradio_server(ext_dir, engine)

    class HolographicWebRadioApp(QWidget):
        COMPACT_W, COMPACT_H = 540, 158
        FULL_W, FULL_H = 540, 628

        def __init__(self):
            super().__init__()
            self._drag = None
            self._compact = False
            self._pinned_top = False

            self.setWindowTitle(f"CyberDeckOS // International WebRadio Stream v{APP_VERSION} (MPV Native Audio)")
            pm = QPixmap()
            pm.loadFromData(ICON_SVG, "SVG")
            self.setWindowIcon(QIcon(pm))
            self.setAttribute(Qt.WidgetAttribute.WA_TranslucentBackground, True)
            self.setWindowFlags(Qt.WindowType.FramelessWindowHint | Qt.WindowType.Window)
            self.resize(self.FULL_W, self.FULL_H)

            outer = QVBoxLayout(self)
            outer.setContentsMargins(5, 5, 5, 5)

            frame = QFrame()
            frame.setObjectName("holoRadio")
            frame.setStyleSheet("""
                QFrame#holoRadio {
                    background: rgba(4, 11, 22, 242);
                    border: 1.5px solid rgba(56, 236, 255, 220);
                    border-radius: 10px;
                }
                QLabel { color: #38ecff; font-family: 'JetBrains Mono', monospace; font-size: 10px; font-weight: 800; }
                QPushButton {
                    background: rgba(8, 26, 46, 210);
                    color: #8ceeff;
                    border: 1px solid rgba(56, 236, 255, 160);
                    border-radius: 4px;
                    font-family: 'JetBrains Mono', monospace;
                    font-size: 9px;
                    font-weight: 700;
                    padding: 2px 7px;
                }
                QPushButton:hover { color: #ffffff; border-color: #6aff9c; background: rgba(14, 48, 76, 240); }
                QPushButton:checked { color: #6aff9c; border-color: #2ef2a4; background: rgba(6, 46, 36, 230); }
            """)
            vl = QVBoxLayout(frame)
            vl.setContentsMargins(8, 6, 8, 8)
            vl.setSpacing(6)

            hdr = QHBoxLayout()
            hdr.setSpacing(4)
            lbl = QLabel("◈ INTL WEBRADIO // MPV NATIVE")
            hdr.addWidget(lbl, 1)

            test_btn = QPushButton("🔊 TEST")
            test_btn.setToolTip("Unmute PipeWire/ALSA Audio & Play Confirmation Chime")
            test_btn.setStyleSheet("color:#6aff9c;border-color:#10b981;")
            test_btn.clicked.connect(lambda: threading.Thread(target=engine.play_test_chime, daemon=True).start())

            self.mode_btn = QPushButton("▾ BAR")
            self.mode_btn.setToolTip("Toggle Compact Lower-Third Bar / Full 250-Country Tuner")
            self.mode_btn.clicked.connect(self._toggle_compact)

            self.pin_btn = QPushButton("PIN")
            self.pin_btn.setCheckable(True)
            self.pin_btn.setToolTip("Keep Holographic WebRadio Always On Top")
            self.pin_btn.clicked.connect(self._toggle_pin)

            dock_btn = QPushButton("↙ DOCK")
            dock_btn.setToolTip("Dock to Lower-Third Bottom-Left")
            dock_btn.clicked.connect(self.dock_lower_third)

            min_btn = QPushButton("—")
            min_btn.setFixedWidth(22)
            min_btn.clicked.connect(self.showMinimized)

            cls_btn = QPushButton("✕")
            cls_btn.setFixedWidth(22)
            cls_btn.setStyleSheet("color:#ff6b8b;border-color:#ff4d6d;")
            cls_btn.clicked.connect(self.close)

            for b in (test_btn, self.mode_btn, self.pin_btn, dock_btn, min_btn, cls_btn):
                hdr.addWidget(b)
            vl.addLayout(hdr)

            self.web = QWebEngineView()
            s = self.web.settings()
            s.setAttribute(QWebEngineSettings.WebAttribute.JavascriptEnabled, True)
            s.setAttribute(QWebEngineSettings.WebAttribute.LocalStorageEnabled, True)
            s.setAttribute(QWebEngineSettings.WebAttribute.LocalContentCanAccessRemoteUrls, True)
            s.setAttribute(QWebEngineSettings.WebAttribute.PlaybackRequiresUserGesture, False)

            if port:
                self.web.setUrl(QUrl(f"http://127.0.0.1:{port}/player.html?mode=sidepanel"))
            else:
                self.web.setUrl(QUrl("https://spoofingbrowser.vercel.app/advance-tracker"))

            vl.addWidget(self.web, 1)
            outer.addWidget(frame)

        def closeEvent(self, event):
            engine.shutdown()
            if httpd:
                threading.Thread(target=httpd.shutdown, daemon=True).start()
            super().closeEvent(event)

        def _toggle_compact(self):
            self._compact = not self._compact
            old_bottom = self.y() + self.height()
            w, h = (self.COMPACT_W, self.COMPACT_H) if self._compact else (self.FULL_W, self.FULL_H)
            self.resize(w, h)
            scr = QApplication.primaryScreen()
            if scr:
                g = scr.availableGeometry()
                ny = max(g.top() + 8, min(old_bottom - h, g.bottom() - h - 12))
                self.move(self.x(), ny)
            self.mode_btn.setText("▴ FULL" if self._compact else "▾ BAR")

        def _toggle_pin(self):
            self._pinned_top = self.pin_btn.isChecked()
            flags = Qt.WindowType.FramelessWindowHint | Qt.WindowType.Window
            if self._pinned_top:
                flags |= Qt.WindowType.WindowStaysOnTopHint
            pos = self.pos()
            self.setWindowFlags(flags)
            self.move(pos)
            self.show()

        def dock_lower_third(self):
            scr = QApplication.primaryScreen()
            if not scr:
                return
            g = scr.availableGeometry()
            self.move(g.left() + 14, g.bottom() - self.height() - 14)

        def mousePressEvent(self, e):
            if e.button() == Qt.MouseButton.LeftButton:
                self._drag = e.globalPosition().toPoint() - self.frameGeometry().topLeft()

        def mouseMoveEvent(self, e):
            if self._drag is not None:
                self.move(e.globalPosition().toPoint() - self._drag)

        def mouseReleaseEvent(self, _e):
            self._drag = None

    app = QApplication(sys.argv)
    app.setApplicationName("cyberdeck-webradio")
    app.setDesktopFileName("cyberdeck-webradio")
    win = HolographicWebRadioApp()
    if "--lower-third" in sys.argv:
        win._toggle_compact()
    win.dock_lower_third()
    win.show()
    rc = app.exec()
    engine.shutdown()
    return rc


if __name__ == "__main__":
    if "--version" in sys.argv:
        print(f"CyberDeckOS-WebRadio v{APP_VERSION} (MPV Native)")
        sys.exit(0)
    sys.exit(run_app())
