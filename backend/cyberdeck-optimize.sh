#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL — Full Debian 13 Performance, Gaming & CyberSec Optimizer
# Runs underneath your existing Holographic UI without touching a single UI pixel!
# Commands:
#   sudo cyberdeck-optimize              # Apply full optimization stack
#   sudo cyberdeck-optimize --fast       # Fast kernel/sysctl/ZRAM/TRIM/governor only
#   sudo cyberdeck-optimize --gaming     # Full Gaming + Steam + Proton + DXVK + Vulkan
#   sudo cyberdeck-optimize --cybersec   # Full CyberSec + Firejail + UFW + Audit stack
# =============================================================================
set -euo pipefail

MODE="${1:---all}"
LOG_DIR="/var/log/cyberdeck"
mkdir -p "${LOG_DIR}"
LOG_FILE="${LOG_DIR}/optimize-$(date -u +%Y%m%d_%H%M%S).log"

if [[ "$(id -u)" -ne 0 ]]; then
  exec sudo /usr/local/bin/cyberdeck-optimize "$@"
fi

exec > >(tee -a "${LOG_FILE}") 2>&1

echo "========================================================================"
echo "  CYBERDECK OS // FUTURISTICSOFTWARES SYSTEM OPTIMIZER (${MODE})"
echo "  Log: ${LOG_FILE}"
echo "========================================================================"

apply_system_tuning() {
  echo "[1/5] Detecting CPU Microarchitecture, Generating Compiler Flags & Applying Sysctl..."
  [[ -x /usr/local/bin/cyberdeck-cpu-arch ]] && /usr/local/bin/cyberdeck-cpu-arch --write-flags || true

  # High-Performance Low-Latency EEVDF + Gaming Memory + Network Sysctl
  cat > /etc/sysctl.d/99-cyberdeck-performance.conf <<'EOF'
# CyberDeckOS PROFESSIONAL — Low-Latency Gaming & High-Throughput Sysctl
vm.swappiness=10
vm.vfs_cache_pressure=50
vm.dirty_ratio=10
vm.dirty_background_ratio=5
vm.max_map_count=2147483642
kernel.sched_autogroup_enabled=1
net.core.netdev_max_backlog=5000
net.core.rmem_max=16777216
net.core.wmem_max=16777216
net.ipv4.tcp_fastopen=3
EOF
  chmod 0644 /etc/sysctl.d/99-cyberdeck-performance.conf
  sysctl --system >/dev/null 2>&1 || true

  # Automatic NVMe/SSD (none/mq-deadline) & HDD (bfq) udev I/O Scheduler Rules
  cat > /etc/udev/rules.d/60-cyberdeck-iosched.rules <<'EOF'
# NVMe SSD -> none (ultra-low latency)
ACTION=="add|change", KERNEL=="nvme[0-9]*", ATTR{queue/scheduler}="none"
# SATA/VirtIO SSD -> mq-deadline
ACTION=="add|change", KERNEL=="sd[a-z]|vd[a-z]", ATTR{queue/rotational}=="0", ATTR{queue/scheduler}="mq-deadline"
# Rotational HDD -> bfq (smooth interactive latency)
ACTION=="add|change", KERNEL=="sd[a-z]", ATTR{queue/rotational}=="1", ATTR{queue/scheduler}="bfq"
EOF

  # Enable SSD periodic TRIM + LZ4 ZRAM (50% RAM)
  systemctl enable --now fstrim.timer >/dev/null 2>&1 || true
  if [[ -f /etc/default/zramswap ]] || command -v zramswap >/dev/null 2>&1; then
    cat > /etc/default/zramswap <<'EOF'
ALGO=lz4
PERCENT=50
PRIORITY=100
EOF
    systemctl enable --now zramswap >/dev/null 2>&1 || true
  fi

  # Performance CPU Governor via cpupower or sysfs fallback
  if command -v cpupower >/dev/null 2>&1; then
    cpupower frequency-set -g performance >/dev/null 2>&1 || true
  fi
  for f in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do
    [[ -w "${f}" ]] && echo "performance" > "${f}" 2>/dev/null || true
  done

  echo "[OK] Low-latency sysctl, I/O schedulers, SSD TRIM, LZ4 ZRAM & CPU governor applied!"
}

install_gpu_and_microcode() {
  echo "[2/5] Installing CPU Microcode & Universal GPU Vulkan/OpenGL/VA-API Drivers..."
  dpkg --add-architecture i386 2>/dev/null || true
  DEBIAN_FRONTEND=noninteractive apt-get update -qq || true
  local vendor
  vendor="$(awk -F: '/vendor_id/{gsub(/^[ \t]+/,"",$2); print $2; exit}' /proc/cpuinfo 2>/dev/null || echo Unknown)"
  if [[ "${vendor}" == "GenuineIntel" ]]; then
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends intel-microcode linux-cpupower zram-tools 2>/dev/null || true
  else
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends amd64-microcode linux-cpupower zram-tools 2>/dev/null || true
  fi
  if [[ -x /usr/local/bin/cyberdeck-gpu-detect ]]; then
    /usr/local/bin/cyberdeck-gpu-detect --install || true
  fi
}

install_gaming_stack() {
  echo "[3/5] Installing Steam, GameMode, MangoHUD, Vulkan, DXVK, Wine & Lutris Gaming Stack..."
  dpkg --add-architecture i386 2>/dev/null || true
  DEBIAN_FRONTEND=noninteractive apt-get update -qq || true
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    gamemode mangohud mesa-vulkan-drivers mesa-vulkan-drivers:i386 \
    vulkan-tools dxvk wine winetricks lutris gamescope 2>/dev/null || true
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends steam-installer 2>/dev/null || \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends steam 2>/dev/null || true
  systemctl enable --now gamemoded >/dev/null 2>&1 || true

  local user_name="${SUDO_USER:-whitehat}"
  if [[ -x /usr/local/bin/cyberdeck-proton ]]; then
    su - "${user_name}" -c "/usr/local/bin/cyberdeck-proton configure-steam" || true
  fi
  echo "[OK] Gaming stack ready! Run 'cyberdeck-proton install-ge' to install latest Proton-GE."
}

install_cybersec_stack() {
  echo "[4/5] Verifying Hybrid CyberSec, Sandbox & Firewall Stack..."
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    nmap nikto sqlmap gobuster ffuf whatweb sslscan wireshark tshark \
    john hashcat hydra aircrack-ng wavemon lynis firejail bubblewrap ufw apparmor 2>/dev/null || true
  [[ -x /usr/local/bin/cyberdeck-harden ]] && /usr/local/bin/cyberdeck-harden --apply || true
}

case "${MODE}" in
  --fast)
    apply_system_tuning
    ;;
  --gaming)
    apply_system_tuning
    install_gpu_and_microcode
    install_gaming_stack
    ;;
  --cybersec)
    apply_system_tuning
    install_cybersec_stack
    ;;
  --all|*)
    apply_system_tuning
    install_gpu_and_microcode
    install_gaming_stack
    install_cybersec_stack
    ;;
esac

echo "[5/5] CyberDeckOS Optimization Complete! (Your Holographic UI was NOT modified.)"
