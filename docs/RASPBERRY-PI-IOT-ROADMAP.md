# Raspberry Pi (ARM64) & Arduino / PlatformIO / IoT Roadmap

## 1. Arduino, ESP32, RP2040 & PlatformIO Support (Included in v1.0.0 `amd64`)
CyberDeckOS v1.0.0 includes native USB-serial udev rules (`/etc/udev/rules.d/99-cyberdeckos-iot.rules`), `avrdude`, `esptool`, `minicom`, `picocom`, `screen`, and the `cyberdeck-iot-setup` helper for **PlatformIO Core** out-of-the-box:
```bash
cyberdeck-iot-setup
pio --version
# Verify connected Arduino / ESP32 / RP2040 serial port:
ls -l /dev/ttyUSB* /dev/ttyACM*
```

## 2. Raspberry Pi 4 / 5 (`arm64`) Dedicated Image Roadmap (Phase 2)
Standard PC & VirtualBox `.iso` images use the `amd64` (x86_64) architecture and **cannot** boot directly on ARM64 Raspberry Pi boards. In **Phase 2 (`v1.1.0-arm64`)**, CyberDeckOS will introduce a dedicated `arm64` SD/NVMe image pipeline:
- **Target Hardware:** Raspberry Pi 4B (4 GB / 8 GB) & Raspberry Pi 5 (4 GB / 8 GB)
- **Base:** Debian 13 (`trixie`) `arm64` + `raspi-firmware` + KDE Plasma Wayland + `zram`
- **Build Engine:** `debos` / `vmdb2` producing `CyberDeckOS-v1.1.0-rpi-arm64.img.xz` flashable via Raspberry Pi Imager
- **Shared Layer:** Reuses the exact same `desktop/` Conky HUD, multi-theme switcher, `CyberBrowser`, `TerminalDeck`, `TerminalDeck-Python`, and local-first `cyberdeck-ai` (`qwen2.5:1.5b` / `llama3.2:1b`)!
