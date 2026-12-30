#!/usr/bin/env python3
"""
CyberDeckOS v3.4.0 — Combined Theme Pack UI Sound Cue Synthesizer (16 Real WAV Files)
WhiteHatDev | FuturisticSoftwares
Pure Python stdlib (math + wave + struct) — synthesizes crisp, cinematic 44.1kHz 16-bit WAVs:
  System & Boot Sounds:
    01_quantum_pulse_boot.wav       — low-frequency hum rising into sharp digital ping
    02_cipher_lock_engage.wav       — metallic click + soft encrypted chime
    03_kernel_sync_sweep.wav        — sweeping sonar-like tone with glitch accents
    04_threat_grid_activation.wav   — layered beeps forming tactical scan pattern
  Operational Sounds:
    05_forensic_capture_start.wav   — crisp tap + rapid data-stream chirps
    06_intel_sync_complete.wav      — clean harmonic futuristic tri-tone
    07_secure_node_link.wav         — deep bass thump + stable resonance
    08_dark_ops_stealth_mode.wav    — muted pulse + subtle distortion tail
  Warning & Alert Sounds:
    09_high_risk_threat.wav         — sharp double-beep + rising alarm tone
    10_unauthorized_access.wav      — glitch burst + metallic warning ping
    11_gov_priority_alert.wav       — heavy tactical drum hit + siren sweep
    12_cyberpunk_hazard_signal.wav  — neon synth buzz + rapid stutter
  Ambient HUD Sounds:
    13_military_tactical_hud.wav    — faint radio static + soft command-line ticks
    14_cyberpunk_neon_hud.wav       — glowing synth hum + intermittent sparkles
    15_futuristic_ai_hud.wav        — airy digital shimmer + micro-oscillations
    16_dark_ops_shadow_hud.wav      — low rumble + subtle heartbeat pulses
"""
import math
import os
import random
import struct
import sys
import wave
from pathlib import Path

SR = 22050  # Compact, crisp 22.05 kHz 16-bit mono (fast boot & small ISO footprint)


def write_wav(path: Path, samples: list[float]):
    path.parent.mkdir(parents=True, exist_ok=True)
    peak = max((abs(x) for x in samples), default=1.0)
    scale = 0.88 / peak if peak > 0.88 else 1.0
    buf = bytearray()
    for s in samples:
        v = max(-1.0, min(1.0, s * scale))
        buf.extend(struct.pack("<h", int(v * 32767)))
    with wave.open(str(path), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(SR)
        wf.writeframes(bytes(buf))


def gen(dur: float, fn) -> list[float]:
    n = int(SR * dur)
    return [fn(i / SR, dur) for i in range(n)]


def env_ad(t: float, a: float, d: float) -> float:
    if t < 0:
        return 0.0
    if t < a:
        return t / max(1e-5, a)
    return max(0.0, math.exp(-(t - a) / max(1e-5, d)))


def build_all(out_dir: Path):
    rng = random.Random(340)

    # 01 Quantum Pulse Boot: rising low hum into sharp digital ping
    def s01(t, d):
        hum = math.sin(2 * math.pi * (58 + 110 * (t / d) ** 1.6) * t) * 0.45 * min(1.0, t / 0.25) * max(0.0, 1.0 - max(0, t - 0.95) / 0.35)
        ping = math.sin(2 * math.pi * 1760 * t) * env_ad(t - 0.72, 0.004, 0.16) * 0.55
        ping2 = math.sin(2 * math.pi * 2640 * t) * env_ad(t - 0.72, 0.004, 0.09) * 0.28
        return hum + ping + ping2
    write_wav(out_dir / "01_quantum_pulse_boot.wav", gen(1.30, s01))

    # 02 Cipher Lock Engage: metallic click + encrypted chime
    def s02(t, d):
        click = (rng.uniform(-1, 1) * 0.6 + math.sin(2 * math.pi * 3200 * t) * 0.4) * env_ad(t, 0.002, 0.014)
        chime = (math.sin(2 * math.pi * 880 * t) + 0.6 * math.sin(2 * math.pi * 1318.5 * t)) * env_ad(t - 0.09, 0.008, 0.22) * 0.42
        return click + chime
    write_wav(out_dir / "02_cipher_lock_engage.wav", gen(0.68, s02))

    # 03 Kernel Sync Sweep: sonar sweep + glitch accents
    def s03(t, d):
        freq = 320 + 980 * (t / d)
        sonar = math.sin(2 * math.pi * freq * t) * 0.38 * math.sin(math.pi * t / d)
        glitch = math.sin(2 * math.pi * 2100 * t) * 0.35 if (0.28 < t < 0.31 or 0.56 < t < 0.59) else 0.0
        return sonar + glitch
    write_wav(out_dir / "03_kernel_sync_sweep.wav", gen(0.85, s03))

    # 04 Threat-Grid Activation: layered tactical scan beeps
    def s04(t, d):
        beeps = 0.0
        for idx, (st, fr) in enumerate([(0.02, 740), (0.14, 988), (0.26, 1175), (0.38, 1480)]):
            beeps += math.sin(2 * math.pi * fr * t) * env_ad(t - st, 0.004, 0.065) * 0.4
        pad = math.sin(2 * math.pi * 220 * t) * 0.18 * math.sin(math.pi * t / d)
        return beeps + pad
    write_wav(out_dir / "04_threat_grid_activation.wav", gen(0.75, s04))

    # 05 Forensic Capture Start: crisp tap + rapid data-stream chirps
    def s05(t, d):
        tap = math.sin(2 * math.pi * 1900 * t) * env_ad(t, 0.002, 0.015) * 0.55
        chirp = 0.0
        for k in range(6):
            st = 0.08 + k * 0.055
            fr = 1200 + (k % 3) * 420
            chirp += math.sin(2 * math.pi * fr * t) * env_ad(t - st, 0.003, 0.022) * 0.32
        return tap + chirp
    write_wav(out_dir / "05_forensic_capture_start.wav", gen(0.55, s05))

    # 06 Intel Sync Complete: clean harmonic tri-tone
    def s06(t, d):
        return (
            math.sin(2 * math.pi * 523.25 * t) * env_ad(t - 0.01, 0.008, 0.14) * 0.40
            + math.sin(2 * math.pi * 659.25 * t) * env_ad(t - 0.13, 0.008, 0.16) * 0.40
            + math.sin(2 * math.pi * 1046.5 * t) * env_ad(t - 0.25, 0.008, 0.28) * 0.45
        )
    write_wav(out_dir / "06_intel_sync_complete.wav", gen(0.82, s06))

    # 07 Secure Node Link: deep bass thump + stable resonance
    def s07(t, d):
        thump = math.sin(2 * math.pi * (95 * math.exp(-t * 6) + 42) * t) * env_ad(t, 0.006, 0.18) * 0.65
        res = (math.sin(2 * math.pi * 220 * t) + 0.4 * math.sin(2 * math.pi * 440 * t)) * env_ad(t - 0.08, 0.05, 0.36) * 0.3
        return thump + res
    write_wav(out_dir / "07_secure_node_link.wav", gen(0.90, s07))

    # 08 Dark-Ops Stealth Mode: muted pulse + subtle distortion tail
    def s08(t, d):
        raw = math.sin(2 * math.pi * (140 - 45 * (t / d)) * t) * env_ad(t, 0.03, 0.28)
        dist = math.tanh(raw * 2.4) * 0.48
        tail = rng.uniform(-1, 1) * 0.06 * env_ad(t - 0.18, 0.02, 0.25)
        return dist + tail
    write_wav(out_dir / "08_dark_ops_stealth_mode.wav", gen(0.80, s08))

    # 09 High-Risk Threat Detected: sharp double-beep + rising alarm tone
    def s09(t, d):
        b1 = math.sin(2 * math.pi * 1560 * t) * env_ad(t - 0.01, 0.003, 0.05) * 0.55
        b2 = math.sin(2 * math.pi * 1560 * t) * env_ad(t - 0.13, 0.003, 0.05) * 0.55
        al = math.sin(2 * math.pi * (620 + 680 * max(0.0, t - 0.26) / 0.48) * t) * env_ad(t - 0.26, 0.02, 0.28) * 0.48
        return b1 + b2 + al
    write_wav(out_dir / "09_high_risk_threat.wav", gen(0.82, s09))

    # 10 Unauthorized Access Attempt: glitch burst + metallic warning ping
    def s10(t, d):
        gl = math.tanh((rng.uniform(-1, 1) + math.sin(2 * math.pi * 310 * t)) * 2.5) * 0.45 if t < 0.14 else 0.0
        mp = (math.sin(2 * math.pi * 1120 * t) + 0.6 * math.sin(2 * math.pi * 1675 * t)) * env_ad(t - 0.16, 0.004, 0.24) * 0.45
        return gl + mp
    write_wav(out_dir / "10_unauthorized_access.wav", gen(0.72, s10))

    # 11 Government-Grade Priority Alert: heavy tactical drum hit + siren sweep
    def s11(t, d):
        drum = math.sin(2 * math.pi * (120 * math.exp(-t * 10) + 46) * t) * env_ad(t, 0.003, 0.14) * 0.72
        siren = math.sin(2 * math.pi * (520 + 360 * math.sin(2 * math.pi * 2.2 * max(0.0, t - 0.12))) * t) * env_ad(t - 0.12, 0.03, 0.45) * 0.42
        return drum + siren
    write_wav(out_dir / "11_gov_priority_alert.wav", gen(0.95, s11))

    # 12 Cyberpunk Hazard Signal: synth buzz + rapid stutter
    def s12(t, d):
        gate = 1.0 if int(t * 18) % 2 == 0 else 0.15
        saw = ((t * 215) % 1.0) * 2.0 - 1.0
        return math.tanh(saw * 1.8) * gate * 0.42 * math.sin(math.pi * t / d)
    write_wav(out_dir / "12_cyberpunk_hazard_signal.wav", gen(0.76, s12))

    # 13 Military Tactical HUD: faint radio static + soft command-line ticks
    def s13(t, d):
        static = rng.uniform(-1, 1) * 0.055 * math.sin(math.pi * t / d)
        ticks = 0.0
        for k in range(8):
            st = 0.10 + k * 0.16
            ticks += math.sin(2 * math.pi * 2400 * t) * env_ad(t - st, 0.001, 0.009) * 0.25
        return static + ticks
    write_wav(out_dir / "13_military_tactical_hud.wav", gen(1.50, s13))

    # 14 Cyberpunk Neon HUD: glowing synth hum + intermittent sparkles
    def s14(t, d):
        hum = (math.sin(2 * math.pi * 110 * t) + 0.5 * math.sin(2 * math.pi * 165 * t)) * 0.24 * math.sin(math.pi * t / d)
        sp = sum(math.sin(2 * math.pi * fr * t) * env_ad(t - st, 0.005, 0.08) * 0.25 for st, fr in [(0.25, 1760), (0.62, 2349), (1.04, 2093)])
        return hum + sp
    write_wav(out_dir / "14_cyberpunk_neon_hud.wav", gen(1.50, s14))

    # 15 Futuristic AI HUD: airy digital shimmer + micro-oscillations
    def s15(t, d):
        lfo = 1.0 + 0.03 * math.sin(2 * math.pi * 6.5 * t)
        sh = (math.sin(2 * math.pi * 587 * lfo * t) + 0.5 * math.sin(2 * math.pi * 880 * lfo * t) + 0.3 * math.sin(2 * math.pi * 1318 * t)) * 0.22 * math.sin(math.pi * t / d)
        return sh
    write_wav(out_dir / "15_futuristic_ai_hud.wav", gen(1.50, s15))

    # 16 Dark-Ops Shadow HUD: low rumble + subtle heartbeat pulses
    def s16(t, d):
        rum = math.sin(2 * math.pi * 48 * t) * 0.28 * math.sin(math.pi * t / d)
        hb = sum(math.sin(2 * math.pi * 62 * t) * env_ad(t - st, 0.01, 0.09) * 0.45 for st in (0.18, 0.34, 0.96, 1.12))
        return rum + hb
    write_wav(out_dir / "16_dark_ops_shadow_hud.wav", gen(1.55, s16))


if __name__ == "__main__":
    target = Path(sys.argv[1]) if len(sys.argv) > 1 else Path(r"c:\Project-PinoyUnknown\FuturisticSoftwares.github.io\CyberDeckOS\desktop\sounds")
    build_all(target)
    print(f"GENERATED_16_TACTICAL_SOUNDS_OK -> {target}")
