#!/usr/bin/env bash
# =============================================================================
# cyberdeckos-ultra-optimize.sh — CyberDeckOS v3.2.0 Ultra CyberSec & Forensics Optimizer
# Accelerates CPU, Memory/ZRAM, BFQ/NVMe Disk I/O, Packet-Capture Network Stack,
# and Performance-Safe AppArmor Hardening WITHOUT altering KDE Plasma visuals!
# =============================================================================
set -euo pipefail

if [[ "$(id -u)" -ne 0 ]]; then
  exec sudo "$0" "$@"
fi

IS_CHROOT="false"
if command -v systemd-detect-virt >/dev/null 2>&1 && systemd-detect-virt -r >/dev/null 2>&1; then
  IS_CHROOT="true"
fi

echo "========================================================================"
echo "  CYBERDECK OS v3.2.0 // ULTRA CYBERSEC & FORENSICS OPTIMIZER"
echo "  (Preserves 100% of KDE Plasma visuals, themes & animations)"
echo "========================================================================"

### 1. SYSTEM UPDATE ###
if [[ "${1:-}" != "--no-apt" ]]; then
  echo "[1/7] Updating Debian packages..."
  DEBIAN_FRONTEND=noninteractive apt-get update -qq || true
  DEBIAN_FRONTEND=noninteractive apt-get upgrade -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confold" || true
fi

### 2. CPU PERFORMANCE GOVERNOR ###
echo "[2/7] Setting CPU governor to performance..."
if [[ "${IS_CHROOT}" == "false" ]]; then
  command -v cpupower >/dev/null 2>&1 && cpupower frequency-set -g performance >/dev/null 2>&1 || true
  for cpu in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do
    [[ -w "${cpu}" ]] && echo performance > "${cpu}" 2>/dev/null || true
  done
fi

### 3. MEMORY & ZRAM MANAGEMENT ###
echo "[3/7] Optimizing memory (swappiness=10, vfs_cache_pressure=50) & ZRAM..."
cat > /etc/sysctl.d/99-cyberdeck-ultra.conf <<'EOF'
# CyberDeckOS Ultra CyberSec, Forensics & Packet-Analysis Kernel Tuning
vm.swappiness=10
vm.vfs_cache_pressure=50
vm.dirty_ratio=10
vm.dirty_background_ratio=3
vm.max_map_count=2147483642
net.core.rmem_max=16777216
net.core.wmem_max=16777216
net.core.netdev_max_backlog=16384
net.ipv4.tcp_fastopen=3
net.core.default_qdisc=fq
net.ipv4.tcp_congestion_control=bbr
EOF
chmod 0644 /etc/sysctl.d/99-cyberdeck-ultra.conf
if [[ "${IS_CHROOT}" == "false" ]]; then
  sysctl --system >/dev/null 2>&1 || true
  sysctl -w vm.swappiness=10 vm.vfs_cache_pressure=50 net.core.rmem_max=16777216 net.core.wmem_max=16777216 net.ipv4.tcp_fastopen=3 >/dev/null 2>&1 || true
fi

if [[ "${1:-}" != "--no-apt" ]]; then
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends zram-tools htop iotop sysstat 2>/dev/null || true
fi
cat > /etc/default/zramswap <<'EOF'
ALGO=zstd
PERCENT=50
PRIORITY=100
EOF
if [[ "${IS_CHROOT}" == "true" ]]; then
  systemctl enable zramswap >/dev/null 2>&1 || true
else
  systemctl enable --now zramswap >/dev/null 2>&1 || true
  systemctl restart zramswap >/dev/null 2>&1 || true
fi

### 4. DISK I/O OPTIMIZATION (BFQ FOR DESKTOP/FORENSICS, NONE FOR NVME) ###
echo "[4/7] Configuring BFQ / NVMe Disk I/O Schedulers..."
modprobe bfq 2>/dev/null || true
cat > /etc/udev/rules.d/60-cyberdeck-iosched.rules <<'EOF'
ACTION=="add|change", KERNEL=="nvme[0-9]*", ATTR{queue/scheduler}="none"
ACTION=="add|change", KERNEL=="sd[a-z]|vd[a-z]", ATTR{queue/scheduler}="bfq"
EOF
if [[ "${IS_CHROOT}" == "false" ]]; then
  for sched in /sys/block/*/queue/scheduler; do
    [[ -w "${sched}" ]] || continue
    bdev="$(basename "$(dirname "$(dirname "${sched}")")")"
    case "${bdev}" in
      loop*|ram*|zram*|sr*) continue ;;
      nvme*) grep -qw none "${sched}" 2>/dev/null && echo none > "${sched}" 2>/dev/null || true ;;
      *) grep -qw bfq "${sched}" 2>/dev/null && echo bfq > "${sched}" 2>/dev/null || true ;;
    esac
  done
fi

### 5. DISABLE UNNEEDED BACKGROUND SERVICES ###
echo "[5/7] Trimming unneeded background services (bluetooth, cups, avahi-daemon)..."
for svc in bluetooth.service cups.service cups-browsed.service avahi-daemon.service avahi-daemon.socket ModemManager.service; do
  if systemctl list-unit-files "${svc}" >/dev/null 2>&1; then
    if [[ "${IS_CHROOT}" == "true" ]]; then
      systemctl disable "${svc}" >/dev/null 2>&1 || true
    else
      systemctl disable --now "${svc}" >/dev/null 2>&1 || true
    fi
  fi
done

### 6. PERFORMANCE-SAFE APPARMOR HARDENING & KDE BACKEND TUNING ###
echo "[6/7] Installing & enforcing performance-safe AppArmor profiles..."
if [[ "${1:-}" != "--no-apt" ]]; then
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends apparmor apparmor-utils 2>/dev/null || true
fi
if [[ "${IS_CHROOT}" == "true" ]]; then
  systemctl enable apparmor >/dev/null 2>&1 || true
else
  systemctl enable --now apparmor >/dev/null 2>&1 || true
  if command -v aa-enforce >/dev/null 2>&1 && [[ -d /etc/apparmor.d ]]; then
    # Enforce standard system service profiles cleanly without failing on directory entries or local overrides
    for prof in /etc/apparmor.d/usr.* /etc/apparmor.d/sbin.*; do
      [[ -f "${prof}" ]] && aa-enforce "${prof}" >/dev/null 2>&1 || true
    done
  fi
fi

# Also apply safe KDE Plasma KWin EGL backend tweaks without changing a single visual or animation!
[[ -x /usr/local/bin/cyberdeck-optimize ]] && /usr/local/bin/cyberdeck-optimize --desktop || true

### 7. CLEANUP ###
echo "[7/7] Cleaning package caches..."
if [[ "${1:-}" != "--no-apt" ]]; then
  DEBIAN_FRONTEND=noninteractive apt-get autoremove -y >/dev/null 2>&1 || true
  DEBIAN_FRONTEND=noninteractive apt-get autoclean -y >/dev/null 2>&1 || true
fi

echo "[DONE] CyberDeckOS Ultra CyberSec & Forensics Optimization Complete! (Monitor live with: vmstat 1, htop, sudo iotop)"
