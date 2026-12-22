#!/usr/bin/env python3
"""
=============================================================================
CyberDeckOS PROFESSIONAL — Backend Control Daemon (D-Bus + JSON State Engine)
Service   : com.futuristicsoftwares.cyberdeckos
ObjectPath: /com/futuristicsoftwares/cyberdeckos
Methods   :
  • ToggleGamingMode(bool enabled) -> str
  • ToggleSecurityMode(bool enabled) -> str
  • ApplyKernelProfile(str profile) -> str
  • SwitchRepoChannel(str channel) -> str
  • GetStatus() -> str (JSON telemetry)
Runs invisibly in the backend so your existing Holographic UI stays 100% untouched!
=============================================================================
"""

import json
import os
import subprocess
import sys
from pathlib import Path

BUS_NAME = "com.futuristicsoftwares.cyberdeckos"
OBJ_PATH = "/com/futuristicsoftwares/cyberdeckos"


def _run_cmd(args: list[str], timeout: int = 90) -> tuple[int, str]:
    try:
        r = subprocess.run(args, capture_output=True, text=True, timeout=timeout)
        out = ((r.stdout or "") + "\n" + (r.stderr or "")).strip()
        return r.returncode, out[-1200:]
    except Exception as exc:
        return 1, str(exc)


def collect_status() -> dict:
    status = {
        "gaming": {"active": False, "profile": "balanced"},
        "security": {"active": False, "ufw": "baseline"},
        "kernel_profile": "FS-HybridKernel",
        "repo_channel": "stable",
        "cpu": {},
    }
    try:
        gp = Path("/run/cyberdeck-modes/gaming.json")
        if gp.exists():
            status["gaming"] = json.loads(gp.read_text(encoding="utf-8"))
    except Exception:
        pass
    try:
        sp = Path("/run/cyberdeck-modes/security.json")
        if sp.exists():
            status["security"] = json.loads(sp.read_text(encoding="utf-8"))
    except Exception:
        pass
    try:
        kp = Path("/etc/cyberdeck/kernel-profile.conf")
        if kp.exists():
            for ln in kp.read_text(encoding="utf-8", errors="ignore").splitlines():
                if ln.startswith("CYBERDECK_KERNEL_PROFILE="):
                    status["kernel_profile"] = ln.split("=", 1)[1].strip()
    except Exception:
        pass
    try:
        rp = Path("/etc/cyberdeck/repo-channel.conf")
        if rp.exists():
            for ln in rp.read_text(encoding="utf-8", errors="ignore").splitlines():
                if ln.startswith("CYBERDECK_REPO_CHANNEL="):
                    status["repo_channel"] = ln.split("=", 1)[1].strip().strip('"')
    except Exception:
        pass
    if Path("/usr/local/bin/cyberdeck-cpu-arch").exists():
        rc, out = _run_cmd(["/usr/local/bin/cyberdeck-cpu-arch", "--json"], timeout=8)
        if rc == 0 and out.startswith("{"):
            try:
                status["cpu"] = json.loads(out)
            except Exception:
                pass
    return status


def handle_action(action: str, arg: str = "") -> tuple[int, str]:
    if action == "ToggleGamingMode":
        mode = "on" if str(arg).lower() in ("1", "true", "on", "yes") else "off"
        return _run_cmd(["/usr/local/bin/cyberdeck-gaming-mode", mode])
    if action == "ToggleSecurityMode":
        mode = "on" if str(arg).lower() in ("1", "true", "on", "yes") else "off"
        return _run_cmd(["/usr/local/bin/cyberdeck-security-mode", mode])
    if action == "ApplyKernelProfile":
        prof = str(arg or "hybrid").strip().lower()
        if prof not in ("gaming", "security", "hybrid", "fs-gamingkernel", "fs-securitykernel", "fs-hybridkernel"):
            return 1, f"Unsupported kernel profile: {prof}"
        return _run_cmd(["/usr/local/bin/cyberdeck-kernel", "profile", prof])
    if action == "SwitchRepoChannel":
        ch = str(arg or "stable").strip().lower()
        if ch not in ("stable", "gaming-edge", "testing"):
            return 1, f"Unsupported channel: {ch}"
        Path("/etc/cyberdeck").mkdir(parents=True, exist_ok=True)
        Path("/etc/cyberdeck/repo-channel.conf").write_text(
            f'CYBERDECK_REPO_CHANNEL="{ch}"\nCYBERDECK_GITHUB_ORG="https://github.com/FuturisticSoftwares"\n',
            encoding="utf-8",
        )
        return 0, f"Switched FuturisticSoftwares channel -> {ch}"
    if action == "GetStatus":
        return 0, json.dumps(collect_status(), indent=2)
    return 1, f"Unknown action: {action}"


def run_dbus_daemon() -> int:
    try:
        import dbus
        import dbus.mainloop.glib
        import dbus.service
        from gi.repository import GLib
    except Exception as exc:
        print(f"[INFO] python3-dbus/GLib not installed ({exc}); CLI mode remains fully operational.")
        return 0

    dbus.mainloop.glib.DBusGMainLoop(set_as_default=True)
    bus = dbus.SystemBus() if os.geteuid() == 0 else dbus.SessionBus()
    _name = dbus.service.BusName(BUS_NAME, bus)

    class CyberDeckService(dbus.service.Object):
        @dbus.service.method(BUS_NAME, in_signature="b", out_signature="s")
        def ToggleGamingMode(self, enabled):
            _rc, out = handle_action("ToggleGamingMode", "on" if enabled else "off")
            return out

        @dbus.service.method(BUS_NAME, in_signature="b", out_signature="s")
        def ToggleSecurityMode(self, enabled):
            _rc, out = handle_action("ToggleSecurityMode", "on" if enabled else "off")
            return out

        @dbus.service.method(BUS_NAME, in_signature="s", out_signature="s")
        def ApplyKernelProfile(self, profile):
            _rc, out = handle_action("ApplyKernelProfile", str(profile))
            return out

        @dbus.service.method(BUS_NAME, in_signature="s", out_signature="s")
        def SwitchRepoChannel(self, channel):
            _rc, out = handle_action("SwitchRepoChannel", str(channel))
            return out

        @dbus.service.method(BUS_NAME, in_signature="", out_signature="s")
        def GetStatus(self):
            return json.dumps(collect_status())

    CyberDeckService(bus, OBJ_PATH)
    print(f"[OK] {BUS_NAME} D-Bus backend daemon active on {OBJ_PATH}")
    GLib.MainLoop().run()
    return 0


if __name__ == "__main__":
    if len(sys.argv) >= 2 and sys.argv[1] != "--daemon":
        rc, out = handle_action(sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else "")
        print(out)
        sys.exit(rc)
    sys.exit(run_dbus_daemon())
