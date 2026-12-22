#!/usr/bin/env python3
"""
=============================================================================
CyberDeckOS PROFESSIONAL — Unified Steam, Gaming & AI Holographic Telemetry Engine
Produces 100% valid, atomic JSON feeds under /var/lib/cyberdeckos/*.json for
your existing Holographic HUD UI without modifying a single UI pixel!

All 30 Live JSON Feeds Generated Atomically:
  steam-status.json, steam-performance.json, gamebooster.json, proton-compat.json,
  controller.json, ai-autotuner.json, achievements.json, friends.json, library.json,
  voicehud.json, difficulty.json, carousel.json, screenshots.json,
  recommendations.json, chat.json, download.json, session.json, cloudsync.json,
  ragequit.json, workshop.json, mood.json, saves.json, performance.json,
  modconflicts.json, friendradar.json, genreshift.json, resourcesphere.json,
  eventpulse.json, addictionrisk.json, latency.json

Usage:
  cyberdeck-steam-telemetry --all              # Refresh all fast feeds (+ slow if due)
  cyberdeck-steam-telemetry --all --full       # Refresh ALL 30 feeds including latency/ProtonDB
  cyberdeck-steam-telemetry --module <name>    # Refresh & print one specific feed
=============================================================================
"""

import json
import os
import pwd
import re
import shutil
import struct
import subprocess
import sys
import time
import urllib.request
from datetime import datetime, timezone
from pathlib import Path

OUT_DIR = Path("/var/lib/cyberdeckos")
CACHE_META = OUT_DIR / ".telemetry-cache.json"
LATENCY_SERVERS = ("valve.net", "steamcontent.com", "steamcdn-a.akamaihd.net")


def _detect_user_home() -> Path:
    for env_k in ("SUDO_USER", "USER"):
        u = os.environ.get(env_k)
        if u and u != "root":
            try:
                return Path(pwd.getpwnam(u).pw_dir)
            except KeyError:
                pass
    wh = Path("/home/whitehat")
    if wh.exists():
        return wh
    return Path.home()


USER_HOME = _detect_user_home()
STEAM_ROOT = USER_HOME / ".local" / "share" / "Steam"
STEAM_COMPAT_DIRS = [
    USER_HOME / ".steam" / "root" / "compatibilitytools.d",
    STEAM_ROOT / "compatibilitytools.d",
]


def _utc_now() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def _write_json(filename: str, payload) -> Path:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    target = OUT_DIR / filename
    tmp = OUT_DIR / f".{filename}.tmp"
    text = json.dumps(payload, indent=2, ensure_ascii=False)
    tmp.write_text(text, encoding="utf-8")
    os.chmod(tmp, 0o644)
    os.replace(tmp, target)
    return target


def _read_tail(path: Path, max_bytes: int = 32768) -> str:
    try:
        if not path.is_file():
            return ""
        sz = path.stat().st_size
        with path.open("rb") as fh:
            if sz > max_bytes:
                fh.seek(sz - max_bytes)
            return fh.read().decode("utf-8", errors="ignore")
    except Exception:
        return ""


def _read_cpu_ram_disk() -> dict:
    cpu_pct = 0.0
    ram_total_kb = 0
    ram_avail_kb = 0
    ram_used_pct = 0.0
    disk_pct = 0.0
    try:
        load1 = os.getloadavg()[0]
        cores = max(1, os.cpu_count() or 4)
        cpu_pct = round(min(100.0, (load1 / cores) * 100.0), 1)
    except Exception:
        pass
    try:
        for ln in Path("/proc/meminfo").read_text(encoding="utf-8").splitlines():
            if ln.startswith("MemTotal:"):
                ram_total_kb = int(ln.split()[1])
            elif ln.startswith("MemAvailable:"):
                ram_avail_kb = int(ln.split()[1])
        if ram_total_kb > 0:
            ram_used_pct = round(((ram_total_kb - ram_avail_kb) / ram_total_kb) * 100.0, 1)
    except Exception:
        pass
    try:
        du = shutil.disk_usage("/")
        disk_pct = round((du.used / max(1, du.total)) * 100.0, 1)
    except Exception:
        pass
    return {
        "cpu_pct": cpu_pct,
        "ram_total_kb": ram_total_kb,
        "ram_avail_kb": ram_avail_kb,
        "ram_used_pct": ram_used_pct,
        "disk_usage_pct": disk_pct,
    }


def _read_gpu_load() -> float:
    # NVIDIA nvidia-smi
    if shutil.which("nvidia-smi"):
        try:
            r = subprocess.run(
                ["nvidia-smi", "--query-gpu=utilization.gpu", "--format=csv,noheader,nounits"],
                capture_output=True, text=True, timeout=2,
            )
            if r.returncode == 0 and r.stdout.strip():
                return float(r.stdout.strip().splitlines()[0].strip())
        except Exception:
            pass
    # AMD sysfs gpu_busy_percent
    for p in Path("/sys/class/drm").glob("card*/device/gpu_busy_percent"):
        try:
            return float(p.read_text(encoding="utf-8").strip())
        except Exception:
            pass
    return 0.0


def _detect_vulkan_api() -> str:
    if shutil.which("vulkaninfo"):
        try:
            r = subprocess.run(["vulkaninfo", "--summary"], capture_output=True, text=True, timeout=3)
            m = re.search(r"apiVersion\s*=\s*([0-9.]+)", r.stdout or "")
            if m:
                return m.group(1)
        except Exception:
            pass
    return "1.3"


def _parse_acf_library() -> list[dict]:
    games = []
    steamapps = STEAM_ROOT / "steamapps"
    if not steamapps.is_dir():
        return games
    for acf in sorted(steamapps.glob("appmanifest_*.acf")):
        try:
            raw = acf.read_text(encoding="utf-8", errors="ignore")
            kv = dict(re.findall(r'"([^"]+)"\s+"([^"]*)"', raw))
            appid = kv.get("appid", "").strip()
            name = kv.get("name", "").strip()
            if not appid or not name:
                continue
            installdir = kv.get("installdir", "")
            last_played = int(kv.get("LastPlayed", "0") or 0)
            size_bytes = int(kv.get("SizeOnDisk", "0") or 0)
            icon_p = STEAM_ROOT / "appcache" / "librarycache" / f"{appid}_icon.jpg"
            games.append({
                "appid": appid,
                "name": name,
                "installdir": installdir,
                "size_bytes": size_bytes,
                "last_played": last_played,
                "icon": str(icon_p) if icon_p.exists() else "",
                "launch": f"steam -applaunch {appid}",
            })
        except Exception:
            pass
    return games


def _read_mangohud_metrics() -> tuple[float, float]:
    fps, frametime = 0.0, 0.0
    for candidate in (
        STEAM_ROOT / "logs" / "mangohud.log",
        USER_HOME / "mangohud.log",
    ):
        txt = _read_tail(candidate, 8192)
        if not txt:
            continue
        m_fps = re.findall(r"fps[:=\s]+([0-9]+(?:\.[0-9]+)?)", txt, re.I)
        m_ft = re.findall(r"frametime[:=\s]+([0-9]+(?:\.[0-9]+)?)", txt, re.I)
        if m_fps:
            fps = float(m_fps[-1])
        if m_ft:
            frametime = float(m_ft[-1])
        if fps > 0:
            break
    return fps, frametime


def _jpeg_dimensions(path: Path) -> str:
    try:
        with path.open("rb") as f:
            if f.read(2) != b"\xff\xd8":
                return "unknown"
            while True:
                marker = f.read(2)
                if len(marker) < 2:
                    break
                while marker[0] != 0xFF:
                    marker = marker[1:] + f.read(1)
                if marker[1] in (0xC0, 0xC1, 0xC2):
                    f.read(3)
                    h, w = struct.unpack(">HH", f.read(4))
                    return f"{w}x{h}"
                seg_len = struct.unpack(">H", f.read(2))[0]
                f.seek(seg_len - 2, 1)
    except Exception:
        pass
    return "unknown"


def _detect_controllers() -> dict:
    devices = []
    input_dir = Path("/sys/class/input")
    if input_dir.is_dir():
        for dev in sorted(input_dir.glob("js*")):
            name_f = dev / "device" / "name"
            cname = name_f.read_text(encoding="utf-8", errors="ignore").strip() if name_f.exists() else dev.name
            devices.append({"device": f"/dev/input/{dev.name}", "name": cname})
    cfg_info = {"appid": "", "action_set": "", "last_modified": 0, "mappings": []}
    ud = STEAM_ROOT / "userdata"
    if ud.is_dir():
        for cfg in ud.rglob("controller_config.vdf"):
            try:
                raw = cfg.read_text(encoding="utf-8", errors="ignore")
                kv = dict(re.findall(r'"(app_id|action_set)"\s+"([^"]*)"', raw))
                cfg_info["appid"] = kv.get("app_id", "")
                cfg_info["action_set"] = kv.get("action_set", "")
                cfg_info["last_modified"] = int(cfg.stat().st_mtime)
                cfg_info["mappings"] = re.findall(r'"input"\s+"([^"]*)"', raw)[:32]
                break
            except Exception:
                pass
    return {
        "connected_count": len(devices),
        "controllers": devices,
        "steam_input": cfg_info,
        "updated_utc": _utc_now(),
    }


def _fetch_protondb(appid: str) -> dict:
    base = {"game_id": appid, "proton_rating": "unknown", "confidence": "none", "trending_tier": "", "updated_utc": _utc_now()}
    if not appid or not appid.isdigit():
        return base
    try:
        req = urllib.request.Request(
            f"https://www.protondb.com/api/v1/reports/summaries/{appid}.json",
            headers={"User-Agent": "CyberDeckOS/2.3"},
        )
        with urllib.request.urlopen(req, timeout=4) as r:
            d = json.loads(r.read().decode("utf-8"))
            base["proton_rating"] = str(d.get("tier", "unknown"))
            base["confidence"] = str(d.get("confidence", "low"))
            base["trending_tier"] = str(d.get("trendingTier", ""))
    except Exception:
        pass
    return base


def _probe_latency() -> list[dict]:
    nodes = []
    for host in LATENCY_SERVERS:
        ping_ms = None
        loss_pct = 100.0
        jitter_ms = 0.0
        try:
            r = subprocess.run(["ping", "-c", "2", "-W", "2", host], capture_output=True, text=True, timeout=6)
            out = r.stdout or ""
            m_loss = re.search(r"(\d+(?:\.\d+)?)%\s+packet loss", out)
            if m_loss:
                loss_pct = float(m_loss.group(1))
            m_rtt = re.search(r"min/avg/max/mdev\s*=\s*([0-9.]+)/([0-9.]+)/([0-9.]+)/([0-9.]+)", out)
            if m_rtt:
                ping_ms = round(float(m_rtt.group(2)), 2)
                jitter_ms = round(float(m_rtt.group(4)), 2)
        except Exception:
            pass
        nodes.append({
            "server": host,
            "ping_ms": ping_ms,
            "packet_loss_pct": loss_pct,
            "jitter_ms": jitter_ms,
            "reachable": ping_ms is not None,
            "updated_utc": _utc_now(),
        })
    return nodes


def refresh_all(force_slow: bool = False) -> dict:
    now_ts = time.time()
    cache = {}
    try:
        if CACHE_META.exists():
            cache = json.loads(CACHE_META.read_text(encoding="utf-8"))
    except Exception:
        cache = {}

    run_slow = force_slow or ((now_ts - float(cache.get("last_slow_ts", 0))) >= 60.0)
    hw = _read_cpu_ram_disk()
    gpu_pct = _read_gpu_load()
    fps, frametime = _read_mangohud_metrics()
    games = _parse_acf_library()
    steam_running = subprocess.run(["pgrep", "-x", "steam"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL).returncode == 0
    proton_builds = sorted({d.name for root in STEAM_COMPAT_DIRS if root.is_dir() for d in root.iterdir() if d.is_dir()})

    # Read Steam logs safely
    logs_dir = STEAM_ROOT / "logs"
    steam_log = _read_tail(logs_dir / "steam.log")
    content_log = _read_tail(logs_dir / "content_log.txt")
    cloud_log = _read_tail(logs_dir / "cloud_log.txt")
    voice_log = _read_tail(logs_dir / "voice_log.txt")
    chat_log = _read_tail(logs_dir / "chat_log.txt")
    friends_log = _read_tail(logs_dir / "friends_activity.log")
    gameplay_log = _read_tail(logs_dir / "gameplay.log")
    input_log = _read_tail(logs_dir / "input.log")

    m_app = re.findall(r"AppID[\s:=]+(\d+)", steam_log)
    active_appid = m_app[-1] if m_app else (games[0]["appid"] if games else "")
    active_game = next((g["name"] for g in games if g["appid"] == active_appid), "Idle")
    active_dl_count = len(re.findall(r"Downloading|update started", content_log, re.I))
    is_proton = bool(re.search(r"proton", steam_log, re.I)) or bool(proton_builds)

    # 1. steam-status.json
    steam_status = {
        "steam_running": steam_running,
        "installed_games": len(games),
        "active_downloads": active_dl_count,
        "proton_ge_versions": proton_builds,
        "runtime_ready": (STEAM_ROOT / "config" / "config.vdf").exists(),
        "steam_user_home": str(USER_HOME),
        "updated_utc": _utc_now(),
    }
    _write_json("steam-status.json", steam_status)

    # 2. steam-performance.json & 3. resourcesphere.json
    vk_ver = cache.get("vulkan_api") or _detect_vulkan_api()
    cache["vulkan_api"] = vk_ver
    steam_perf = {
        "fps": fps,
        "frametime_ms": frametime,
        "vulkan_api": vk_ver,
        "cpu_usage_pct": hw["cpu_pct"],
        "gpu_usage_pct": gpu_pct,
        "ram_used_pct": hw["ram_used_pct"],
        "updated_utc": _utc_now(),
    }
    _write_json("steam-performance.json", steam_perf)
    _write_json("resourcesphere.json", {
        "cpu_pct": hw["cpu_pct"],
        "gpu_pct": gpu_pct,
        "ram_available_kb": hw["ram_avail_kb"],
        "ram_used_pct": hw["ram_used_pct"],
        "disk_usage_pct": hw["disk_usage_pct"],
        "updated_utc": _utc_now(),
    })

    # 4. gamebooster.json
    booster_profile = "balanced"
    if hw["cpu_pct"] > 60 or gpu_pct > 70:
        booster_profile = "performance"
    elif is_proton and steam_running:
        booster_profile = "proton-optimized"
    elif vk_ver:
        booster_profile = "vulkan-ready"
    _write_json("gamebooster.json", {
        "game": active_game,
        "appid": active_appid,
        "cpu_load": hw["cpu_pct"],
        "gpu_load": gpu_pct,
        "is_proton": is_proton,
        "vulkan_api": vk_ver,
        "profile_selected": booster_profile,
        "updated_utc": _utc_now(),
    })

    # 5. ai-autotuner.json & 6. difficulty.json & 7. ragequit.json & 8. mood.json & 9. genreshift.json & 10. addictionrisk.json
    playstyle = "competitive" if fps > 100 else ("visual-max" if gpu_pct > 80 else "balanced")
    _write_json("ai-autotuner.json", {
        "fps": fps, "cpu_usage_pct": hw["cpu_pct"], "gpu_usage_pct": gpu_pct,
        "playstyle": playstyle, "profile_applied": playstyle, "updated_utc": _utc_now(),
    })

    inputs_cnt = len(re.findall(r"KeyPress", input_log))
    deaths_cnt = len(re.findall(r"DeathEvent", gameplay_log))
    cam_cnt = len(re.findall(r"CameraMove", gameplay_log))
    ach_cnt = len(re.findall(r"AchievementUnlocked", gameplay_log))
    loops_cnt = len(re.findall(r"RestartLevel", gameplay_log))
    reaction = inputs_cnt // 60
    diff = "high" if (0 < fps < 40) else ("medium" if reaction < 10 else "low")
    _write_json("difficulty.json", {"fps": fps, "reaction_rate": reaction, "predicted_difficulty": diff, "updated_utc": _utc_now()})

    stress = inputs_cnt + deaths_cnt
    rage_prob = "high" if (0 < fps < 30 and stress > 50) else ("medium" if stress > 20 else "low")
    _write_json("ragequit.json", {"fps": fps, "stress_index": stress, "ragequit_probability": rage_prob, "updated_utc": _utc_now()})

    mood = "aggressive" if stress > 40 else ("exploratory" if cam_cnt > 200 else ("focused" if fps > 90 else "relaxed"))
    _write_json("mood.json", {"fps": fps, "inputs": inputs_cnt, "camera_moves": cam_cnt, "stress": stress, "mood": mood, "updated_utc": _utc_now()})

    genre = "RPG" if ach_cnt > 20 else ("Action" if inputs_cnt > 200 else ("Racing" if fps > 100 else "Strategy"))
    _write_json("genreshift.json", {"predicted_genre": genre, "fps": fps, "inputs": inputs_cnt, "achievements": ach_cnt, "updated_utc": _utc_now()})

    hour_now = datetime.now().hour
    late_night = 1 if (hour_now >= 1 and hour_now <= 5) else 0
    risk_score = loops_cnt + (late_night * 10) + (stress // 10)
    risk_level = "high" if risk_score > 50 else ("medium" if risk_score > 20 else "low")
    _write_json("addictionrisk.json", {
        "repeat_loops": loops_cnt, "late_night": bool(late_night), "rage_stress": stress,
        "risk_score": risk_score, "risk_level": risk_level, "updated_utc": _utc_now(),
    })

    # 11. library.json, 12. carousel.json, 13. recommendations.json, 14. session.json, 15. performance.json
    _write_json("library.json", games)
    _write_json("carousel.json", games)

    recs = []
    perf_forecast = []
    best_game, best_score = (games[0]["name"] if games else "None"), 0
    for g in games:
        sc = 50 + (20 if playstyle == "competitive" else 0) + (15 if diff == "low" else 0) + (10 if g["last_played"] > 0 else 0)
        recs.append({"appid": g["appid"], "name": g["name"], "recommendation_score": sc})
        if sc > best_score:
            best_score, best_game = sc, g["name"]
        pred_fps = int(fps) if fps > 0 else 60
        p_score = max(10, min(100, int(pred_fps - gpu_pct / 2 + (5 if diff == "low" else 0))))
        perf_forecast.append({"appid": g["appid"], "name": g["name"], "predicted_fps": pred_fps, "gpu_load": gpu_pct, "performance_score": p_score})
    _write_json("recommendations.json", recs)
    _write_json("performance.json", perf_forecast)
    _write_json("session.json", {
        "recommended_game": best_game, "score": best_score,
        "playstyle": playstyle, "difficulty_preference": diff, "updated_utc": _utc_now(),
    })

    # 16. controller.json
    _write_json("controller.json", _detect_controllers())

    # 17. voicehud.json, 18. chat.json, 19. download.json, 20. cloudsync.json, 21. friends.json, 22. friendradar.json, 23. eventpulse.json
    _write_json("voicehud.json", {
        "speaker": (re.findall(r"Speaking\s+(\S+)", voice_log) or [""])[-1],
        "level": (re.findall(r"Level\s+([0-9.]+)", voice_log) or ["0"])[-1],
        "latency_ms": (re.findall(r"Latency\s+([0-9.]+)", voice_log) or ["0"])[-1],
        "packet_loss": (re.findall(r"PacketLoss\s+([0-9.]+)", voice_log) or ["0"])[-1],
        "updated_utc": _utc_now(),
    })
    _write_json("chat.json", {
        "friend": (re.findall(r"Friend\s+(\S+)", chat_log) or [""])[-1],
        "message": (re.findall(r"Msg:[^\n]*?:(.*)", chat_log) or [""])[-1].strip(),
        "typing": len(re.findall(r"Typing", chat_log)),
        "updated_utc": _utc_now(),
    })
    dl_rate = (re.findall(r"Current download rate:\s*([0-9.]+\s*\w+/s)", content_log, re.I) or ["0 Mbps"])[-1]
    _write_json("download.json", {
        "download_speed": dl_rate, "active_downloads": active_dl_count, "updated_utc": _utc_now(),
    })
    sync_state = (re.findall(r"State\s+(\S+)", cloud_log) or ["idle"])[-1]
    sync_events = len(re.findall(r"Sync", cloud_log, re.I))
    _write_json("cloudsync.json", {
        "appid": active_appid, "status": sync_state, "events": sync_events, "updated_utc": _utc_now(),
    })

    fr_events = []
    for ln in friends_log.splitlines()[-25:]:
        if "Friend" in ln:
            parts = ln.split(":", 2)
            fr_events.append({"timestamp": parts[0].strip(), "friend": parts[1].strip() if len(parts) > 1 else "", "event": parts[2].strip() if len(parts) > 2 else ""})
    _write_json("friendradar.json", fr_events)
    _write_json("friends.json", {"online_events": len(fr_events), "friends": fr_events, "updated_utc": _utc_now()})
    _write_json("eventpulse.json", {
        "achievement_burst": ach_cnt, "active_downloads": active_dl_count,
        "friend_activity": len(fr_events), "cloud_sync_events": sync_events,
        "pulse_intensity": ach_cnt + len(fr_events) + sync_events + (active_dl_count * 5),
        "updated_utc": _utc_now(),
    })

    # Slow / Disk-Scan & Network Feeds (every 60s or on --full)
    if run_slow:
        # 24. achievements.json
        ach_items = []
        ud = STEAM_ROOT / "userdata"
        if ud.is_dir():
            for st_file in list(ud.rglob("stats.json"))[:20]:
                try:
                    d = json.loads(st_file.read_text(encoding="utf-8", errors="ignore"))
                    for a in d.get("achievements", [])[:50]:
                        ach_items.append({
                            "appid": st_file.parent.name,
                            "name": a.get("name", ""),
                            "timestamp": a.get("unlock_time", 0),
                            "rarity": a.get("global_percent", 0),
                        })
                except Exception:
                    pass
        ach_items.sort(key=lambda x: x.get("timestamp", 0), reverse=True)
        _write_json("achievements.json", {
            "game_id": active_appid, "total_unlocked": len(ach_items),
            "timeline": ach_items[:60], "updated_utc": _utc_now(),
        })

        # 25. screenshots.json
        shots = []
        if ud.is_dir():
            for img in list(ud.rglob("screenshots/*.jpg"))[:60]:
                try:
                    shots.append({
                        "game_id": img.parent.parent.name,
                        "path": str(img),
                        "timestamp": int(img.stat().st_mtime),
                        "resolution": _jpeg_dimensions(img),
                    })
                except Exception:
                    pass
        _write_json("screenshots.json", shots)

        # 26. workshop.json & 27. modconflicts.json
        ws_items = []
        name_counts: dict[str, list[str]] = {}
        ws_root = STEAM_ROOT / "steamapps" / "workshop" / "content"
        if ws_root.is_dir():
            for app_dir in sorted(ws_root.iterdir()):
                if not app_dir.is_dir():
                    continue
                for item_dir in sorted(app_dir.iterdir()):
                    if not item_dir.is_dir():
                        continue
                    prev = item_dir / "preview.jpg"
                    ws_items.append({
                        "appid": app_dir.name, "item_id": item_dir.name,
                        "preview": str(prev) if prev.exists() else "",
                        "updated": int(item_dir.stat().st_mtime),
                        "path": str(item_dir),
                    })
                    for f in list(item_dir.rglob("*"))[:120]:
                        if f.is_file():
                            name_counts.setdefault(f.name, []).append(str(f))
        conflicts = [{"file": fn, "conflicts": len(ps), "paths": ps[:5]} for fn, ps in name_counts.items() if len(ps) > 1]
        _write_json("workshop.json", ws_items)
        _write_json("modconflicts.json", conflicts)

        # 28. saves.json
        saves = []
        common = STEAM_ROOT / "steamapps" / "common"
        if common.is_dir():
            for ext in ("*.sav", "*.save"):
                for sf in list(common.rglob(ext))[:60]:
                    try:
                        rel = sf.relative_to(common).parts
                        saves.append({
                            "game": rel[0] if rel else "Unknown",
                            "path": str(sf),
                            "size_bytes": sf.stat().st_size,
                            "last_modified": int(sf.stat().st_mtime),
                        })
                    except Exception:
                        pass
        _write_json("saves.json", saves)

        # 29. proton-compat.json
        _write_json("proton-compat.json", _fetch_protondb(active_appid))

        # 30. latency.json
        _write_json("latency.json", _probe_latency())

        cache["last_slow_ts"] = now_ts
        try:
            CACHE_META.write_text(json.dumps(cache), encoding="utf-8")
        except Exception:
            pass

    return steam_status


def main() -> int:
    args = sys.argv[1:]
    force_slow = "--full" in args
    if "--module" in args:
        idx = args.index("--module")
        mod = args[idx + 1] if idx + 1 < len(args) else "steam-status"
        refresh_all(force_slow=(mod in ("latency", "proton-compat", "screenshots", "workshop", "modconflicts", "saves", "achievements")))
        fname = mod if mod.endswith(".json") else f"{mod}.json"
        p = OUT_DIR / fname
        if p.exists():
            print(p.read_text(encoding="utf-8"))
            return 0
        print(json.dumps({"error": f"unknown feed {fname}"}))
        return 1
    st = refresh_all(force_slow=force_slow)
    if "--quiet" not in args:
        print(json.dumps(st, indent=2))
    return 0


if __name__ == "__main__":
    sys.exit(main())
