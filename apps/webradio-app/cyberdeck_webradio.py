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

APP_VERSION = "2.4.0"

QUICK_SEED_STATIONS = [
    {"name": "Wish 107.5 FM Manila", "country": "Philippines", "countryCode": "PH", "codec": "MP3", "bitrate": 128, "streamUrl": "https://stream.wish1075.com/stream"},
    {"name": "96.3 Easy Rock Manila", "country": "Philippines", "countryCode": "PH", "codec": "MP3", "bitrate": 128, "streamUrl": "https://easyrock.radioca.st/stream"},
    {"name": "SomaFM DEF CON Radio", "country": "United States", "countryCode": "US", "codec": "MP3", "bitrate": 128, "streamUrl": "https://ice2.somafm.com/defcon-128-mp3"},
    {"name": "SomaFM Groove Salad", "country": "United States", "countryCode": "US", "codec": "MP3", "bitrate": 128, "streamUrl": "https://ice2.somafm.com/groovesalad-128-mp3"},
    {"name": "SomaFM Vaporwaves Synth", "country": "United States", "countryCode": "US", "codec": "MP3", "bitrate": 128, "streamUrl": "https://ice2.somafm.com/vaporwaves-128-mp3"},
    {"name": "J-Pop Sakura 17 Tokyo", "country": "Japan", "countryCode": "JP", "codec": "MP3", "bitrate": 128, "streamUrl": "https://igor.torontocast.com:1710/;"},
    {"name": "BBC World Service News", "country": "United Kingdom", "countryCode": "GB", "codec": "MP3", "bitrate": 96, "streamUrl": "https://stream.live.vc.bbcmedia.co.uk/bbc_world_service"},
    {"name": "FIP Radio France", "country": "France", "countryCode": "FR", "codec": "MP3", "bitrate": 128, "streamUrl": "https://icecast.radiofrance.fr/fip-midfi.mp3"},
    {"name": "Radio Swiss Jazz", "country": "Switzerland", "countryCode": "CH", "codec": "MP3", "bitrate": 128, "streamUrl": "https://stream.srg-ssr.ch/m/rsj/mp3_128"},
    {"name": "Nightride FM Synthwave", "country": "United States", "countryCode": "US", "codec": "AAC", "bitrate": 128, "streamUrl": "https://stream.nightride.fm/nightride.m4a"},
]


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
    from PyQt6.QtCore import Qt, QTimer, QUrl
    from PyQt6.QtGui import QIcon, QPixmap
    from PyQt6.QtWebEngineCore import QWebEngineSettings
    from PyQt6.QtWebEngineWidgets import QWebEngineView
    from PyQt6.QtWidgets import (
        QApplication,
        QFrame,
        QHBoxLayout,
        QLabel,
        QPushButton,
        QSlider,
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
        COMPACT_W, COMPACT_H = 680, 114
        FULL_W, FULL_H = 560, 640

        def __init__(self):
            super().__init__()
            self._drag = None
            self._compact = False
            self._pinned_top = False
            self._seed_idx = 0
            self._eq_tick = 0

            self.setWindowTitle(f"CyberDeckOS // International WebRadio Stream v{APP_VERSION} (MPV Native Audio)")
            pm = QPixmap()
            pm.loadFromData(ICON_SVG, "SVG")
            self.setWindowIcon(QIcon(pm))
            self.setAttribute(Qt.WidgetAttribute.WA_TranslucentBackground, True)
            self.setWindowFlags(Qt.WindowType.FramelessWindowHint | Qt.WindowType.Window)
            self.resize(self.FULL_W, self.FULL_H)

            outer = QVBoxLayout(self)
            outer.setContentsMargins(5, 5, 5, 5)

            self.frame = QFrame()
            frame = self.frame
            frame.setObjectName("holoRadio")
            self._base_radio_qss = """
                QFrame#holoRadio {
                    background: qlineargradient(x1:0, y1:0, x2:1, y2:0,
                        stop:0 rgba(2, 10, 22, 246),
                        stop:0.5 rgba(6, 22, 42, 244),
                        stop:1 rgba(2, 10, 22, 246));
                    border: 1.5px solid #38ecff;
                    border-left: 4px solid #6aff9c;
                    border-radius: 10px;
                }
                QLabel { color: #38ecff; font-family: 'JetBrains Mono', monospace; font-size: 10px; font-weight: 800; background: transparent; }
                QLabel#ltTitle { color: #e8fbff; font-size: 12.5px; font-weight: 900; }
                QLabel#ltSub { color: #94c8df; font-size: 9.5px; font-weight: 600; }
                QLabel#ltPill {
                    color: #fde047; border: 1px solid #facc15; background: rgba(250, 204, 21, 36);
                    border-radius: 4px; padding: 1px 6px; font-size: 8.5px; font-weight: 800;
                }
                QLabel#ltEq { color: #6aff9c; font-size: 11px; font-weight: 900; letter-spacing: 1px; }
                QPushButton {
                    background: #08172a;
                    color: #e8fbff;
                    border: 1px solid #38ecff;
                    border-radius: 4px;
                    font-family: 'JetBrains Mono', monospace;
                    font-size: 9.5px;
                    font-weight: 700;
                    padding: 3px 8px;
                }
                QPushButton:hover { color: #ffffff; border-color: #6aff9c; background: #0c2238; }
                QPushButton:checked { color: #6aff9c; border-color: #6aff9c; background: #040b16; }
                QSlider::groove:horizontal { height: 5px; background: #040b16; border-radius: 2px; border: 1px solid #174a66; }
                QSlider::handle:horizontal { width: 12px; margin: -4px 0; border-radius: 6px; background: #38ecff; border: 1px solid #ffffff; }
                QSlider::sub-page:horizontal { background: #6aff9c; border-radius: 2px; }
            """
            self._theme_mt = -1.0
            def _sync_radio_theme():
                tjson = Path.home() / ".config" / "cyberdeck-theme.json"
                if not tjson.exists():
                    frame.setStyleSheet(self._base_radio_qss)
                    return
                try:
                    mt = tjson.stat().st_mtime
                    if mt == self._theme_mt:
                        return
                    self._theme_mt = mt
                    d = json.loads(tjson.read_text(encoding="utf-8", errors="ignore"))
                    q = self._base_radio_qss
                    for old, key in [("#38ecff", "primary"), ("#6aff9c", "secondary"), ("#e8fbff", "font"), ("#94c8df", "muted"), ("#08172a", "bg2"), ("#040b16", "bg"), ("#174a66", "dim"), ("#0c2238", "title_bg")]:
                        if d.get(key):
                            q = q.replace(old, str(d[key]))
                    frame.setStyleSheet(q)
                except Exception:
                    frame.setStyleSheet(self._base_radio_qss)
            _sync_radio_theme()
            self._t_theme = QTimer(self)
            self._t_theme.timeout.connect(_sync_radio_theme)
            self._t_theme.start(2500)
            vl = QVBoxLayout(frame)
            vl.setContentsMargins(10, 6, 10, 8)
            vl.setSpacing(6)

            hdr = QHBoxLayout()
            hdr.setSpacing(5)
            self.hdr_lbl = QLabel("◈ INTL WEBRADIO // MPV NATIVE HUD")
            hdr.addWidget(self.hdr_lbl, 1)

            test_btn = QPushButton("🔊 TEST")
            test_btn.setToolTip("Unmute PipeWire/ALSA Audio & Play Confirmation Chime")
            test_btn.setStyleSheet("color:#6aff9c;border-color:#10b981;")
            test_btn.clicked.connect(lambda: threading.Thread(target=engine.play_test_chime, daemon=True).start())

            self.mode_btn = QPushButton("▾ LOWER-3RD")
            self.mode_btn.setToolTip("Switch between Broadcast Lower-Third HUD Bar & Full 250-Country Tuner")
            self.mode_btn.clicked.connect(self._toggle_compact)

            self.pin_btn = QPushButton("PIN")
            self.pin_btn.setCheckable(True)
            self.pin_btn.setToolTip("Keep Holographic WebRadio Always On Top")
            self.pin_btn.clicked.connect(self._toggle_pin)

            dock_btn = QPushButton("↙ DOCK")
            dock_btn.setToolTip("Dock Flush to Lower-Third Bottom-Left")
            dock_btn.clicked.connect(self.dock_lower_third)

            min_btn = QPushButton("—")
            min_btn.setFixedWidth(24)
            min_btn.clicked.connect(self.showMinimized)

            cls_btn = QPushButton("✕")
            cls_btn.setFixedWidth(24)
            cls_btn.setStyleSheet("color:#ff6b8b;border-color:#ff4d6d;")
            cls_btn.clicked.connect(self.close)

            for b in (test_btn, self.mode_btn, self.pin_btn, dock_btn, min_btn, cls_btn):
                hdr.addWidget(b)
            vl.addLayout(hdr)

            # DEDICATED UNCLIPPED BROADCAST LOWER-THIRD HUD BAR (Shown when Lower-Third Mode is Enabled!)
            self.lt_bar = QFrame()
            self.lt_bar.setObjectName("ltInner")
            self.lt_bar.setStyleSheet("QFrame#ltInner { background: rgba(2, 12, 26, 200); border: 1px solid rgba(56, 236, 255, 110); border-radius: 7px; }")
            lt_row = QHBoxLayout(self.lt_bar)
            lt_row.setContentsMargins(10, 6, 10, 6)
            lt_row.setSpacing(10)

            lt_meta = QVBoxLayout()
            lt_meta.setSpacing(2)
            lt_top = QHBoxLayout()
            lt_top.setSpacing(6)
            self.lt_pill = QLabel("○ STANDBY")
            self.lt_pill.setObjectName("ltPill")
            self.lt_eq = QLabel("▁▂▁▂▁")
            self.lt_eq.setObjectName("ltEq")
            lt_top.addWidget(self.lt_pill)
            lt_top.addWidget(self.lt_eq)
            lt_top.addStretch(1)
            lt_meta.addLayout(lt_top)

            self.lt_title = QLabel(QUICK_SEED_STATIONS[0]["name"])
            self.lt_title.setObjectName("ltTitle")
            self.lt_sub = QLabel("Philippines [PH] · MP3 128k · READY · TAP ▶ PLAY")
            self.lt_sub.setObjectName("ltSub")
            lt_meta.addWidget(self.lt_title)
            lt_meta.addWidget(self.lt_sub)
            lt_row.addLayout(lt_meta, 1)

            lt_ctrls = QHBoxLayout()
            lt_ctrls.setSpacing(4)
            b_prev = QPushButton("⏮")
            b_prev.setToolTip("Previous Station")
            b_prev.setFixedSize(28, 28)
            b_prev.clicked.connect(lambda: self._step_station(-1))

            self.lt_play_btn = QPushButton("▶ PLAY")
            self.lt_play_btn.setToolTip("Play / Pause Live Radio")
            self.lt_play_btn.setFixedHeight(28)
            self.lt_play_btn.setStyleSheet("color:#02130c;background:#2ef2a4;border-color:#6aff9c;font-weight:900;padding:2px 10px;")
            self.lt_play_btn.clicked.connect(self._lt_play_pause)

            b_next = QPushButton("⏭")
            b_next.setToolTip("Next Station")
            b_next.setFixedSize(28, 28)
            b_next.clicked.connect(lambda: self._step_station(1))

            b_stop = QPushButton("⏹")
            b_stop.setToolTip("Stop Stream")
            b_stop.setFixedSize(28, 28)
            b_stop.setStyleSheet("color:#ff8fa3;border-color:#ff4d6d;")
            b_stop.clicked.connect(self._lt_stop)

            self.lt_vol = QSlider(Qt.Orientation.Horizontal)
            self.lt_vol.setRange(0, 100)
            self.lt_vol.setValue(85)
            self.lt_vol.setFixedWidth(74)
            self.lt_vol.setToolTip("Live Stream Volume")
            self.lt_vol.valueChanged.connect(lambda v: threading.Thread(target=engine.set_volume, args=(v / 100.0,), daemon=True).start())

            b_expand = QPushButton("▴ TUNER")
            b_expand.setToolTip("Expand Full 250-Country Radio Directory")
            b_expand.setFixedHeight(28)
            b_expand.clicked.connect(self._toggle_compact)

            for w in (b_prev, self.lt_play_btn, b_next, b_stop, self.lt_vol, b_expand):
                lt_ctrls.addWidget(w)
            lt_row.addLayout(lt_ctrls)
            self.lt_bar.hide()
            vl.addWidget(self.lt_bar)

            # FULL 250-COUNTRY WEB RADIO TUNER VIEW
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

            self._sync_timer = QTimer(self)
            self._sync_timer.timeout.connect(self._sync_lower_third_ui)
            self._sync_timer.start(350)

        def _sync_lower_third_ui(self):
            st = engine.get_state()
            station = st.get("station") or QUICK_SEED_STATIONS[self._seed_idx]
            name = str(station.get("name") or "International Live Radio")[:44]
            country = str(station.get("country") or station.get("countryCode") or "Global")
            cc = str(station.get("countryCode") or station.get("cc") or "INT").upper()
            codec = str(station.get("codec") or "MP3").upper()
            br = int(station.get("bitrate") or 128)
            status_txt = str(st.get("status") or "READY")
            playing = bool(st.get("isPlaying"))
            buffering = bool(st.get("isBuffering"))

            self.lt_title.setText(f"📻 {name}")
            self.lt_sub.setText(f"{country} [{cc}] · {codec} {br}k · {status_txt}")
            if playing:
                self._eq_tick = (self._eq_tick + 1) % 4
                eq_frames = ("▂▆▄█▃", "▅▃█▄▆", "█▄▆▂▅", "▃█▂▅▇")
                self.lt_eq.setText(eq_frames[self._eq_tick])
                self.lt_pill.setText("● ON AIR")
                self.lt_pill.setStyleSheet("color:#6aff9c;border:1px solid #2ef2a4;background:rgba(46,242,164,45);border-radius:4px;padding:1px 6px;font-size:8.5px;font-weight:800;")
                self.lt_play_btn.setText("⏸ PAUSE")
            elif buffering:
                self.lt_eq.setText("▃▃▃▃▃")
                self.lt_pill.setText("◌ TUNING")
                self.lt_pill.setStyleSheet("color:#38ecff;border:1px solid #38ecff;background:rgba(56,236,255,36);border-radius:4px;padding:1px 6px;font-size:8.5px;font-weight:800;")
                self.lt_play_btn.setText("⏸ PAUSE")
            else:
                self.lt_eq.setText("▁▁▁▁▁")
                self.lt_pill.setText("○ STANDBY")
                self.lt_pill.setStyleSheet("color:#fde047;border:1px solid #facc15;background:rgba(250,204,21,36);border-radius:4px;padding:1px 6px;font-size:8.5px;font-weight:800;")
                self.lt_play_btn.setText("▶ PLAY")

        def _lt_play_pause(self):
            st = engine.get_state()
            if st.get("station"):
                threading.Thread(target=engine.toggle_pause, daemon=True).start()
            else:
                threading.Thread(target=engine.play_station, args=(QUICK_SEED_STATIONS[self._seed_idx],), daemon=True).start()

        def _lt_stop(self):
            threading.Thread(target=engine.stop, daemon=True).start()

        def _step_station(self, delta: int):
            self._seed_idx = (self._seed_idx + delta) % len(QUICK_SEED_STATIONS)
            threading.Thread(target=engine.play_station, args=(QUICK_SEED_STATIONS[self._seed_idx],), daemon=True).start()

        def closeEvent(self, event):
            engine.shutdown()
            if httpd:
                threading.Thread(target=httpd.shutdown, daemon=True).start()
            super().closeEvent(event)

        def _toggle_compact(self):
            self._compact = not self._compact
            old_bottom = self.y() + self.height()
            if self._compact:
                self.web.hide()
                self.lt_bar.show()
                self.hdr_lbl.setText("◈ LIVE INTERNATIONAL WEBRADIO // LOWER-THIRD HUD")
                self.mode_btn.setText("▴ FULL TUNER")
                w, h = self.COMPACT_W, self.COMPACT_H
            else:
                self.lt_bar.hide()
                self.web.show()
                self.hdr_lbl.setText("◈ INTL WEBRADIO // MPV NATIVE HUD")
                self.mode_btn.setText("▾ LOWER-3RD")
                w, h = self.FULL_W, self.FULL_H

            self.setMinimumSize(w, h)
            self.setMaximumSize(w if self._compact else 1600, h if self._compact else 1080)
            self.resize(w, h)
            scr = QApplication.primaryScreen()
            if scr:
                g = scr.availableGeometry()
                nx = max(g.left() + 10, min(self.x(), g.right() - w - 10))
                ny = max(g.top() + 8, min(old_bottom - h, g.bottom() - h - 12))
                self.move(nx, ny)
            self._sync_lower_third_ui()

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
    from PyQt6.QtGui import QIcon
    for _ic in ("/usr/share/pixmaps/cyberdeckos-logo.png", "/usr/share/pixmaps/cyberdeckos-logo.svg"):
        if os.path.isfile(_ic):
            app.setWindowIcon(QIcon(_ic))
            break
    win = HolographicWebRadioApp()
    if not app.windowIcon().isNull():
        win.setWindowIcon(app.windowIcon())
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
