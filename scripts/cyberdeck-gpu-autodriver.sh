#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL — Universal GPU & Graphics Auto-Driver Engine v1.0
# Automatically detects EVERY GPU on Desktops, Laptops (Single & Hybrid PRIME),
# Virtual Machines (VirtualBox/KVM/VMware) & Embedded Devices:
#   • Intel UHD / Iris Xe / Arc (i915 / xe + Mesa Vulkan + intel-media-va-driver)
#   • AMD Radeon / Ryzen APU / RX (amdgpu / radeon + RADV Vulkan + VA-API + firmware)
#   • NVIDIA GeForce / RTX / Quadro (nouveau/NVK live fallback + optional proprietary
#     nvidia-driver / nvidia-vulkan-icd / CUDA + Hybrid Optimus `prime-run`!)
#   • VirtualBox VMSVGA / QEMU VirtIO / VMware SVGA / Universal UEFI GOP
#   • Steam / Proton 32-bit Vulkan & OpenGL libs + Ollama GPU Acceleration Hook
#
# Usage:
#   cyberdeck-gpu-detect                 # Auto-detect GPUs & write live telemetry JSON
#   cyberdeck-gpu-detect --boot          # Fast silent boot-time auto-config (<1s)
#   cyberdeck-gpu-detect --install       # Auto-install optimal drivers for detected GPUs
#   cyberdeck-gpu-detect --install-nvidia # Install proprietary NVIDIA driver + Vulkan/CUDA
#   cyberdeck-gpu-detect --json          # Output detected GPU hardware JSON
# =============================================================================
set -euo pipefail

MODE="detect"
for arg in "$@"; do
  case "$arg" in
    --boot)           MODE="boot" ;;
    --install)        MODE="install" ;;
    --install-nvidia) MODE="install-nvidia" ;;
    --json)           MODE="json" ;;
  esac
done

STATE_DIR="/run/cyberdeck-gpu"
STATE_FILE="${STATE_DIR}/state.json"
USER_STATE="${HOME}/.cache/cyberdeck-gpu.json"
if [[ "${EUID}" -eq 0 ]]; then
  mkdir -p "${STATE_DIR}" 2>/dev/null || true
  chmod 0755 "${STATE_DIR}" 2>/dev/null || true
fi

# Helper: collect rich PCI GPU inventory cleanly via Python (zero fragile grep!)
collect_gpu_json() {
  python3 - <<'PYEOF'
import json, os, shutil, subprocess
from pathlib import Path

VENDORS = {
    "0x10de": "NVIDIA",
    "0x1002": "AMD",
    "0x8086": "Intel",
    "0x15ad": "VMware/VirtualBox-VMSVGA",
    "0x80ee": "VirtualBox-VBoxVGA",
    "0x1af4": "QEMU-VirtIO",
    "0x1234": "QEMU-Bochs",
    "0x1414": "Microsoft-HyperV",
    "0x1b36": "RedHat-QXL",
}

def cmd_out(args, timeout=2.5):
    try:
        r = subprocess.run(args, capture_output=True, text=True, timeout=timeout)
        return (r.stdout or "").strip()
    except Exception:
        return ""

gpus = []
pci_root = Path("/sys/bus/pci/devices")
if pci_root.exists():
    for dev in sorted(pci_root.iterdir()):
        try:
            cls = (dev / "class").read_text().strip().lower()
        except Exception:
            continue
        # 0x0300xx VGA, 0x0302xx 3D controller, 0x0380xx Display controller
        if not cls.startswith(("0x0300", "0x0302", "0x0380")):
            continue
        vid = (dev / "vendor").read_text().strip().lower() if (dev / "vendor").exists() else ""
        did = (dev / "device").read_text().strip().lower() if (dev / "device").exists() else ""
        drv_link = dev / "driver"
        drv = drv_link.resolve().name if drv_link.exists() else "none"
        slot = dev.name
        desc = cmd_out(["lspci", "-s", slot, "-mm"]) or cmd_out(["lspci", "-s", slot])
        pretty = desc.split(": ", 1)[-1].strip() if ": " in desc else desc
        # Extract friendly model from lspci -s <slot>
        simple = cmd_out(["lspci", "-s", slot])
        if ": " in simple:
            pretty = simple.split(": ", 1)[1].strip()
        gpus.append({
            "slot": slot,
            "vendor_id": vid,
            "device_id": did,
            "vendor": VENDORS.get(vid, "Generic-GPU"),
            "name": pretty or f"{VENDORS.get(vid, 'GPU')} ({vid}:{did})",
            "driver": drv,
            "is_vm": vid in ("0x15ad", "0x80ee", "0x1af4", "0x1234", "0x1414", "0x1b36"),
            "is_nvidia": vid == "0x10de",
            "is_amd": vid == "0x1002",
            "is_intel": vid == "0x8086",
        })

# Fallback for ARM/SBC/Device-Tree GPUs (e.g. Raspberry Pi vc4/v3d)
if not gpus:
    for card in sorted(Path("/sys/class/drm").glob("card[0-9]*")):
        drv_p = card / "device" / "driver"
        drv = drv_p.resolve().name if drv_p.exists() else "kms-generic"
        gpus.append({
            "slot": card.name,
            "vendor_id": "dt",
            "device_id": "drm",
            "vendor": "ARM/SoC-DRM",
            "name": f"DRM Graphics Adapter ({drv})",
            "driver": drv,
            "is_vm": False,
            "is_nvidia": False,
            "is_amd": False,
            "is_intel": False,
        })

has_nvidia = any(g["is_nvidia"] for g in gpus)
has_amd = any(g["is_amd"] for g in gpus)
has_intel = any(g["is_intel"] for g in gpus)
is_vm = bool(gpus) and all(g["is_vm"] for g in gpus)
is_hybrid = (has_intel and has_nvidia) or (has_amd and has_nvidia) or (has_intel and has_amd)

gl_renderer = ""
glx_out = cmd_out(["glxinfo", "-B"])
for ln in glx_out.splitlines():
    if "OpenGL renderer string:" in ln:
        gl_renderer = ln.split(":", 1)[1].strip()
        break

vk_devices = []
vk_out = cmd_out(["vulkaninfo", "--summary"])
for ln in vk_out.splitlines():
    if "deviceName" in ln and "=" in ln:
        vk_devices.append(ln.split("=", 1)[1].strip())

nvidia_smi = bool(shutil.which("nvidia-smi")) and bool(cmd_out(["nvidia-smi", "--query-gpu=name", "--format=csv,noheader"]))
va_ok = "VAProfile" in cmd_out(["vainfo"])

primary = gpus[0] if gpus else {"vendor": "Unknown", "name": "Standard Display", "driver": "vesa"}
recommended = []
if has_intel:
    recommended += ["firmware-intel-graphics", "mesa-vulkan-drivers", "intel-media-va-driver", "libgl1-mesa-dri"]
if has_amd:
    recommended += ["firmware-amd-graphics", "mesa-vulkan-drivers", "mesa-va-drivers", "mesa-vdpau-drivers", "xserver-xorg-video-amdgpu"]
if has_nvidia:
    recommended += ["firmware-nvidia-graphics", "nvidia-driver", "nvidia-vulkan-icd", "mesa-vulkan-drivers"]
if is_vm:
    recommended += ["mesa-vulkan-drivers", "libgl1-mesa-dri", "xserver-xorg-video-vmware"]

out = {
    "gpu_count": len(gpus),
    "primary_vendor": primary["vendor"],
    "primary_name": primary["name"],
    "primary_driver": primary["driver"],
    "has_nvidia": has_nvidia,
    "has_amd": has_amd,
    "has_intel": has_intel,
    "is_vm": is_vm,
    "is_hybrid_laptop": is_hybrid,
    "nvidia_proprietary_active": nvidia_smi or any(g["driver"] == "nvidia" for g in gpus),
    "opengl_renderer": gl_renderer or primary["name"],
    "vulkan_devices": vk_devices,
    "vaapi_hw_video": va_ok,
    "recommended_packages": sorted(set(recommended)),
    "gpus": gpus,
}
print(json.dumps(out, indent=2))
PYEOF
}

write_gpu_env_profile() {
  local json_data="$1"
  local has_amd has_intel has_nv nv_prop is_hybrid is_vm
  has_amd=$(python3 -c "import json,sys; d=json.loads(sys.argv[1]); print('1' if d['has_amd'] else '0')" "$json_data")
  has_intel=$(python3 -c "import json,sys; d=json.loads(sys.argv[1]); print('1' if d['has_intel'] else '0')" "$json_data")
  has_nv=$(python3 -c "import json,sys; d=json.loads(sys.argv[1]); print('1' if d['has_nvidia'] else '0')" "$json_data")
  nv_prop=$(python3 -c "import json,sys; d=json.loads(sys.argv[1]); print('1' if d['nvidia_proprietary_active'] else '0')" "$json_data")
  is_hybrid=$(python3 -c "import json,sys; d=json.loads(sys.argv[1]); print('1' if d['is_hybrid_laptop'] else '0')" "$json_data")
  is_vm=$(python3 -c "import json,sys; d=json.loads(sys.argv[1]); print('1' if d['is_vm'] else '0')" "$json_data")

  local prof="/etc/profile.d/cyberdeck-gpu.sh"
  if [[ -w "/etc/profile.d" || "${EUID}" -eq 0 ]]; then
    {
      echo "# Auto-generated by CyberDeckOS Universal GPU Driver Engine"
      if [[ "${has_amd}" == "1" ]]; then
        echo 'export AMD_VULKAN_ICD=RADV'
        echo 'export LIBVA_DRIVER_NAME=radeonsi'
        echo 'export VDPAU_DRIVER=radeonsi'
      elif [[ "${has_intel}" == "1" && "${has_nv}" == "0" ]]; then
        echo 'export LIBVA_DRIVER_NAME=iHD'
      fi
      if [[ "${is_vm}" == "0" ]]; then
        echo 'export OLLAMA_FLASH_ATTENTION=1'
      fi
    } > "${prof}" 2>/dev/null || true
    chmod 0644 "${prof}" 2>/dev/null || true

    # Install universal `prime-run` helper for Hybrid Optimus / AMD+NVIDIA Laptops!
    cat > /usr/local/bin/prime-run <<'PRMEOF'
#!/usr/bin/env bash
# Launch any app, Steam game, or video editor on the dedicated discrete GPU (NVIDIA/AMD Hybrid Laptops)
export __NV_PRIME_RENDER_OFFLOAD=1
export __NV_PRIME_RENDER_OFFLOAD_PROVIDER=NVIDIA-G0
export __GLX_VENDOR_LIBRARY_NAME=nvidia
export __VK_LAYER_NV_optimus=NVIDIA_only
export DRI_PRIME=1
exec "$@"
PRMEOF
    chmod +x /usr/local/bin/prime-run 2>/dev/null || true
  fi

  # Save runtime telemetry JSON safely for both root and non-root users
  if [[ -d "${STATE_DIR}" && -w "${STATE_DIR}" ]]; then
    printf "%s\n" "${json_data}" > "${STATE_FILE}" || true
    chmod 0644 "${STATE_FILE}" 2>/dev/null || true
  fi
  mkdir -p "$(dirname "${USER_STATE}")" 2>/dev/null || true
  if [[ -w "$(dirname "${USER_STATE}")" ]]; then
    printf "%s\n" "${json_data}" > "${USER_STATE}" || true
  fi
}

ensure_nonfree_firmware_apt() {
  # Enable non-free + non-free-firmware on Debian 13 Trixie if not already enabled
  if [[ -f /etc/apt/sources.list ]] && ! grep -q "non-free-firmware" /etc/apt/sources.list 2>/dev/null; then
    sed -i 's/ main$/ main contrib non-free non-free-firmware/g' /etc/apt/sources.list || true
  fi
  for f in /etc/apt/sources.list.d/*.sources; do
    [[ -f "$f" ]] || continue
    if grep -q "^Components:" "$f" && ! grep -q "non-free-firmware" "$f"; then
      sed -i 's/^Components:.*/Components: main contrib non-free non-free-firmware/' "$f" || true
    fi
  done
}

install_optimal_drivers() {
  local json_data="$1"
  local force_nv="${2:-0}"

  if [[ "${EUID}" -ne 0 ]]; then
    exec sudo -E /usr/local/bin/cyberdeck-gpu-detect $( [[ "$force_nv" == "1" ]] && echo "--install-nvidia" || echo "--install" )
  fi

  echo "========================================================================"
  echo "  CYBERDECK OS // UNIVERSAL GPU & GRAPHICS DRIVER AUTO-INSTALLER"
  echo "========================================================================"
  ensure_nonfree_firmware_apt
  dpkg --add-architecture i386 2>/dev/null || true
  DEBIAN_FRONTEND=noninteractive apt-get update -qq || { echo "[WARN] Offline — keeping pre-installed built-in ISO graphics drivers."; return 0; }

  install_avail() {
    local pkgs=()
    for p in "$@"; do
      apt-cache show "$p" >/dev/null 2>&1 && pkgs+=("$p")
    done
    if (( ${#pkgs[@]} > 0 )); then
      echo "[GPU-DRIVER] Installing: ${pkgs[*]}"
      DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "${pkgs[@]}" || true
    fi
  }

  local has_intel has_amd has_nv is_vm
  has_intel=$(python3 -c "import json,sys; print('1' if json.loads(sys.argv[1])['has_intel'] else '0')" "$json_data")
  has_amd=$(python3 -c "import json,sys; print('1' if json.loads(sys.argv[1])['has_amd'] else '0')" "$json_data")
  has_nv=$(python3 -c "import json,sys; print('1' if json.loads(sys.argv[1])['has_nvidia'] else '0')" "$json_data")
  is_vm=$(python3 -c "import json,sys; print('1' if json.loads(sys.argv[1])['is_vm'] else '0')" "$json_data")

  # 1. Universal Base Graphics, OpenGL, Vulkan, VA-API, Steam 32-bit Accel & ALL Hardware Firmware
  #    (Intel/AMD/NVIDIA GPU + Intel/Realtek/Broadcom/Atheros/MediaTek Wi-Fi & 2.5GbE + Bluetooth + SOF Audio + CPU Microcode!)
  install_avail \
    libgl1-mesa-dri mesa-vulkan-drivers mesa-va-drivers mesa-vdpau-drivers \
    mesa-utils vulkan-tools vainfo firmware-linux firmware-linux-free firmware-misc-nonfree \
    firmware-iwlwifi firmware-realtek firmware-atheros firmware-brcm80211 firmware-mediatek \
    firmware-sof-signed bluez-firmware alsa-ucm-conf alsa-topology-conf \
    pipewire pipewire-pulse pipewire-alsa wireplumber \
    nvme-cli smartmontools irqbalance xserver-xorg-input-libinput \
    libgl1-mesa-dri:i386 mesa-vulkan-drivers:i386 libvulkan1:i386

  # CPU Vendor Microcode + Thermal & Frequency Scaling Drivers
  local cpu_vendor
  cpu_vendor="$(awk -F: '/vendor_id/{gsub(/^[ \t]+/,"",$2); print $2; exit}' /proc/cpuinfo 2>/dev/null || echo Unknown)"
  if [[ "${cpu_vendor}" == "GenuineIntel" ]]; then
    install_avail intel-microcode thermald linux-cpupower
    systemctl enable --now thermald >/dev/null 2>&1 || true
  else
    install_avail amd64-microcode linux-cpupower
  fi
  systemctl enable --now irqbalance >/dev/null 2>&1 || true

  # 2. Intel Integrated & Arc GPUs
  if [[ "${has_intel}" == "1" ]]; then
    echo "[DETECTED] Intel GPU — installing Intel Media VA-API, Arc/Xe firmware & Mesa Vulkan..."
    install_avail firmware-intel-graphics intel-media-va-driver i965-va-driver-shaders xserver-xorg-video-intel
  fi

  # 3. AMD Radeon / Ryzen APU / RX GPUs
  if [[ "${has_amd}" == "1" ]]; then
    echo "[DETECTED] AMD Radeon GPU — installing AMDGPU firmware, RADV Vulkan & VA-API/VDPAU..."
    install_avail firmware-amd-graphics xserver-xorg-video-amdgpu xserver-xorg-video-ati libdrm-amdgpu1
  fi

  # 4. NVIDIA GeForce / RTX / Quadro (Proprietary + Vulkan + Hybrid Optimus PRIME)
  if [[ "${has_nv}" == "1" || "${force_nv}" == "1" ]]; then
    echo "[DETECTED] NVIDIA GPU — installing firmware + NVIDIA driver + Vulkan ICD + kernel headers..."
    install_avail firmware-nvidia-graphics "linux-headers-$(uname -r)" dkms
    if apt-cache show nvidia-open-kernel-dkms >/dev/null 2>&1; then
      install_avail nvidia-driver nvidia-vulkan-icd nvidia-smi nvidia-driver-libs:i386
    else
      install_avail nvidia-driver firmware-misc-nonfree nvidia-vulkan-icd nvidia-smi
    fi
  fi

  # 5. Virtual Machines (VirtualBox / QEMU / VMware Guest Drivers & 3D VMSVGA)
  if [[ "${is_vm}" == "1" ]]; then
    echo "[DETECTED] Virtual Machine GPU — ensuring VMSVGA/VirtIO Mesa 3D & Guest Additions drivers..."
    install_avail xserver-xorg-video-vmware mesa-vulkan-drivers libgl1-mesa-dri \
      virtualbox-guest-utils virtualbox-guest-x11 qemu-guest-agent open-vm-tools-desktop
  fi

  # Refresh state after installation
  local refreshed
  refreshed="$(collect_gpu_json)"
  write_gpu_env_profile "${refreshed}"
  echo "[OK] CyberDeckOS GPU graphics drivers synchronized! Reboot if a new kernel module (e.g. nvidia) was built."
}

JSON_OUT="$(collect_gpu_json)"
write_gpu_env_profile "${JSON_OUT}"

case "${MODE}" in
  json)
    printf "%s\n" "${JSON_OUT}"
    ;;
  boot)
    exit 0
    ;;
  install)
    install_optimal_drivers "${JSON_OUT}" 0
    ;;
  install-nvidia)
    install_optimal_drivers "${JSON_OUT}" 1
    ;;
  detect|*)
    echo "========================================================================"
    echo "  CYBERDECK OS // LIVE GPU & GRAPHICS DRIVER TELEMETRY"
    echo "========================================================================"
    python3 - "${JSON_OUT}" <<'PYOUT'
import json, sys
d = json.loads(sys.argv[1])
print(f"  Detected GPUs  : {d['gpu_count']}")
for g in d["gpus"]:
    print(f"    • [{g['slot']}] {g['vendor']} — {g['name']} (Driver: {g['driver']})")
hyb = "YES (use prime-run <app> for dGPU)" if d["is_hybrid_laptop"] else "No"
vks = ", ".join(d["vulkan_devices"]) if d["vulkan_devices"] else "Mesa/Software"
va  = "ACTIVE" if d["vaapi_hw_video"] else "Standard"
rec = ", ".join(d["recommended_packages"]) if d["recommended_packages"] else "mesa-vulkan-drivers"
print(f"  Hybrid Laptop  : {hyb}")
print(f"  OpenGL Render  : {d['opengl_renderer']}")
print(f"  Vulkan Devices : {vks}")
print(f"  HW Video VA-API: {va}")
print(f"  Recommended    : {rec}")
PYOUT
    echo "========================================================================"
    echo "  Run: sudo cyberdeck-gpu-detect --install   (auto-install optimal drivers)"
    ;;
esac
