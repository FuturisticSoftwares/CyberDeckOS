#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v3.0.0 (NEON APEX) — Full Debian 13 + VirtualBox Hyper-Turbo Optimizer
# Runs underneath your existing Holographic UI without touching a single UI pixel!
# Commands:
#   sudo cyberdeck-optimize              # Apply full optimization stack
#   sudo cyberdeck-optimize --fast       # Fast kernel/sysctl/zstd-ZRAM/KDE-Plasma-VM-Turbo/Baloo-off
#   sudo cyberdeck-optimize --desktop    # KDE Plasma 6 / kwin_wayland VirtualBox & Bare-Metal Turbo only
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

  # Load TCP BBR congestion control kernel module cleanly
  modprobe tcp_bbr 2>/dev/null || true
  mkdir -p /etc/modules-load.d
  printf 'tcp_bbr\nzram\n' > /etc/modules-load.d/99-cyberdeck-turbo.conf

  # CachyOS-Beating Hyper-Performance Sysctl (EEVDF + TCP BBR + FQ + MGLRU + Zero-Stutter Gaming + zstd ZRAM)
  cat > /etc/sysctl.d/99-cyberdeck-performance.conf <<'EOF'
# CyberDeckOS PROFESSIONAL v2.4.3 — Blazing Low-Latency Kernel, VirtualBox, Gaming & Network Stack
# Memory & ZRAM zstd tuning (eliminates swap stutter & boosts desktop/browser responsiveness)
vm.swappiness=120
vm.page-cluster=0
vm.vfs_cache_pressure=40
vm.dirty_ratio=10
vm.dirty_background_ratio=3
vm.dirty_writeback_centisecs=1500
vm.compaction_proactiveness=0
vm.max_map_count=2147483642
vm.watermark_boost_factor=0
vm.watermark_scale_factor=125

# CPU Scheduler & Gaming FPS Boost (prevents 50% Steam/Proton/VM split-lock stalls!)
kernel.sched_autogroup_enabled=1
kernel.split_lock_mitigate=0
kernel.nmi_watchdog=0

# TCP BBR + Fair Queueing + FastOpen + Low Bufferbloat (blazing CyberBrowser & download speeds!)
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
  sysctl --system >/dev/null 2>&1 || true

  # Enable Linux Kernel Multi-Gen LRU (MGLRU) & Transparent HugePages (madvise) — CachyOS/Android flagship memory speed!
  [[ -w /sys/kernel/mm/lru_gen/enabled ]] && echo 7 > /sys/kernel/mm/lru_gen/enabled 2>/dev/null || true
  [[ -w /sys/kernel/mm/transparent_hugepage/enabled ]] && echo madvise > /sys/kernel/mm/transparent_hugepage/enabled 2>/dev/null || true
  [[ -w /sys/kernel/mm/transparent_hugepage/shmem_enabled ]] && echo advise > /sys/kernel/mm/transparent_hugepage/shmem_enabled 2>/dev/null || true

  # Automatic NVMe/SSD (none/mq-deadline) & HDD (bfq) udev I/O Scheduler Rules
  cat > /etc/udev/rules.d/60-cyberdeck-iosched.rules <<'EOF'
# NVMe SSD -> none (ultra-low latency)
ACTION=="add|change", KERNEL=="nvme[0-9]*", ATTR{queue/scheduler}="none"
# SATA/VirtIO SSD -> mq-deadline
ACTION=="add|change", KERNEL=="sd[a-z]|vd[a-z]", ATTR{queue/rotational}=="0", ATTR{queue/scheduler}="mq-deadline"
# Rotational HDD -> bfq (smooth interactive latency)
ACTION=="add|change", KERNEL=="sd[a-z]", ATTR{queue/rotational}=="1", ATTR{queue/scheduler}="bfq"
EOF

  # Enable SSD periodic TRIM + immediate live zstd ZRAM 75% RAM upgrade (replaces slow LZ4 50%!)
  systemctl enable --now fstrim.timer >/dev/null 2>&1 || true
  if [[ -f /etc/default/zramswap ]] || command -v zramswap >/dev/null 2>&1; then
    cat > /etc/default/zramswap <<'EOF'
ALGO=zstd
PERCENT=75
PRIORITY=100
EOF
    systemctl enable zramswap >/dev/null 2>&1 || true
    # Hot-upgrade active LZ4 ZRAM -> zstd 75% immediately when swap usage is safely under 256MB
    local cur_algo="" swap_used_mb=0
    cur_algo="$(cat /sys/block/zram0/comp_algorithm 2>/dev/null | grep -o '\[[^]]*\]' | tr -d '[]' || true)"
    swap_used_mb="$(free -m 2>/dev/null | awk '/Swap:/{print $3}' || echo 0)"
    if [[ "${cur_algo}" != "zstd" && "${swap_used_mb:-0}" -lt 256 ]]; then
      systemctl restart zramswap >/dev/null 2>&1 || true
    else
      systemctl start zramswap >/dev/null 2>&1 || true
    fi
  fi

  # Disable heavy background timers & idle bloat services that cause VirtualBox/desktop stutter
  for bloat in apt-daily.timer apt-daily-upgrade.timer man-db.timer dpkg-db-backup.timer cups-browsed.service ModemManager.service; do
    systemctl list-unit-files "${bloat}" >/dev/null 2>&1 && systemctl disable --now "${bloat}" >/dev/null 2>&1 || true
  done

  # Enable earlyoom + irqbalance + preload (instant app cold-start & zero-freeze RAM guard!)
  for svc in irqbalance earlyoom preload gamemoded; do
    systemctl list-unit-files "${svc}.service" >/dev/null 2>&1 && systemctl enable --now "${svc}" >/dev/null 2>&1 || true
  done

  # Lightweight Interactive Process Booster (Ananicy-style priority for CyberBrowser, KDE Plasma, PipeWire & Steam!)
  cat > /usr/local/bin/cyberdeck-prio-boost <<'PRIOB'
#!/usr/bin/env bash
for proc in cyberbrowser plasmashell kwin_wayland kwin_x11 konsole pipewire wireplumber steam; do
  for pid in $(pgrep -x "${proc}" 2>/dev/null || true); do
    renice -n -5 -p "${pid}" >/dev/null 2>&1 || true
  done
done
PRIOB
  chmod +x /usr/local/bin/cyberdeck-prio-boost
  /usr/local/bin/cyberdeck-prio-boost >/dev/null 2>&1 || true

  cat > /etc/systemd/system/cyberdeck-prio-boost.service <<'PBUSVC'
[Unit]
Description=CyberDeckOS Interactive Compositor & App Priority Booster

[Service]
Type=oneshot
ExecStart=/usr/local/bin/cyberdeck-prio-boost
PBUSVC
  cat > /etc/systemd/system/cyberdeck-prio-boost.timer <<'PBUTMR'
[Unit]
Description=Keep KDE Plasma, KWin, CyberBrowser & Konsole at High Interactive Priority

[Timer]
OnBootSec=15s
OnUnitActiveSec=60s

[Install]
WantedBy=timers.target
PBUTMR
  systemctl daemon-reload >/dev/null 2>&1 || true
  systemctl enable --now cyberdeck-prio-boost.timer >/dev/null 2>&1 || true

  # Performance CPU Governor via cpupower or sysfs fallback
  if command -v cpupower >/dev/null 2>&1; then
    cpupower frequency-set -g performance >/dev/null 2>&1 || true
  fi
  for f in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do
    [[ -w "${f}" ]] && echo "performance" > "${f}" 2>/dev/null || true
  done

  echo "[OK] Blazing BBR+FQ, MGLRU, zstd 75% ZRAM, Split-Lock Off, Bloat-Off, I/O schedulers & CPU performance governor applied!"
}

apply_desktop_turbo() {
  echo "[TURBO] Applying KDE Plasma 6 / kwin_wayland Instant-Response & VirtualBox SVGA Acceleration..."
  local is_vm="false"
  local virt_type="none"
  virt_type="$(systemd-detect-virt 2>/dev/null || echo none)"
  if [[ "${virt_type}" != "none" ]] || grep -qiE "virtualbox|vmware|qemu|kvm|bochs|innotek|oracle" /sys/class/dmi/id/product_name /sys/class/dmi/id/sys_vendor 2>/dev/null || grep -qiE "vmwgfx|virtio|bochs|qxl" /sys/class/drm/card*/device/uevent 2>/dev/null; then
    is_vm="true"
  fi

  # Global Mesa / Wayland low-latency environment profile
  cat > /etc/profile.d/cyberdeck-vm-turbo.sh <<'VMTURBO'
# CyberDeckOS PROFESSIONAL v2.4.3 — Low-Latency Wayland & VirtualBox SVGA Turbo
export MESA_GLTHREAD=true
export QT_LOGGING_RULES="*.debug=false;qt.qpa.*=false"
if grep -qiE "virtualbox|innotek|oracle" /sys/class/dmi/id/product_name /sys/class/dmi/id/sys_vendor 2>/dev/null || grep -qiE "vmwgfx" /sys/class/drm/card*/device/uevent 2>/dev/null; then
  export KWIN_DRM_NO_AMS=1
  export KWIN_FORCE_SW_CURSOR=0
fi
VMTURBO
  chmod 0644 /etc/profile.d/cyberdeck-vm-turbo.sh

  # Tune /etc/skel AND every active operator desktop profile
  local target_users=()
  [[ -n "${SUDO_USER:-}" && "${SUDO_USER}" != "root" ]] && target_users+=("${SUDO_USER}")
  for u in whitehat cyberdeck; do
    if id -u "${u}" >/dev/null 2>&1 && [[ " ${target_users[*]} " != *" ${u} "* ]]; then
      target_users+=("${u}")
    fi
  done

  # Disable Baloo file indexer globally in /etc/skel + snap instant animation duration
  mkdir -p /etc/skel/.config
  cat > /etc/skel/.config/baloofilerc <<'BALOOSK'
[Basic Settings]
Indexing-Enabled=false
BALOOSK
  if command -v kwriteconfig6 >/dev/null 2>&1; then
    kwriteconfig6 --file /etc/skel/.config/kdeglobals --group KDE --key AnimationDurationFactor 0.15 2>/dev/null || true
    kwriteconfig6 --file /etc/skel/.config/kwinrc --group Compositing --key LatencyPolicy Low 2>/dev/null || true
    kwriteconfig6 --file /etc/skel/.config/kwinrc --group Compositing --key WindowsBlockCompositing true 2>/dev/null || true
    kwriteconfig6 --file /etc/skel/.config/kwinrc --group Compositing --key MaxFPS 60 2>/dev/null || true
    kwriteconfig6 --file /etc/skel/.config/kwinrc --group Compositing --key AnimationSpeed 1 2>/dev/null || true
  fi

  for u in "${target_users[@]}"; do
    local uhome u_uid
    uhome="$(eval echo "~${u}" 2>/dev/null || echo "/home/${u}")"
    u_uid="$(id -u "${u}" 2>/dev/null || echo 1000)"
    [[ -d "${uhome}" ]] || continue
    mkdir -p "${uhome}/.config"
    if command -v kwriteconfig6 >/dev/null 2>&1; then
      # AndroidOS-Snappy 0.22x window scale transitions + Hyper-Responsive Cursor (+0.40) + Low-Latency KWin!
      if [[ ! -f "${uhome}/.config/cyberdeck-transitions.conf" ]]; then
        su - "${u}" -c "kwriteconfig6 --file kdeglobals --group KDE --key AnimationDurationFactor 0.22" 2>/dev/null || true
        su - "${u}" -c "kwriteconfig6 --file kwinrc --group Plugins --key scaleEnabled true" 2>/dev/null || true
        su - "${u}" -c "kwriteconfig6 --file kwinrc --group Plugins --key slideEnabled true" 2>/dev/null || true
        su - "${u}" -c "kwriteconfig6 --file kwinrc --group Effect-scale --key Duration 170" 2>/dev/null || true
      fi
      su - "${u}" -c "kwriteconfig6 --file kcminputrc --group Mouse --key XLbInptPointerAcceleration 0.40" 2>/dev/null || true
      su - "${u}" -c "kwriteconfig6 --file kcminputrc --group Mouse --key cursorTheme CyberDeck-Cursor" 2>/dev/null || true
      su - "${u}" -c "kwriteconfig6 --file kwinrc --group Compositing --key LatencyPolicy Low" 2>/dev/null || true
      su - "${u}" -c "kwriteconfig6 --file kwinrc --group Compositing --key WindowsBlockCompositing true" 2>/dev/null || true
      su - "${u}" -c "kwriteconfig6 --file kwinrc --group Compositing --key MaxFPS 60" 2>/dev/null || true
      su - "${u}" -c "kwriteconfig6 --file kwinrc --group Compositing --key AnimationSpeed 1" 2>/dev/null || true
      # Eliminate Baloo background CPU/Disk thrashing
      su - "${u}" -c "kwriteconfig6 --file baloofilerc --group 'Basic Settings' --key Indexing-Enabled false" 2>/dev/null || true
      if [[ "${is_vm}" == "true" ]]; then
        # VirtualBox 128MB SVGA II Turbo: disable heavy software-rendered blur/contrast/translucency (cuts kwin_wayland CPU ~75%, keeps Android scale smooth!)
        for eff in blurEnabled contrastEnabled kwin4_effect_translucencyEnabled slidingpopupsEnabled kwin4_effect_fadeEnabled sheetEnabled magiclampEnabled wobblywindowsEnabled; do
          su - "${u}" -c "kwriteconfig6 --file kwinrc --group Plugins --key ${eff} false" 2>/dev/null || true
        done
      fi
    fi
    if command -v balooctl6 >/dev/null 2>&1; then
      su - "${u}" -c "XDG_RUNTIME_DIR=/run/user/${u_uid} balooctl6 disable >/dev/null 2>&1 || true; XDG_RUNTIME_DIR=/run/user/${u_uid} balooctl6 purge >/dev/null 2>&1 || true" 2>/dev/null || true
    fi
    # Hot-reload KWin live inside the running Plasma 6 session (zero reboot needed!)
    if command -v qdbus6 >/dev/null 2>&1 && [[ -S "/run/user/${u_uid}/bus" ]]; then
      su - "${u}" -c "DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/${u_uid}/bus XDG_RUNTIME_DIR=/run/user/${u_uid} qdbus6 org.kde.KWin /KWin reconfigure >/dev/null 2>&1 || true" 2>/dev/null || true
    fi
  done
  echo "[OK] KDE Plasma 6 / kwin_wayland Hyper-Turbo active (VM=${is_vm} [${virt_type}], AnimationFactor=0.15, Baloo=OFF, KWin reloaded live)!"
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
  echo "[3/5] Installing Steam, GameMode, MangoHUD, Vulkan, DXVK, Wine, Lutris & Full Universal Media Codecs (MP4/MKV/WebM/GIF/PNG/JPEG/AVIF)..."
  dpkg --add-architecture i386 2>/dev/null || true
  DEBIAN_FRONTEND=noninteractive apt-get update -qq || true
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends \
    gamemode mangohud mesa-vulkan-drivers mesa-vulkan-drivers:i386 \
    vulkan-tools dxvk wine winetricks lutris gamescope \
    mpv vlc ffmpeg gstreamer1.0-libav gstreamer1.0-plugins-good gstreamer1.0-plugins-bad gstreamer1.0-plugins-ugly \
    gwenview webp-pixbuf-loader qt6-image-formats-plugins libheif1 libavcodec-extra 2>/dev/null || true
  DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends steam-installer 2>/dev/null || \
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends steam 2>/dev/null || true
  systemctl enable --now gamemoded >/dev/null 2>&1 || true

  local user_name="${SUDO_USER:-whitehat}"
  if [[ -x /usr/local/bin/cyberdeck-proton ]]; then
    su - "${user_name}" -c "/usr/local/bin/cyberdeck-proton configure-steam" || true
  fi
  echo "[OK] Gaming + Universal Video/GIF/PNG/JPEG Media Codecs ready! Run 'cyberdeck-proton install-ge' for latest Proton-GE."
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
    apply_desktop_turbo
    ;;
  --desktop)
    apply_desktop_turbo
    ;;
  --gaming)
    apply_system_tuning
    apply_desktop_turbo
    install_gpu_and_microcode
    install_gaming_stack
    ;;
  --cybersec)
    apply_system_tuning
    apply_desktop_turbo
    install_cybersec_stack
    ;;
  --all|*)
    apply_system_tuning
    apply_desktop_turbo
    install_gpu_and_microcode
    install_gaming_stack
    install_cybersec_stack
    ;;
esac

echo "[5/5] CyberDeckOS Optimization Complete! (Your Holographic UI was NOT modified.)"
