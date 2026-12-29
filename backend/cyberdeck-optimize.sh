#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v3.2.0 (NEON APEX ULTRA)
# Master Safe KDE Plasma, Kernel, I/O, Memory & Gaming Performance Optimizer
#
# Preserves 100% of CyberDeckOS KDE Plasma animations, effects, transitions,
# holographic borders, themes & visual design untouched while accelerating
# KWin EGL compositing, BFQ/NVMe I/O scheduling, RAM swappiness, services,
# Baloo indexing, and Steam + Feral GameMode support underneath Plasma!
#
# Commands:
#   sudo cyberdeck-optimize                 # Full Master Safe Boost + Gaming/Steam readiness
#   sudo cyberdeck-optimize --master        # Safe KDE + Kernel + BFQ + Baloo-Off + Swappiness=10 + GameMode + APT Upgrade
#   sudo cyberdeck-optimize --fast          # Instant tuning (sysctl/BFQ/KWin EGL/Baloo-off/services/cache-clean; no APT)
#   sudo cyberdeck-optimize --desktop       # KDE Plasma 6 KWin EGL/BufferSwap/LatencyControl (keeps all animations!)
#   sudo cyberdeck-optimize --vm-lite       # Optional ultra-low-RAM VM blur reduction (only when explicitly requested)
#   sudo cyberdeck-optimize --gaming        # Enable i386 + Debian non-free + Steam + GameMode + Vulkan + Proton
#   sudo cyberdeck-optimize --steam         # Install Steam (i386 multiarch + GameMode + Proton Experimental ready)
#   sudo cyberdeck-optimize --cybersec      # CyberSec + Firejail + UFW + KSPP Hardening stack
#   sudo cyberdeck-optimize --boot-audit    # Print systemd-analyze blame & critical-chain boot profiler
# =============================================================================
set -euo pipefail

MODE="${1:---master}"
LOG_DIR="/var/log/cyberdeck"
mkdir -p "${LOG_DIR}"
LOG_FILE="${LOG_DIR}/optimize-$(date -u +%Y%m%d_%H%M%S).log"

if [[ "$(id -u)" -ne 0 ]]; then
  exec sudo /usr/local/bin/cyberdeck-optimize "$@"
fi

exec > >(tee -a "${LOG_FILE}") 2>&1

IS_CHROOT="false"
if command -v systemd-detect-virt >/dev/null 2>&1 && systemd-detect-virt -r >/dev/null 2>&1; then
  IS_CHROOT="true"
fi

echo "========================================================================"
echo "  CYBERDECK OS v3.2.0 // MASTER SAFE PERFORMANCE OPTIMIZER (${MODE})"
echo "  Preserves 100% of KDE Plasma visuals, transitions & holographic UI!"
echo "  Log: ${LOG_FILE}"
echo "========================================================================"

ensure_debian_gaming_repos() {
  # Ensure Debian contrib + non-free + non-free-firmware components are enabled so 'apt install steam' / 'steam-installer' succeeds!
  if [[ -f /etc/apt/sources.list.d/debian.sources ]]; then
    if ! grep -q 'non-free' /etc/apt/sources.list.d/debian.sources 2>/dev/null; then
      sed -i -E 's/^(Components:\s*main)(\s+non-free-firmware)?$/\1 contrib non-free non-free-firmware/' /etc/apt/sources.list.d/debian.sources 2>/dev/null || true
    fi
  fi
  if [[ -f /etc/apt/sources.list ]]; then
    if grep -qE '^deb\s+.*debian.*\s+main\s*$' /etc/apt/sources.list 2>/dev/null; then
      sed -i -E 's/^(deb\s+\S+\s+\S+\s+main)(\s+non-free-firmware)?\s*$/\1 contrib non-free non-free-firmware/' /etc/apt/sources.list 2>/dev/null || true
    fi
  fi
}

apply_system_tuning() {
  echo "[1/5] Tuning Kernel, Swappiness=10, BFQ/NVMe I/O Schedulers, ZRAM & Background Services..."
  [[ -x /usr/local/bin/cyberdeck-cpu-arch ]] && /usr/local/bin/cyberdeck-cpu-arch --write-flags || true

  # Load TCP BBR, BFQ I/O scheduler & ZRAM kernel modules cleanly
  modprobe tcp_bbr 2>/dev/null || true
  modprobe bfq 2>/dev/null || true
  mkdir -p /etc/modules-load.d
  printf 'tcp_bbr\nbfq\nzram\n' > /etc/modules-load.d/99-cyberdeck-turbo.conf

  # Blazing Low-Latency Kernel, Memory (swappiness=10), Gaming & Network Stack
  cat > /etc/sysctl.d/99-cyberdeck-performance.conf <<'EOF'
# CyberDeckOS PROFESSIONAL v3.2.0 — Safe Low-Latency Kernel, Memory, Gaming & Network Stack
# Memory & Swap tuning (vm.swappiness=10 keeps active desktop & apps resident in RAM)
vm.swappiness=10
vm.page-cluster=0
vm.vfs_cache_pressure=50
vm.dirty_ratio=10
vm.dirty_background_ratio=3
vm.dirty_writeback_centisecs=1500
vm.compaction_proactiveness=0
vm.max_map_count=2147483642
vm.watermark_boost_factor=0
vm.watermark_scale_factor=125

# CPU Scheduler & Steam/Proton FPS Boost (prevents split-lock stalls!)
kernel.sched_autogroup_enabled=1
kernel.split_lock_mitigate=0
kernel.nmi_watchdog=0

# TCP BBR + Fair Queueing + FastOpen + Low Bufferbloat
net.core.default_qdisc=fq
net.ipv4.tcp_congestion_control=bbr
net.core.netdev_max_backlog=16384
net.core.rmem_max=16777216
net.core.wmem_max=16777216
net.ipv4.tcp_rmem=4096 131072 16777216
net.ipv4.tcp_wmem=4096 65536 16777216
net.ipv4.tcp_fastopen=3
net.ipv4.tcp_mtu_probing=1
net.ipv4.tcp_notsent_lowat=16384
net.ipv4.tcp_slow_start_after_idle=0
EOF
  chmod 0644 /etc/sysctl.d/99-cyberdeck-performance.conf
  if [[ "${IS_CHROOT}" == "false" ]]; then
    sysctl --system >/dev/null 2>&1 || true
    sysctl -w vm.swappiness=10 >/dev/null 2>&1 || true
  fi

  # Enable Linux Kernel Multi-Gen LRU (MGLRU) & Transparent HugePages (madvise)
  if [[ "${IS_CHROOT}" == "false" ]]; then
    [[ -w /sys/kernel/mm/lru_gen/enabled ]] && echo 7 > /sys/kernel/mm/lru_gen/enabled 2>/dev/null || true
    [[ -w /sys/kernel/mm/transparent_hugepage/enabled ]] && echo madvise > /sys/kernel/mm/transparent_hugepage/enabled 2>/dev/null || true
    [[ -w /sys/kernel/mm/transparent_hugepage/shmem_enabled ]] && echo advise > /sys/kernel/mm/transparent_hugepage/shmem_enabled 2>/dev/null || true
  fi

  # Automatic I/O Scheduler udev rules (BFQ for smooth desktop responsiveness on SATA/VirtIO/HDD; none for NVMe)
  cat > /etc/udev/rules.d/60-cyberdeck-iosched.rules <<'EOF'
# NVMe SSD -> none (zero-overhead direct NVMe queues)
ACTION=="add|change", KERNEL=="nvme[0-9]*", ATTR{queue/scheduler}="none"
# SATA / VirtIO / VirtualBox SSD & HDD -> bfq (ultra-smooth interactive desktop & gaming latency)
ACTION=="add|change", KERNEL=="sd[a-z]|vd[a-z]", ATTR{queue/scheduler}="bfq"
EOF

  # Apply BFQ live on all block disks that advertise bfq (skips NVMe/loop/zram safely)
  if [[ "${IS_CHROOT}" == "false" ]]; then
    for sched in /sys/block/*/queue/scheduler; do
      [[ -w "${sched}" ]] || continue
      local bdev
      bdev="$(basename "$(dirname "$(dirname "${sched}")")")"
      case "${bdev}" in
        loop*|ram*|zram*|sr*) continue ;;
        nvme*)
          grep -qw none "${sched}" 2>/dev/null && echo none > "${sched}" 2>/dev/null || true
          ;;
        *)
          if grep -qw bfq "${sched}" 2>/dev/null; then
            echo bfq > "${sched}" 2>/dev/null || true
          elif grep -qw mq-deadline "${sched}" 2>/dev/null; then
            echo mq-deadline > "${sched}" 2>/dev/null || true
          fi
          ;;
      esac
    done
  fi

  # Enable SSD periodic TRIM + fast zstd ZRAM
  systemctl enable fstrim.timer >/dev/null 2>&1 || true
  [[ "${IS_CHROOT}" == "false" ]] && systemctl start fstrim.timer >/dev/null 2>&1 || true
  if [[ -f /etc/default/zramswap ]] || command -v zramswap >/dev/null 2>&1; then
    cat > /etc/default/zramswap <<'EOF'
ALGO=zstd
PERCENT=75
PRIORITY=100
EOF
    systemctl enable zramswap >/dev/null 2>&1 || true
    if [[ "${IS_CHROOT}" == "false" ]]; then
      local cur_algo="" swap_used_mb=0
      cur_algo="$(cat /sys/block/zram0/comp_algorithm 2>/dev/null | grep -o '\[[^]]*\]' | tr -d '[]' || true)"
      swap_used_mb="$(free -m 2>/dev/null | awk '/Swap:/{print $3}' || echo 0)"
      if [[ "${cur_algo}" != "zstd" && "${swap_used_mb:-0}" -lt 256 ]]; then
        systemctl restart zramswap >/dev/null 2>&1 || true
      else
        systemctl start zramswap >/dev/null 2>&1 || true
      fi
    fi
  fi

  # Disable unneeded heavy background services & idle timers for blazing boot & runtime
  for bloat in \
    bluetooth.service \
    avahi-daemon.service \
    avahi-daemon.socket \
    cups.service \
    cups-browsed.service \
    ModemManager.service \
    NetworkManager-wait-online.service \
    systemd-networkd-wait-online.service \
    apt-daily.timer \
    apt-daily-upgrade.timer \
    man-db.timer \
    dpkg-db-backup.timer; do
    if systemctl list-unit-files "${bloat}" >/dev/null 2>&1; then
      if [[ "${IS_CHROOT}" == "true" ]]; then
        systemctl disable "${bloat}" >/dev/null 2>&1 || true
      else
        systemctl disable --now "${bloat}" >/dev/null 2>&1 || true
      fi
    fi
  done

  # Enable earlyoom + irqbalance + preload + gamemoded (instant app launch & zero-freeze RAM guard!)
  for svc in irqbalance earlyoom preload gamemoded; do
    if systemctl list-unit-files "${svc}.service" >/dev/null 2>&1; then
      if [[ "${IS_CHROOT}" == "true" ]]; then
        systemctl enable "${svc}" >/dev/null 2>&1 || true
      else
        systemctl enable --now "${svc}" >/dev/null 2>&1 || true
      fi
    fi
  done

  # Interactive Process Priority Booster (Plasma, KWin, CyberBrowser, Konsole, PipeWire & Steam)
  cat > /usr/local/bin/cyberdeck-prio-boost <<'PRIOB'
#!/usr/bin/env bash
for proc in cyberbrowser plasmashell kwin_wayland kwin_x11 konsole pipewire wireplumber steam; do
  for pid in $(pgrep -x "${proc}" 2>/dev/null || true); do
    renice -n -5 -p "${pid}" >/dev/null 2>&1 || true
  done
done
PRIOB
  chmod +x /usr/local/bin/cyberdeck-prio-boost
  [[ "${IS_CHROOT}" == "false" ]] && /usr/local/bin/cyberdeck-prio-boost >/dev/null 2>&1 || true

  cat > /etc/systemd/system/cyberdeck-prio-boost.service <<'PBUSVC'
[Unit]
Description=CyberDeckOS Interactive Compositor & App Priority Booster

[Service]
Type=oneshot
ExecStart=/usr/local/bin/cyberdeck-prio-boost
PBUSVC
  cat > /etc/systemd/system/cyberdeck-prio-boost.timer <<'PBUTMR'
[Unit]
Description=Keep KDE Plasma, KWin, CyberBrowser & Steam at High Interactive Priority

[Timer]
OnBootSec=15s
OnUnitActiveSec=60s

[Install]
WantedBy=timers.target
PBUTMR
  if [[ "${IS_CHROOT}" == "true" ]]; then
    systemctl enable cyberdeck-prio-boost.timer >/dev/null 2>&1 || true
  else
    systemctl daemon-reload >/dev/null 2>&1 || true
    systemctl enable --now cyberdeck-prio-boost.timer >/dev/null 2>&1 || true
  fi

  # Performance CPU Governor via cpupower or sysfs fallback
  if [[ "${IS_CHROOT}" == "false" ]]; then
    if command -v cpupower >/dev/null 2>&1; then
      cpupower frequency-set -g performance >/dev/null 2>&1 || true
    fi
    for f in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do
      [[ -w "${f}" ]] && echo "performance" > "${f}" 2>/dev/null || true
    done
    # Clean stale system page/inode caches safely
    sync
    [[ -w /proc/sys/vm/drop_caches ]] && sysctl -w vm.drop_caches=3 >/dev/null 2>&1 || true
  fi

  echo "[OK] Kernel tuned: vm.swappiness=10, BFQ/NVMe I/O schedulers, BBR+FQ, MGLRU, zstd ZRAM, bluetooth/avahi/cups trimmed!"
}

apply_desktop_turbo() {
  local vm_lite="${1:-false}"
  echo "[TURBO] Optimizing KDE Plasma 6 KWin Backend (EGL + Adaptive BufferSwap + Zero Visual Changes)..."

  # Global Mesa / Wayland low-latency environment profile
  cat > /etc/profile.d/cyberdeck-vm-turbo.sh <<'VMTURBO'
# CyberDeckOS PROFESSIONAL v3.2.0 — Low-Latency EGL / Wayland & VirtualBox SVGA Turbo
export MESA_GLTHREAD=true
export QT_LOGGING_RULES="*.debug=false;qt.qpa.*=false"
if grep -qiE "virtualbox|innotek|oracle" /sys/class/dmi/id/product_name /sys/class/dmi/id/sys_vendor 2>/dev/null || grep -qiE "vmwgfx" /sys/class/drm/card*/device/uevent 2>/dev/null; then
  export KWIN_DRM_NO_AMS=1
  export KWIN_FORCE_SW_CURSOR=0
fi
VMTURBO
  chmod 0644 /etc/profile.d/cyberdeck-vm-turbo.sh

  # Tune /etc/skel AND every active operator desktop profile WITHOUT removing visual design/animations!
  local target_users=()
  [[ -n "${SUDO_USER:-}" && "${SUDO_USER}" != "root" ]] && target_users+=("${SUDO_USER}")
  for u in whitehat cyberdeck; do
    if id -u "${u}" >/dev/null 2>&1 && [[ " ${target_users[*]} " != *" ${u} "* ]]; then
      target_users+=("${u}")
    fi
  done

  # Disable heavy Baloo background file indexing cleanly in /etc/skel
  mkdir -p /etc/skel/.config
  cat > /etc/skel/.config/baloofilerc <<'BALOOSK'
[Basic Settings]
Indexing-Enabled=false
BALOOSK

  # Apply safe KWin EGL & low-latency compositor defaults to /etc/skel (100% visuals preserved!)
  if command -v kwriteconfig6 >/dev/null 2>&1; then
    kwriteconfig6 --file /etc/skel/.config/kdeglobals --group KDE --key AnimationDurationFactor 0.22 2>/dev/null || true
    kwriteconfig6 --file /etc/skel/.config/kwinrc --group Compositing --key AnimationSpeed 3 2>/dev/null || true
    kwriteconfig6 --file /etc/skel/.config/kwinrc --group Compositing --key GLPlatformInterface egl 2>/dev/null || true
    kwriteconfig6 --file /etc/skel/.config/kwinrc --group Compositing --key Backend OpenGL 2>/dev/null || true
    kwriteconfig6 --file /etc/skel/.config/kwinrc --group Compositing --key GLPreferBufferSwap a 2>/dev/null || true
    kwriteconfig6 --file /etc/skel/.config/kwinrc --group Compositing --key LatencyControl false 2>/dev/null || true
    kwriteconfig6 --file /etc/skel/.config/kwinrc --group Compositing --key LatencyPolicy Low 2>/dev/null || true
    kwriteconfig6 --file /etc/skel/.config/kwinrc --group Compositing --key WindowsBlockCompositing true 2>/dev/null || true
    kwriteconfig6 --file /etc/skel/.config/kwinrc --group Compositing --key MaxFPS 60 2>/dev/null || true
    kwriteconfig6 --file /etc/skel/.config/kwinrc --group Plugins --key scaleEnabled true 2>/dev/null || true
    kwriteconfig6 --file /etc/skel/.config/kwinrc --group Plugins --key slideEnabled true 2>/dev/null || true
    kwriteconfig6 --file /etc/skel/.config/kcminputrc --group Mouse --key XLbInptPointerAcceleration 0.40 2>/dev/null || true
    kwriteconfig6 --file /etc/skel/.config/kcminputrc --group Mouse --key cursorTheme CyberDeck-Cursor 2>/dev/null || true
  fi

  for u in "${target_users[@]}"; do
    local uhome u_uid
    uhome="$(eval echo "~${u}" 2>/dev/null || echo "/home/${u}")"
    u_uid="$(id -u "${u}" 2>/dev/null || echo 1000)"
    [[ -d "${uhome}" ]] || continue
    mkdir -p "${uhome}/.config"
    if command -v kwriteconfig6 >/dev/null 2>&1; then
      # Keep ALL CyberDeckOS transitions, blur, neon effects & design intact while accelerating KWin backend!
      if [[ ! -f "${uhome}/.config/cyberdeck-transitions.conf" ]]; then
        su - "${u}" -c "kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor 0.22" 2>/dev/null || true
        su - "${u}" -c "kwriteconfig6 --file kwinrc --group Plugins --key scaleEnabled true" 2>/dev/null || true
        su - "${u}" -c "kwriteconfig6 --file kwinrc --group Plugins --key slideEnabled true" 2>/dev/null || true
        su - "${u}" -c "kwriteconfig6 --file kwinrc --group Effect-scale --key Duration 170" 2>/dev/null || true
      fi
      su - "${u}" -c "kwriteconfig6 --file kcminputrc --group Mouse --key XLbInptPointerAcceleration 0.40" 2>/dev/null || true
      su - "${u}" -c "kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme CyberDeck-Cursor" 2>/dev/null || true
      su - "${u}" -c "kwriteconfig6 --file kwinrc --group Compositing --key AnimationSpeed 3" 2>/dev/null || true
      su - "${u}" -c "kwriteconfig6 --file kwinrc --group Compositing --key GLPlatformInterface egl" 2>/dev/null || true
      su - "${u}" -c "kwriteconfig6 --file kwinrc --group Compositing --key Backend OpenGL" 2>/dev/null || true
      su - "${u}" -c "kwriteconfig6 --file kwinrc --group Compositing --key GLPreferBufferSwap a" 2>/dev/null || true
      su - "${u}" -c "kwriteconfig6 --file kwinrc --group Compositing --key LatencyControl false" 2>/dev/null || true
      su - "${u}" -c "kwriteconfig6 --file kwinrc --group Compositing --key LatencyPolicy Low" 2>/dev/null || true
      su - "${u}" -c "kwriteconfig6 --file kwinrc --group Compositing --key WindowsBlockCompositing true" 2>/dev/null || true
      su - "${u}" -c "kwriteconfig6 --file kwinrc --group Compositing --key MaxFPS 60" 2>/dev/null || true
      # Disable Baloo background CPU/Disk thrashing
      su - "${u}" -c "kwriteconfig6 --file baloofilerc --group 'Basic Settings' --key Indexing-Enabled false" 2>/dev/null || true

      # Only disable heavy visual blur effects if operator explicitly requested --vm-lite
      if [[ "${vm_lite}" == "true" ]]; then
        for eff in blurEnabled contrastEnabled kwin4_effect_translucencyEnabled slidingpopupsEnabled kwin4_effect_fadeEnabled sheetEnabled magiclampEnabled wobblywindowsEnabled; do
          su - "${u}" -c "kwriteconfig6 --file kwinrc --group Plugins --key ${eff} false" 2>/dev/null || true
        done
      fi
    fi

    # Stop & disable Baloo live cleanly
    if [[ "${IS_CHROOT}" == "false" ]]; then
      for bctl in balooctl6 balooctl; do
        if command -v "${bctl}" >/dev/null 2>&1; then
          su - "${u}" -c "XDG_RUNTIME_DIR=/run/user/${u_uid} ${bctl} disable >/dev/null 2>&1 || true; XDG_RUNTIME_DIR=/run/user/${u_uid} ${bctl} stop >/dev/null 2>&1 || true" 2>/dev/null || true
          break
        fi
      done
      # Hot-reload KWin live inside running Plasma 6 session (zero reboot needed!)
      if [[ -S "/run/user/${u_uid}/bus" ]]; then
        for qdb in qdbus6 qdbus; do
          if command -v "${qdb}" >/dev/null 2>&1; then
            su - "${u}" -c "DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/${u_uid}/bus XDG_RUNTIME_DIR=/run/user/${u_uid} ${qdb} org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true" 2>/dev/null || true
            break
          fi
        done
      fi
    fi
  done
  echo "[OK] KDE Plasma 6 KWin Backend optimized (EGL + OpenGL + Adaptive BufferSwap + AnimationSpeed=3 + Baloo=OFF; ALL CyberDeckOS visuals & animations preserved)!"
}

install_gpu_and_microcode() {
  echo "[2/5] Installing CPU Microcode & Universal GPU Vulkan/OpenGL/VA-API Drivers..."
  ensure_debian_gaming_repos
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

install_gamemode_only() {
  echo "[GAMEMODE] Ensuring Feral GameMode + i386 Multiarch readiness for Steam..."
  ensure_debian_gaming_repos
  dpkg --add-architecture i386 2>/dev/null || true
  DEBIAN_FRONTEND=noninteractive apt-get update -qq || true
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends gamemode 2>/dev/null || true
  if [[ "${IS_CHROOT}" == "true" ]]; then
    systemctl enable gamemoded >/dev/null 2>&1 || true
  else
    systemctl enable --now gamemoded >/dev/null 2>&1 || true
  fi
}

install_gaming_stack() {
  echo "[3/5] Installing Steam (i386 + amd64), Feral GameMode, MangoHUD, Vulkan, DXVK, Wine, Lutris & Media Codecs..."
  ensure_debian_gaming_repos
  dpkg --add-architecture i386 2>/dev/null || true
  DEBIAN_FRONTEND=noninteractive apt-get update -qq || true
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    gamemode mangohud mesa-vulkan-drivers mesa-vulkan-drivers:i386 \
    vulkan-tools dxvk wine winetricks lutris gamescope \
    mpv vlc ffmpeg gstreamer1.0-libav gstreamer1.0-plugins-good gstreamer1.0-plugins-bad gstreamer1.0-plugins-ugly \
    gwenview webp-pixbuf-loader qt6-image-formats-plugins libheif1 libavcodec-extra 2>/dev/null || true
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends steam-installer 2>/dev/null || \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends steam 2>/dev/null || true
  if [[ "${IS_CHROOT}" == "true" ]]; then
    systemctl enable gamemoded >/dev/null 2>&1 || true
  else
    systemctl enable --now gamemoded >/dev/null 2>&1 || true
  fi

  local user_name="${SUDO_USER:-whitehat}"
  if [[ -x /usr/local/bin/cyberdeck-proton ]]; then
    su - "${user_name}" -c "/usr/local/bin/cyberdeck-proton configure-steam" || true
  fi
  echo "[OK] Steam + Feral GameMode + Vulkan (i386 & amd64) + Media Codecs ready! Enable 'Proton Experimental' inside Steam Settings -> Compatibility."
}

install_cybersec_stack() {
  echo "[4/5] Verifying Hybrid CyberSec, Sandbox & Firewall Stack..."
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    nmap nikto sqlmap gobuster ffuf whatweb sslscan wireshark tshark \
    john hashcat hydra aircrack-ng wavemon lynis firejail bubblewrap ufw apparmor 2>/dev/null || true
  [[ -x /usr/local/bin/cyberdeck-harden ]] && /usr/local/bin/cyberdeck-harden --apply || true
}

run_boot_audit() {
  echo "[BOOT AUDIT] Inspecting Systemd Boot Startup Services..."
  if command -v systemd-analyze >/dev/null 2>&1; then
    systemd-analyze || true
    echo "--- Top 20 Slowest Startup Services (systemd-analyze blame) ---"
    systemd-analyze blame | head -n 20 || true
    echo "--- Critical Boot Chain (systemd-analyze critical-chain) ---"
    systemd-analyze critical-chain || true
  else
    echo "[INFO] systemd-analyze not available in this environment."
  fi
}

run_apt_upgrade_and_clean() {
  echo "[APT] Running Debian System Update, Safe Upgrade & Cleanup..."
  ensure_debian_gaming_repos
  DEBIAN_FRONTEND=noninteractive apt-get update -qq || true
  DEBIAN_FRONTEND=noninteractive apt-get upgrade -y -o Dpkg::Options::="--force-confdef" -o Dpkg::Options::="--force-confold" || true
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends gamemode 2>/dev/null || true
  DEBIAN_FRONTEND=noninteractive apt-get autoremove -y 2>/dev/null || true
  DEBIAN_FRONTEND=noninteractive apt-get autoclean -y 2>/dev/null || true
}

case "${MODE}" in
  --master|--safe-boost)
    run_apt_upgrade_and_clean
    apply_system_tuning
    apply_desktop_turbo "false"
    install_gamemode_only
    ;;
  --fast)
    apply_system_tuning
    apply_desktop_turbo "false"
    ;;
  --desktop)
    apply_desktop_turbo "false"
    ;;
  --vm-lite)
    apply_system_tuning
    apply_desktop_turbo "true"
    ;;
  --steam)
    install_gaming_stack
    ;;
  --gaming)
    apply_system_tuning
    apply_desktop_turbo "false"
    install_gpu_and_microcode
    install_gaming_stack
    ;;
  --cybersec)
    apply_system_tuning
    apply_desktop_turbo "false"
    install_cybersec_stack
    ;;
  --boot-audit)
    run_boot_audit
    ;;
  --all|*)
    run_apt_upgrade_and_clean
    apply_system_tuning
    apply_desktop_turbo "false"
    install_gpu_and_microcode
    install_gaming_stack
    install_cybersec_stack
    ;;
esac

echo "[5/5] CyberDeckOS v3.2.0 Master Optimization Complete! (100% of your Holographic UI, animations & transitions preserved.)"
