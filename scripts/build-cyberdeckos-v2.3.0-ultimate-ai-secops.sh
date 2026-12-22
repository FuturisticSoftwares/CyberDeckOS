#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v2.2.0 — Ultimate Local Ollama AI, Tier-1 Kali/Parrot
# /Arch/CachyOS/Fedora CyberSec & DFIR Suite, Native MPV WebRadio + PipeWire
# Audio Fix, CyberDeck-PUBLIC-CCTV v2.1 (Global Public IPs, Zero Popups) &
# Separated Application Panel / Settings Architecture
# =============================================================================
set -euo pipefail

WIN_ROOT="/mnt/c/Project-PinoyUnknown/FuturisticSoftwares.github.io"
WIN_CD="${WIN_ROOT}/CyberDeckOS"
SRC_ISO="${WIN_CD}/CyberDeckOS.iso"
WORK="/tmp/cd-v230-ult"
ISO_ROOT="${WORK}/iso-root"
SQ_ROOT="${WORK}/squash-root"
OUT_ISO="${WORK}/CyberDeckOS-v2.2.0.iso"

if [[ ! -f "${SRC_ISO}" ]]; then
  echo "[ERROR] Source ISO not found: ${SRC_ISO}" >&2
  exit 1
fi

echo "[1/7] Extracting CyberDeckOS.iso & SquashFS..."
rm -rf "${WORK}"
mkdir -p "${ISO_ROOT}" "${SQ_ROOT}"
xorriso -osirrox on -indev "${SRC_ISO}" -extract / "${ISO_ROOT}" 2>&1 | tail -n 6
chmod -R u+w "${ISO_ROOT}"
unsquashfs -f -d "${SQ_ROOT}" "${ISO_ROOT}/live/filesystem.squashfs" | tail -n 6

echo "[2/7] Installing Native MPV/FFmpeg Audio Codecs + Tier-1 CyberSec/OSINT/DFIR Tools + Local Ollama..."
mount --bind /dev "${SQ_ROOT}/dev"
mount --bind /dev/pts "${SQ_ROOT}/dev/pts"
mount -t proc proc "${SQ_ROOT}/proc"
mount -t sysfs sysfs "${SQ_ROOT}/sys"
cp -f /etc/resolv.conf "${SQ_ROOT}/etc/resolv.conf" || true

cleanup_mounts() {
  # Stop any temporary ollama daemon inside chroot
  pkill -f "127\.0\.0\.1:11439" 2>/dev/null || true
  umount -lf "${SQ_ROOT}/sys" 2>/dev/null || true
  umount -lf "${SQ_ROOT}/proc" 2>/dev/null || true
  umount -lf "${SQ_ROOT}/dev/pts" 2>/dev/null || true
  umount -lf "${SQ_ROOT}/dev" 2>/dev/null || true
}
trap cleanup_mounts EXIT

chroot "${SQ_ROOT}" /usr/bin/env -i HOME=/root PATH=/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin DEBIAN_FRONTEND=noninteractive bash -c '
set -euo pipefail
apt-get update -qq

# Helper: install each available Debian 13 package cleanly without aborting if a name differs
install_avail() {
  local pkgs=()
  for p in "$@"; do
    if apt-cache show "$p" >/dev/null 2>&1; then
      pkgs+=("$p")
    fi
  done
  if (( ${#pkgs[@]} > 0 )); then
    echo "  -> Installing ${#pkgs[@]} packages: ${pkgs[*]}"
    DEBIAN_FRONTEND=noninteractive apt-get install -y --no-install-recommends "${pkgs[@]}" || true
  fi
}

echo "=== [A] System-Wide Audio, PipeWire, ALSA, MPV, FFmpeg & GStreamer Codecs ==="
install_avail \
  mpv ffmpeg pipewire-audio pipewire-pulse pipewire-alsa wireplumber \
  alsa-utils libasound2-plugins pavucontrol pulseaudio-utils sox \
  gstreamer1.0-plugins-good gstreamer1.0-plugins-bad gstreamer1.0-plugins-ugly gstreamer1.0-libav \
  dbus-user-session rtkit libcanberra-pulse plasma-pa zstd curl ca-certificates

echo "=== [B] 01 OSINT, Recon & Target Tracking (Kali/Parrot/Arch Grade) ==="
install_avail \
  nmap masscan netdiscover arp-scan dnsrecon dnsenum dnsutils whois \
  traceroute mtr-tiny dmitry libimage-exiftool-perl mat2 macchanger \
  hping3 fping socat netcat-openbsd ngrep p0f swaks whatweb wafw00f \
  gobuster ffuf dirb nikto subfinder amass sherlock

echo "=== [C] 02 Network Sniffing, Traffic Forensics & Privacy ==="
echo "wireshark-common wireshark-common/install-setuid boolean true" | debconf-set-selections || true
install_avail \
  wireshark tshark tcpdump ettercap-text-only mitmproxy proxychains4 \
  tor torsocks openvpn wireguard-tools iperf3 iftop nethogs bmon nload ufw nftables

echo "=== [D] 03 Web Application Security & Vulnerability Audit ==="
install_avail \
  sqlmap wfuzz wapiti sslscan cadaver httpie jq

echo "=== [E] 04 Digital Forensics & Incident Response (DFIR) ==="
install_avail \
  sleuthkit foremost scalpel binwalk testdisk yara radare2 gdb ltrace strace \
  chkrootkit rkhunter lynis clamav steghide hexedit xxd sqlite3 ripgrep fd-find bat

echo "=== [F] 05 Password Auditing & Cryptography ==="
install_avail \
  john hashcat hydra medusa crunch cewl fcrackzip pdfcrack gnupg age openssl

echo "=== [G] 06 Wireless, RF & Bluetooth Auditing ==="
install_avail \
  aircrack-ng wavemon iw wireless-tools bluez rfkill

echo "=== [H] 07 CachyOS / Arch / Fedora Performance & Dev Tools ==="
install_avail \
  btop htop iotop earlyoom fastfetch tmux zsh fzf golang

# Permissions: allow whitehat to capture packets & access audio/video/radio hardware cleanly
usermod -aG audio,video,plugdev,dialout,netdev,wireshark whitehat 2>/dev/null || true
if [[ -x /usr/bin/dumpcap ]]; then
  setcap cap_net_raw,cap_net_admin=eip /usr/bin/dumpcap 2>/dev/null || true
fi

# Ensure PipeWire + WirePlumber + PipeWire-Pulse user-systemd units are wired globally
mkdir -p /etc/systemd/user/sockets.target.wants /etc/systemd/user/default.target.wants /etc/systemd/user/pipewire.service.wants
ln -sf /usr/lib/systemd/user/pipewire.socket /etc/systemd/user/sockets.target.wants/pipewire.socket
ln -sf /usr/lib/systemd/user/pipewire-pulse.socket /etc/systemd/user/sockets.target.wants/pipewire-pulse.socket
ln -sf /usr/lib/systemd/user/wireplumber.service /etc/systemd/user/pipewire.service.wants/wireplumber.service
ln -sf /usr/lib/systemd/user/pipewire.service /etc/systemd/user/default.target.wants/pipewire.service
ln -sf /usr/lib/systemd/user/pipewire-pulse.service /etc/systemd/user/default.target.wants/pipewire-pulse.service
ln -sf /usr/lib/systemd/user/wireplumber.service /etc/systemd/user/default.target.wants/wireplumber.service

echo "=== [I] Installing Official Local Ollama LLM Engine (100% Local-First) ==="
mkdir -p /usr/local/bin /usr/local/lib /var/lib/ollama/models
if [[ ! -x /usr/local/bin/ollama ]]; then
  echo "  -> Downloading official ollama-linux-amd64 archive..."
  if curl -fSL --retry 3 --connect-timeout 20 "https://ollama.com/download/ollama-linux-amd64.tar.zst" -o /tmp/ollama.tar.zst 2>/dev/null; then
    tar --zstd -xf /tmp/ollama.tar.zst -C /usr/local
    rm -f /tmp/ollama.tar.zst
  elif curl -fSL --retry 3 --connect-timeout 20 "https://ollama.com/download/ollama-linux-amd64.tgz" -o /tmp/ollama.tgz 2>/dev/null; then
    tar -xzf /tmp/ollama.tgz -C /usr/local
    rm -f /tmp/ollama.tgz
  else
    curl -fsSL https://ollama.com/install.sh | sh || true
  fi
fi

if [[ -x /usr/local/bin/ollama ]]; then
  /usr/local/bin/ollama --version || true
  echo "  -> Pre-loading fast CPU-friendly offline model (qwen2.5:0.5b) into /var/lib/ollama/models..."
  OLLAMA_HOST=127.0.0.1:11439 OLLAMA_MODELS=/var/lib/ollama/models /usr/local/bin/ollama serve >/tmp/ollama-build.log 2>&1 &
  OPID=$!
  for _ in $(seq 1 20); do
    if curl -sf http://127.0.0.1:11439/api/tags >/dev/null 2>&1; then
      break
    fi
    sleep 0.5
  done
  OLLAMA_HOST=127.0.0.1:11439 OLLAMA_MODELS=/var/lib/ollama/models /usr/local/bin/ollama pull qwen2.5:0.5b || true
  OLLAMA_HOST=127.0.0.1:11439 OLLAMA_MODELS=/var/lib/ollama/models /usr/local/bin/ollama list || true
  kill "${OPID}" 2>/dev/null || true
  wait "${OPID}" 2>/dev/null || true
  rm -f /tmp/ollama-build.log
  chown -R whitehat:whitehat /var/lib/ollama
  chmod -R u+rwX,g+rX,o+rX /var/lib/ollama
fi

# Clean apt caches to keep ISO lean
apt-get clean
rm -rf /var/lib/apt/lists/* /tmp/ollama*
'

cleanup_mounts
trap - EXIT

echo "[3/7] Installing VirtualBox Intel HDA Audio Fix + Bulletproof cyberdeck-audio-init (All 3 Autostart Paths)..."
mkdir -p "${SQ_ROOT}/etc/modprobe.d" "${SQ_ROOT}/etc/systemd/system" "${SQ_ROOT}/etc/systemd/system/multi-user.target.wants"

cat > "${SQ_ROOT}/etc/modprobe.d/cyberdeck-vbox-audio.conf" <<'EOF'
# CyberDeckOS VirtualBox & Bare-Metal Intel HDA Zero-Silence Audio Tuning
options snd-hda-intel model=generic power_save=0 power_save_controller=N position_fix=1
EOF

# Local-only Ollama systemd service (strictly 127.0.0.1:11434 — Zero-Leak!)
cat > "${SQ_ROOT}/etc/systemd/system/ollama.service" <<'EOF'
[Unit]
Description=CyberDeckOS Local Ollama LLM Service (127.0.0.1 Only)
After=network-online.target

[Service]
Type=simple
User=whitehat
Group=whitehat
Environment="HOME=/home/whitehat"
Environment="OLLAMA_HOST=127.0.0.1:11434"
Environment="OLLAMA_MODELS=/var/lib/ollama/models"
ExecStart=/usr/local/bin/ollama serve
Restart=on-failure
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF
ln -sf /etc/systemd/system/ollama.service "${SQ_ROOT}/etc/systemd/system/multi-user.target.wants/ollama.service"

# Export OLLAMA_MODELS & OLLAMA_HOST globally for every user shell & GUI app
cat > "${SQ_ROOT}/etc/profile.d/cyberdeck-ollama.sh" <<'EOF'
export OLLAMA_HOST="http://127.0.0.1:11434"
export OLLAMA_MODELS="/var/lib/ollama/models"
EOF
chmod +x "${SQ_ROOT}/etc/profile.d/cyberdeck-ollama.sh"

# Bulletproof cyberdeck-audio-init (activates ALSA card profile + unmutes PipeWire/WirePlumber/ALSA to 90%!)
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-audio-init" <<'EOF'
#!/usr/bin/env bash
set -u
QUICK=0
CHIME=0
for arg in "$@"; do
  [[ "$arg" == "--quick" ]] && QUICK=1
  [[ "$arg" == "--chime" ]] && CHIME=1
done

UID_NUM="$(id -u)"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/${UID_NUM}}"
mkdir -p "${XDG_RUNTIME_DIR}" 2>/dev/null || true
chmod 700 "${XDG_RUNTIME_DIR}" 2>/dev/null || true

# 1. Start PipeWire + WirePlumber + PipeWire-Pulse if not responding
if ! pactl info >/dev/null 2>&1; then
  if command -v systemctl >/dev/null 2>&1; then
    systemctl --user unmask pipewire pipewire-pulse wireplumber 2>/dev/null || true
    systemctl --user start pipewire.socket pipewire-pulse.socket 2>/dev/null || true
    systemctl --user start pipewire.service wireplumber.service pipewire-pulse.service 2>/dev/null || true
  fi
  sleep 0.8
fi

if ! pactl info >/dev/null 2>&1; then
  pkill -u "${UID_NUM}" -x pipewire-pulse wireplumber pipewire 2>/dev/null || true
  rm -rf "${XDG_RUNTIME_DIR}/pulse" "${XDG_RUNTIME_DIR}/pipewire-0"* 2>/dev/null || true
  [[ -x /usr/bin/pipewire ]] && nohup /usr/bin/pipewire >/tmp/cyberdeck-pipewire.log 2>&1 &
  sleep 0.7
  [[ -x /usr/bin/wireplumber ]] && nohup /usr/bin/wireplumber >/tmp/cyberdeck-wireplumber.log 2>&1 &
  sleep 0.5
  [[ -x /usr/bin/pipewire-pulse ]] && nohup /usr/bin/pipewire-pulse >/tmp/cyberdeck-pipewire-pulse.log 2>&1 &
  sleep 1.2
fi

# 2. Wait up to 8s (or 1 pass in --quick mode) for real ALSA PCI audio card & activate analog-stereo profile!
TRIES=8
[[ "$QUICK" == "1" ]] && TRIES=1
for _ in $(seq 1 "${TRIES}"); do
  if command -v pactl >/dev/null 2>&1; then
    for card in $(pactl list short cards 2>/dev/null | awk '{print $2}'); do
      # Activate analog-stereo output if card profile was stuck off/unavailable
      pactl set-card-profile "${card}" output:analog-stereo 2>/dev/null || \
        pactl set-card-profile "${card}" output:analog-stereo+input:analog-stereo 2>/dev/null || true
    done
    REAL_SINK="$(pactl list short sinks 2>/dev/null | awk '$2 !~ /auto_null|null/ {print $2; exit}')"
    if [[ -n "${REAL_SINK}" ]]; then
      pactl set-default-sink "${REAL_SINK}" 2>/dev/null || true
      pactl set-sink-mute "${REAL_SINK}" 0 2>/dev/null || true
      pactl set-sink-volume "${REAL_SINK}" 90% 2>/dev/null || true
      break
    fi
  fi
  [[ "$QUICK" == "1" ]] && break
  sleep 1
done

# 3. Unmute WirePlumber default sink to 90%
if command -v wpctl >/dev/null 2>&1; then
  wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 2>/dev/null || true
  wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.90 2>/dev/null || true
fi

# 4. Unmute EVERY ALSA mixer channel across ALL sound cards (fixes VirtualBox Intel HDA mute!)
if command -v amixer >/dev/null 2>&1; then
  for card in /proc/asound/card[0-9]*; do
    [[ -d "${card}" ]] || continue
    cid="${card##*card}"
    amixer -c "${cid}" -q sset "Auto-Mute Mode" Disabled 2>/dev/null || true
    for ctrl in Master PCM Speaker Headphone Front Surround Center LFE Line; do
      amixer -c "${cid}" -q sset "${ctrl}" unmute 90% 2>/dev/null || true
    done
  done
fi

# 5. Optional audible verification chime (--chime)
if [[ "$CHIME" == "1" ]]; then
  if command -v play >/dev/null 2>&1; then
    play -nq -t alsa synth 0.14 sine 523.25 : synth 0.18 sine 783.99 vol 0.35 2>/dev/null || \
      play -nq synth 0.14 sine 523.25 : synth 0.18 sine 783.99 vol 0.35 2>/dev/null || true
  elif command -v speaker-test >/dev/null 2>&1; then
    timeout 1 speaker-test -t sine -f 660 -l 1 >/dev/null 2>&1 || true
  fi
fi

{
  echo "[$(date -u +%FT%TZ)] cyberdeck-audio-init done"
  pactl info 2>/dev/null | grep -E "Server Name|Default Sink" || true
  pactl list short sinks 2>/dev/null || true
} > /tmp/cyberdeck-audio.log 2>&1 || true
exit 0
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-audio-init"

mkdir -p "${SQ_ROOT}/etc/xdg/autostart" "${SQ_ROOT}/etc/skel/.config/autostart"
cat > "${SQ_ROOT}/etc/xdg/autostart/cyberdeck-audio-init.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=CyberDeckOS Audio & PipeWire Auto-Initializer
Comment=Unmutes Intel HDA/PipeWire/ALSA to 90% on boot for WebRadio & Media
Exec=/usr/local/bin/cyberdeck-audio-init
Icon=audio-volume-high
Terminal=false
X-KDE-autostart-after=panel
X-GNOME-Autostart-enabled=true
NoDisplay=true
EOF
cp -f "${SQ_ROOT}/etc/xdg/autostart/cyberdeck-audio-init.desktop" "${SQ_ROOT}/etc/skel/.config/autostart/cyberdeck-audio-init.desktop"

cat > "${SQ_ROOT}/etc/xdg/autostart/cyberdeck-ollama.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=CyberDeckOS Local Ollama Daemon
Comment=Starts local-only Ollama LLM inference engine on 127.0.0.1:11434
Exec=/bin/bash -c "pgrep -x ollama >/dev/null 2>&1 || OLLAMA_HOST=127.0.0.1:11434 OLLAMA_MODELS=/var/lib/ollama/models nohup /usr/local/bin/ollama serve >/tmp/cyberdeck-ollama.log 2>&1 &"
Icon=cyberdeck-world
Terminal=false
X-KDE-autostart-after=panel
X-GNOME-Autostart-enabled=true
NoDisplay=true
EOF
cp -f "${SQ_ROOT}/etc/xdg/autostart/cyberdeck-ollama.desktop" "${SQ_ROOT}/etc/skel/.config/autostart/cyberdeck-ollama.desktop"

echo "[4/7] Deploying CyberDeck-PUBLIC-CCTV v2.1, Intl WebRadio v2.3 (MPV), Ollama AI Deck & CyberConky v2.5.1..."
# Public CCTV v2.1.0
rm -rf "${SQ_ROOT}/opt/cyberdeck/public-cctv"
mkdir -p "${SQ_ROOT}/opt/cyberdeck/public-cctv/assets/hud"
cp -f "${WIN_ROOT}/CyberDeck-PUBLIC-CCTV/cyberdeck_cctv.py" "${SQ_ROOT}/opt/cyberdeck/public-cctv/cyberdeck_cctv.py"
cp -f "${WIN_ROOT}/CyberDeck-PUBLIC-CCTV/index.html" "${SQ_ROOT}/opt/cyberdeck/public-cctv/index.html"
cp -f "${WIN_ROOT}/CyberDeck-PUBLIC-CCTV/README.md" "${SQ_ROOT}/opt/cyberdeck/public-cctv/README.md"
cp -f "${WIN_ROOT}/CyberDeck-PUBLIC-CCTV/assets/hud/fs-square-frame.png" "${SQ_ROOT}/opt/cyberdeck/public-cctv/assets/hud/fs-square-frame.png"
chmod +x "${SQ_ROOT}/opt/cyberdeck/public-cctv/cyberdeck_cctv.py"

# Standalone WebRadio v2.3.0 (Native MPV Audio Engine!)
mkdir -p "${SQ_ROOT}/opt/cyberdeck/webradio-app"
cp -f "${WIN_CD}/apps/webradio-app/cyberdeck_webradio.py" "${SQ_ROOT}/opt/cyberdeck/webradio-app/cyberdeck_webradio.py"
chmod +x "${SQ_ROOT}/opt/cyberdeck/webradio-app/cyberdeck_webradio.py"
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-webradio" <<'EOF'
#!/usr/bin/env bash
export QT_QPA_PLATFORM=xcb
export QTWEBENGINE_CHROMIUM_FLAGS="--no-sandbox --autoplay-policy=no-user-gesture-required"
exec python3 /opt/cyberdeck/webradio-app/cyberdeck_webradio.py "$@"
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-webradio"

# Local Ollama Agentic AI Deck v1.0.0
mkdir -p "${SQ_ROOT}/opt/cyberdeck/ollama-ai"
cp -f "${WIN_CD}/apps/ollama-ai/cyberdeck_ollama_ai.py" "${SQ_ROOT}/opt/cyberdeck/ollama-ai/cyberdeck_ollama_ai.py"
chmod +x "${SQ_ROOT}/opt/cyberdeck/ollama-ai/cyberdeck_ollama_ai.py"
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-ai" <<'EOF'
#!/usr/bin/env bash
export QT_QPA_PLATFORM=xcb
export OLLAMA_HOST="http://127.0.0.1:11434"
export OLLAMA_MODELS="/var/lib/ollama/models"
exec python3 /opt/cyberdeck/ollama-ai/cyberdeck_ollama_ai.py "$@"
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-ai"

cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-ollama" <<'EOF'
#!/usr/bin/env bash
export OLLAMA_HOST="http://127.0.0.1:11434"
export OLLAMA_MODELS="/var/lib/ollama/models"
if ! curl -sf http://127.0.0.1:11434/api/tags >/dev/null 2>&1; then
  nohup /usr/local/bin/ollama serve >/tmp/cyberdeck-ollama.log 2>&1 &
  sleep 2
fi
echo "=================================================================="
echo "  CYBERDECK OS // LOCAL OLLAMA AGENTIC AI SHELL (127.0.0.1:11434)"
echo "=================================================================="
ollama list || true
echo ""
echo "Quick Start: ollama run qwen2.5:0.5b   |   ollama pull llama3.2:1b"
echo "             ollama pull deepseek-r1:1.5b"
echo ""
if ollama list 2>/dev/null | grep -q "qwen2.5:0.5b"; then
  exec ollama run qwen2.5:0.5b
else
  exec bash
fi
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-ollama"

# CyberConky v2.5.2 (Zero-WebEngine lightweight boot + Auto-Display on BOTH Wayland & X11 + KWin Right-Edge Rule!)
cp -f "${WIN_ROOT}/CyberConky/cyberconky.py" "${SQ_ROOT}/opt/cyberdeck/cyberconky/cyberconky.py"
chmod +x "${SQ_ROOT}/opt/cyberdeck/cyberconky/cyberconky.py"

cat > "${SQ_ROOT}/usr/local/bin/cyberconky" <<'EOF'
#!/usr/bin/env bash
# Auto-detect live X11/XWayland socket first (for exact right-edge positioning), else native Wayland!
if [[ -z "${QT_QPA_PLATFORM:-}" ]]; then
  if [[ -n "${DISPLAY:-}" ]]; then
    SNUM="${DISPLAY#:}"; SNUM="${SNUM%%.*}"
    [[ -S "/tmp/.X11-unix/X${SNUM}" ]] && export QT_QPA_PLATFORM=xcb
  fi
  if [[ -z "${QT_QPA_PLATFORM:-}" ]]; then
    for sock in /tmp/.X11-unix/X*; do
      if [[ -S "$sock" ]]; then
        export DISPLAY=":${sock##*X}"
        export QT_QPA_PLATFORM=xcb
        break
      fi
    done
  fi
  [[ -z "${QT_QPA_PLATFORM:-}" && -n "${WAYLAND_DISPLAY:-}" ]] && export QT_QPA_PLATFORM=wayland
fi
exec python3 /opt/cyberdeck/cyberconky/cyberconky.py "$@"
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cyberconky"

cat > "${SQ_ROOT}/usr/local/bin/cyberconky-autostart" <<'EOF'
#!/usr/bin/env bash
# Bulletproof CyberConky v2.5.2 Auto-Launcher (Works on BOTH KDE Plasma 6 Wayland & X11!)
UID_NUM="$(id -u)"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/${UID_NUM}}"

# Wait up to 40s for plasmashell AND either a live Wayland socket or X11 socket
for _ in $(seq 1 40); do
  if pgrep -x plasmashell >/dev/null 2>&1; then
    if [[ -n "${WAYLAND_DISPLAY:-}" && -S "${XDG_RUNTIME_DIR}/${WAYLAND_DISPLAY}" ]]; then
      break
    fi
    if ls /tmp/.X11-unix/X* >/dev/null 2>&1; then
      break
    fi
  fi
  sleep 1
done
sleep 2

# Auto-discover Wayland/X11 display vars from plasmashell environment if missing
PPID_PLASMA="$(pgrep -u "${UID_NUM}" -x plasmashell | head -n 1 || true)"
if [[ -n "${PPID_PLASMA}" && -r "/proc/${PPID_PLASMA}/environ" ]]; then
  while IFS= read -r -d '' kv; do
    case "$kv" in
      DISPLAY=*|WAYLAND_DISPLAY=*|XAUTHORITY=*|DBUS_SESSION_BUS_ADDRESS=*)
        export "$kv"
        ;;
    esac
  done < "/proc/${PPID_PLASMA}/environ"
fi

# Prevent duplicates
if pgrep -u "${UID_NUM}" -f "/opt/cyberdeck/cyberconky/cyberconky.py" >/dev/null 2>&1; then
  exit 0
fi

# Foreground exec keeps main PID alive inside Plasma 6 systemd cgroup!
exec /usr/local/bin/cyberconky --autostart >> /tmp/cyberconky.log 2>&1
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cyberconky-autostart"

# KWin 6 Window Rule: Clean Borderless Skip-Taskbar Rule (NO forced below=true or hardcoded X=1588!)
mkdir -p "${SQ_ROOT}/etc/skel/.config"
cat > "${SQ_ROOT}/etc/skel/.config/kwinrulesrc" <<'EOF'
[1]
Description=CyberConky Right-Edge Transparent HUD
desktops=\0
desktopsrule=2
noborder=true
noborderrule=2
skippager=true
skippagerrule=2
skipswitcher=true
skipswitcherrule=2
skiptaskbar=true
skiptaskbarrule=2
wmclass=cyberconky
wmclasscomplete=false
wmclassmatch=2

[General]
count=1
rules=1
EOF

# Separate Autostart (NoDisplay=true) vs Application Launcher (proper Categories -> NEVER in Lost & Found!)
cat > "${SQ_ROOT}/etc/xdg/autostart/cyberconky.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=CyberConky HUD Autostart
Comment=Auto-dock CyberConky Right-Panel Telemetry HUD on login
Exec=/usr/local/bin/cyberconky-autostart
Icon=cyberdeck-world
Terminal=false
Categories=X-CyberDeck-HUD;System;Utility;
X-KDE-autostart-after=panel
X-GNOME-Autostart-enabled=true
NoDisplay=true
EOF
cp -f "${SQ_ROOT}/etc/xdg/autostart/cyberconky.desktop" "${SQ_ROOT}/etc/skel/.config/autostart/cyberconky.desktop"
cat > "${SQ_ROOT}/usr/share/applications/cyberconky.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=CyberConky HUD
GenericName=Right-Panel Tactical System HUD
Comment=Transparent Right-Edge SmartWatch Telemetry, Audio, Ollama & Anonymous HUD
Exec=/usr/local/bin/cyberconky --show
Icon=cyberdeck-world
Terminal=false
StartupWMClass=cyberconky
Categories=X-CyberDeck-HUD;X-CyberDeck-Core;System;Monitor;Utility;
NoDisplay=false
EOF

# Interactive CLI Tool Launcher helper for separated CyberSec menu entries
cat > "${SQ_ROOT}/usr/local/bin/cybersec-term" <<'EOF'
#!/usr/bin/env bash
TITLE="${1:-CyberDeckOS CyberSec Tool}"
CMD="${2:-bash}"
exec konsole --hold -p "tabtitle=${TITLE}" -e bash -c "
  echo -e '\033[1;36m====================================================================\033[0m'
  echo -e '\033[1;32m  CYBERDECK OS // ${TITLE}\033[0m'
  echo -e '\033[1;36m====================================================================\033[0m'
  ${CMD}
  echo ''
  echo -e '\033[1;33m[CyberDeckOS] Interactive shell ready. Type commands or exit to close.\033[0m'
  exec bash
"
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cybersec-term"

echo "[5/7] Organizing Separated Application Panel, CyberSec Categories, Settings Panel & Bottom Panel Launchers..."
mkdir -p "${SQ_ROOT}/usr/share/desktop-directories" "${SQ_ROOT}/etc/xdg/menus/applications-merged" "${SQ_ROOT}/usr/share/applications"

# Separated Directory Descriptors (Application Menu + Settings Panel)
write_dir() {
  cat > "${SQ_ROOT}/usr/share/desktop-directories/${1}.directory" <<EOF
[Desktop Entry]
Type=Directory
Name=${2}
Icon=${3}
EOF
}
write_dir "CyberDeckOS-Tools"      "CyberDeckOS // Core & AI Suite"       "cyberdeck-world"
write_dir "CyberDeck-Core"         "01 // Core OS & Browsers"             "cyberbrowser"
write_dir "CyberDeck-AI"           "02 // Local Ollama & Agentic AI"      "cyberdeck-world"
write_dir "CyberDeck-OSINT"        "03 // OSINT & Target Tracking"        "wireshark"
write_dir "CyberDeck-NetSec"       "04 // Network Sniffing & Anonymity"   "network-vpn"
write_dir "CyberDeck-WebSec"       "05 // Web Vulnerability Audit"        "security-high"
write_dir "CyberDeck-DFIR"         "06 // Digital Forensics (DFIR)"       "drive-harddisk"
write_dir "CyberDeck-Crypto"       "07 // Password & Crypto Audit"        "dialog-password"
write_dir "CyberDeck-Wireless"     "08 // Wireless & RF Auditing"         "network-wireless"
write_dir "CyberDeck-Spoofing"     "09 // SpoofingBrowser Tools"          "spoofingbrowser"
write_dir "CyberDeck-Dev"          "10 // Dev IDEs & Python 3.13"         "code"
write_dir "CyberDeck-OfficeGame"   "11 // Gaming, Steam & Office"         "steam"
write_dir "CyberDeck-HUD"          "12 // HUD, Radio & Virtual Display"   "preferences-desktop-keyboard"
write_dir "CyberDeck-Settings"     "CyberDeckOS // System Settings Panel" "preferences-system"

# Full Separated XDG Application Menu + Settings Menu Integration
cat > "${SQ_ROOT}/etc/xdg/menus/applications-merged/cyberdeckos-tools.menu" <<'EOF'
<!DOCTYPE Menu PUBLIC "-//freedesktop//DTD Menu 1.0//EN" "http://www.freedesktop.org/standards/menu-spec/menu-spec.dtd">
<Menu>
  <Name>Applications</Name>

  <!-- 1. CyberDeckOS Core, AI & CyberSec Separated Hierarchy -->
  <Menu>
    <Name>CyberDeckOS-Tools</Name>
    <Directory>CyberDeckOS-Tools.directory</Directory>
    <Menu>
      <Name>CyberDeck-Core</Name>
      <Directory>CyberDeck-Core.directory</Directory>
      <Include><Category>X-CyberDeck-Core</Category><Category>X-CyberDeck-Browsers</Category></Include>
    </Menu>
    <Menu>
      <Name>CyberDeck-AI</Name>
      <Directory>CyberDeck-AI.directory</Directory>
      <Include><Category>X-CyberDeck-AI</Category></Include>
    </Menu>
    <Menu>
      <Name>CyberDeck-OSINT</Name>
      <Directory>CyberDeck-OSINT.directory</Directory>
      <Include><Category>X-CyberDeck-OSINT</Category></Include>
    </Menu>
    <Menu>
      <Name>CyberDeck-NetSec</Name>
      <Directory>CyberDeck-NetSec.directory</Directory>
      <Include><Category>X-CyberDeck-NetSec</Category></Include>
    </Menu>
    <Menu>
      <Name>CyberDeck-WebSec</Name>
      <Directory>CyberDeck-WebSec.directory</Directory>
      <Include><Category>X-CyberDeck-WebSec</Category></Include>
    </Menu>
    <Menu>
      <Name>CyberDeck-DFIR</Name>
      <Directory>CyberDeck-DFIR.directory</Directory>
      <Include><Category>X-CyberDeck-DFIR</Category></Include>
    </Menu>
    <Menu>
      <Name>CyberDeck-Crypto</Name>
      <Directory>CyberDeck-Crypto.directory</Directory>
      <Include><Category>X-CyberDeck-Crypto</Category></Include>
    </Menu>
    <Menu>
      <Name>CyberDeck-Wireless</Name>
      <Directory>CyberDeck-Wireless.directory</Directory>
      <Include><Category>X-CyberDeck-Wireless</Category></Include>
    </Menu>
    <Menu>
      <Name>CyberDeck-Spoofing</Name>
      <Directory>CyberDeck-Spoofing.directory</Directory>
      <Include><Category>X-CyberDeck-Spoofing</Category></Include>
    </Menu>
    <Menu>
      <Name>CyberDeck-Dev</Name>
      <Directory>CyberDeck-Dev.directory</Directory>
      <Include><Category>X-CyberDeck-Dev</Category></Include>
    </Menu>
    <Menu>
      <Name>CyberDeck-OfficeGame</Name>
      <Directory>CyberDeck-OfficeGame.directory</Directory>
      <Include><Category>X-CyberDeck-OfficeGame</Category></Include>
    </Menu>
    <Menu>
      <Name>CyberDeck-HUD</Name>
      <Directory>CyberDeck-HUD.directory</Directory>
      <Include><Category>X-CyberDeck-HUD</Category></Include>
    </Menu>
  </Menu>

  <!-- 2. Dedicated Separated CyberDeckOS System Settings Panel -->
  <Menu>
    <Name>CyberDeck-Settings</Name>
    <Directory>CyberDeck-Settings.directory</Directory>
    <Include><Category>X-CyberDeck-Settings</Category></Include>
  </Menu>
</Menu>
EOF

# Desktop & Application Launchers for Local Ollama AI + Separated CyberSec + Separated Settings!
write_app() {
  local fname="$1" name="$2" comment="$3" exec_cmd="$4" icon="$5" cats="$6" wm="${7:-}"
  cat > "${SQ_ROOT}/usr/share/applications/${fname}.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=${name}
Comment=${comment}
Exec=${exec_cmd}
Icon=${icon}
Terminal=false
Categories=${cats}
${wm:+StartupWMClass=${wm}}
EOF
  chmod +x "${SQ_ROOT}/usr/share/applications/${fname}.desktop"
}

# Local Ollama AI Apps
write_app "18-ollama-local-ai" "18 Ollama Local AI" "100% Local Offline-Capable Ollama Agentic AI & CyberSec Console" "/usr/local/bin/cyberdeck-ai" "cyberdeck-world" "X-CyberDeck-AI;X-CyberDeck-Core;Development;Utility;" "cyberdeck-ollama-ai"
write_app "cybersec-ollama-cli" "Ollama Local LLM Terminal" "Interactive Local Ollama CLI (qwen2.5:0.5b Preloaded + Pull Any Model)" "konsole -e /usr/local/bin/cyberdeck-ollama" "utilities-terminal" "X-CyberDeck-AI;System;"
cp -f "${SQ_ROOT}/usr/share/applications/18-ollama-local-ai.desktop" "${SQ_ROOT}/etc/skel/Desktop/18-ollama-local-ai.desktop"

# 03 // OSINT & Target Tracking
write_app "cybersec-nmap"       "Nmap Network & Port Mapper"    "Advanced host discovery, service & OS fingerprinting"         "/usr/local/bin/cybersec-term 'NMAP NETWORK MAPPER' 'nmap --version; echo \"Example: nmap -sV -sC -T4 <target>\"'" "network-wired" "X-CyberDeck-OSINT;Network;"
write_app "cybersec-masscan"    "Masscan High-Speed Scanner"    "Ultra-fast asynchronous TCP port discovery"                    "/usr/local/bin/cybersec-term 'MASSCAN SCANNER' 'masscan --version 2>&1 || true'" "network-wired" "X-CyberDeck-OSINT;Network;"
write_app "cybersec-dnsrecon"   "DNSRecon & Whois OSINT"        "DNS enumeration, zone/SRV/SPF/MX & RDAP ownership lookup"      "/usr/local/bin/cybersec-term 'DNSRECON OSINT' 'dnsrecon -h | head -n 22'" "internet-services" "X-CyberDeck-OSINT;Network;"
write_app "cybersec-exiftool"   "ExifTool Metadata Forensics"   "Extract GPS, camera, author & document metadata forensics"     "/usr/local/bin/cybersec-term 'EXIFTOOL METADATA FORENSICS' 'exiftool -ver; echo \"Usage: exiftool <file>\"'" "camera-photo" "X-CyberDeck-OSINT;X-CyberDeck-DFIR;"
write_app "cybersec-whatweb"    "WhatWeb & WAFW00F Recon"       "Fingerprint web stacks, CMS, servers & WAF/CDN layers"         "/usr/local/bin/cybersec-term 'WHATWEB & WAFW00F' 'whatweb --version; wafw00f --version 2>&1 || true'" "internet-web-browser" "X-CyberDeck-OSINT;X-CyberDeck-WebSec;"

# 04 // Network Sniffing & Anonymity
write_app "cybersec-wireshark"  "Wireshark Packet Analyzer"     "Deep live packet capture & protocol forensic inspection"       "wireshark" "wireshark" "X-CyberDeck-NetSec;Network;"
write_app "cybersec-tshark"     "TShark Live Packet Sniffer"    "High-speed terminal packet capture & PCAP dissection"          "/usr/local/bin/cybersec-term 'TSHARK LIVE PACKET CAPTURE' 'tshark --version | head -n 4; ip -br a'" "wireshark" "X-CyberDeck-NetSec;Network;"
write_app "cybersec-mitmproxy"  "MitmProxy HTTP/HTTPS Inspector" "Interactive TLS/HTTP traffic audit & replay proxy"            "/usr/local/bin/cybersec-term 'MITMPROXY AUDITOR' 'mitmproxy --version'" "network-workgroup" "X-CyberDeck-NetSec;X-CyberDeck-WebSec;"
write_app "cybersec-netdiscover" "NetDiscover & ARP-Scan"       "Active/passive LAN device & MAC address discovery"             "/usr/local/bin/cybersec-term 'NETDISCOVER & ARP-SCAN' 'echo \"Run: sudo arp-scan --localnet  or  sudo netdiscover\"'" "network-wired" "X-CyberDeck-NetSec;X-CyberDeck-OSINT;"

# 05 // Web Vulnerability Audit
write_app "cybersec-sqlmap"     "SQLMap Injection Auditor"      "Automated SQL injection detection & verification"              "/usr/local/bin/cybersec-term 'SQLMAP AUDITOR' 'sqlmap --version'" "security-high" "X-CyberDeck-WebSec;Network;"
write_app "cybersec-nikto"      "Nikto Web Server Scanner"      "Web server misconfiguration, headers & CVE scanner"            "/usr/local/bin/cybersec-term 'NIKTO WEB SCANNER' 'nikto -Version'" "security-high" "X-CyberDeck-WebSec;Network;"
write_app "cybersec-gobuster"   "Gobuster & FFUF Fuzzers"       "High-speed directory, vhost, DNS & parameter fuzzing"          "/usr/local/bin/cybersec-term 'GOBUSTER & FFUF' 'gobuster version 2>&1 || true; ffuf -V 2>&1 || true'" "security-high" "X-CyberDeck-WebSec;Network;"
write_app "cybersec-sslscan"    "SSLScan TLS/Cipher Auditor"    "Inspect SSL/TLS certificates, ciphers & protocol flaws"        "/usr/local/bin/cybersec-term 'SSLSCAN TLS AUDITOR' 'sslscan --version'" "security-high" "X-CyberDeck-WebSec;Network;"
write_app "cybersec-wapiti"     "Wapiti Web Vuln Scanner"       "Black-box web application vulnerability & XSS/LFI scanner"     "/usr/local/bin/cybersec-term 'WAPITI SCANNER' 'wapiti --version 2>&1 || true'" "security-high" "X-CyberDeck-WebSec;Network;"

# 06 // Digital Forensics (DFIR)
write_app "cybersec-sleuthkit"  "SleuthKit Disk Forensics"      "Disk image partition, deleted-file & timeline forensics"       "/usr/local/bin/cybersec-term 'SLEUTHKIT DFIR' 'fls -V; echo \"Tools: mmls, fls, icat, fsstat, tsk_recover\"'" "drive-harddisk" "X-CyberDeck-DFIR;System;"
write_app "cybersec-binwalk"    "Binwalk Firmware Analyzer"     "Firmware extraction, entropy & embedded filesystem forensics"  "/usr/local/bin/cybersec-term 'BINWALK FIRMWARE FORENSICS' 'binwalk --help | head -n 18'" "drive-harddisk" "X-CyberDeck-DFIR;System;"
write_app "cybersec-yara"       "YARA Malware Rule Engine"      "Pattern-matching malware classification & threat hunting"      "/usr/local/bin/cybersec-term 'YARA THREAT HUNTING' 'yara --version'" "security-high" "X-CyberDeck-DFIR;System;"
write_app "cybersec-radare2"    "Radare2 Reverse Engineering"   "Disassembler, binary debugger & exploit analysis framework"    "/usr/local/bin/cybersec-term 'RADARE2 BINARY ANALYSIS' 'r2 -v | head -n 4'" "utilities-terminal" "X-CyberDeck-DFIR;Development;"
write_app "cybersec-foremost"   "Foremost & TestDisk Carver"    "Recover deleted files, images & partitions from raw disks"     "/usr/local/bin/cybersec-term 'FOREMOST & TESTDISK RECOVERY' 'foremost -V 2>&1 || true; testdisk --version | head -n 3'" "drive-harddisk" "X-CyberDeck-DFIR;System;"
write_app "cybersec-lynis"      "Lynis System Security Audit"   "Enterprise Linux hardening, compliance & rootkit audit"        "/usr/local/bin/cybersec-term 'LYNIS & CHKROOTKIT AUDIT' 'echo \"Run: sudo lynis audit system  |  sudo chkrootkit\"'" "security-high" "X-CyberDeck-DFIR;X-CyberDeck-Settings;"

# 07 // Password & Crypto Audit
write_app "cybersec-john"       "John the Ripper Auditor"       "Offline password hash strength & recovery auditing"            "/usr/local/bin/cybersec-term 'JOHN THE RIPPER' 'john --version 2>&1 | head -n 4 || true'" "dialog-password" "X-CyberDeck-Crypto;System;"
write_app "cybersec-hashcat"    "Hashcat GPU/CPU Hash Engine"   "High-speed cryptographic hash audit & benchmark suite"         "/usr/local/bin/cybersec-term 'HASHCAT ENGINE' 'hashcat --version'" "dialog-password" "X-CyberDeck-Crypto;System;"
write_app "cybersec-hydra"      "Hydra Auth Stress Auditor"     "Authorized multi-protocol login audit (SSH/HTTP/FTP/SMB)"      "/usr/local/bin/cybersec-term 'HYDRA AUTH AUDITOR' 'hydra -h 2>&1 | head -n 12 || true'" "dialog-password" "X-CyberDeck-Crypto;X-CyberDeck-WebSec;"

# 08 // Wireless & RF Auditing
write_app "cybersec-aircrack"   "Aircrack-ng Wi-Fi Suite"       "802.11 packet capture, WPA/WPA2/PMKID auditing & diagnostics"  "/usr/local/bin/cybersec-term 'AIRCRACK-NG WIRELESS SUITE' 'aircrack-ng --help | head -n 12'" "network-wireless" "X-CyberDeck-Wireless;Network;"
write_app "cybersec-wavemon"    "Wavemon Live RF Monitor"       "Real-time Wi-Fi signal strength, SNR & spectrum monitor"       "/usr/local/bin/cybersec-term 'WAVEMON RF MONITOR' 'wavemon || iw dev'" "network-wireless" "X-CyberDeck-Wireless;Network;"

# Separated System Settings Panel Launchers (Appear in BOTH Settings Panel & CyberDeckOS Settings Menu!)
write_app "cyberdeck-settings-themes"  "CyberDeckOS 16-Theme Studio"   "Switch 16 CyberDeckOS Color Schemes, Wallpapers & HUD Icons" "konsole -e /usr/local/bin/cyberdeck-theme" "preferences-desktop-theme" "X-CyberDeck-Settings;Settings;DesktopSettings;"
write_app "cyberdeck-settings-audio"   "Audio & PipeWire Control"      "Unmute Intel HDA/PipeWire & open Pavucontrol Audio Mixer"    "/bin/bash -c '/usr/local/bin/cyberdeck-audio-init --chime && exec pavucontrol'" "audio-volume-high" "X-CyberDeck-Settings;Settings;AudioVideo;"
write_app "cyberdeck-settings-display" "Display 1920x1080 Config"      "Open KDE Display & Monitor Resolution Settings"              "kcmshell6 kcm_kscreen" "preferences-desktop-display" "X-CyberDeck-Settings;Settings;HardwareSettings;"
write_app "cyberdeck-settings-system"  "KDE System Settings"           "Full CyberDeckOS System Configuration & Hardware Control"    "systemsettings" "preferences-system" "X-CyberDeck-Settings;Settings;"
write_app "cyberdeck-settings-conky"   "CyberConky HUD Restart/Config" "Relaunch & configure right-edge transparent CyberConky HUD"  "/usr/local/bin/cyberconky-autostart" "preferences-desktop-plasma" "X-CyberDeck-Settings;Settings;X-CyberDeck-HUD;"
write_app "cyberdeck-settings-update"  "CyberDeckOS System Updater"    "Pull latest GitHub updates for all CyberDeckOS built-in apps" "konsole --hold -e /usr/local/bin/cyberdeck-update all" "system-software-update" "X-CyberDeck-Settings;Settings;System;"
write_app "cyberdeck-settings-anon"    "CYBER // ANONYMOUS MODE"       "Tor IPv4/IPv6 Routing, Identity Rotation & Firewall Shield"  "/usr/local/bin/cyber-anonymous-gui" "network-vpn" "X-CyberDeck-Settings;X-CyberDeck-NetSec;Settings;Network;"

# Ensure Public CCTV & WebRadio are also neatly mapped into the separated categories
cat > "${SQ_ROOT}/etc/skel/Desktop/05-public-cctv.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=05 Public CCTV Live
Comment=Global Public IP & 1x1–13x13 Multi-Grid Live International CCTV HUD
Exec=/usr/local/bin/cyberdeck-cctv
Icon=wireshark
StartupWMClass=05-public-cctv
Terminal=false
Categories=X-CyberDeck-OSINT;X-CyberDeck-Core;Network;Utility;
EOF
chmod +x "${SQ_ROOT}/etc/skel/Desktop/05-public-cctv.desktop"
cp -f "${SQ_ROOT}/etc/skel/Desktop/05-public-cctv.desktop" "${SQ_ROOT}/usr/share/applications/05-public-cctv.desktop"

cat > "${SQ_ROOT}/etc/skel/Desktop/14-intl-webradio.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=14 Intl WebRadio
Comment=250-Country International WebRadio Stream HUD (Native MPV Audio Engine)
Exec=/usr/local/bin/cyberdeck-webradio
Icon=audio-x-generic
StartupWMClass=cyberdeck-webradio
Terminal=false
Categories=X-CyberDeck-HUD;AudioVideo;Audio;Utility;
EOF
chmod +x "${SQ_ROOT}/etc/skel/Desktop/14-intl-webradio.desktop"
cp -f "${SQ_ROOT}/etc/skel/Desktop/14-intl-webradio.desktop" "${SQ_ROOT}/usr/share/applications/14-intl-webradio.desktop"

# Separated KDE Plasma Bottom Panel Quick-Launch Groups (Core/AI | CyberSec/Media | Settings)
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-panel-layout" <<'EOF'
#!/usr/bin/env bash
# Configures cleanly separated Application Groups in KDE Plasma Bottom Panel on first login
STAMP="${HOME}/.config/cyberdeck-panel-v230.done"
[[ -f "${STAMP}" ]] && exit 0
for _ in $(seq 1 25); do
  pgrep -x plasmashell >/dev/null 2>&1 && break
  sleep 1
done
sleep 2
if command -v qdbus6 >/dev/null 2>&1; then
  qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript '
    var ps = panels();
    if (ps.length > 0) {
      var p = ps[0];
      var ws = p.widgets();
      var hasIcotasks = false;
      for (var i = 0; i < ws.length; i++) {
        if (ws[i].type === "org.kde.plasma.icontasks" || ws[i].type === "org.kde.plasma.taskmanager") {
          ws[i].currentConfigGroup = ["General"];
          ws[i].writeConfig("launchers", [
            "applications:01-cyberbrowser.desktop",
            "applications:03-cyberworld-3d.desktop",
            "applications:18-ollama-local-ai.desktop",
            "applications:05-public-cctv.desktop",
            "applications:09-terminaldeck.desktop",
            "applications:cybersec-wireshark.desktop",
            "applications:13-cyber-anonymous-mode.desktop",
            "applications:14-intl-webradio.desktop",
            "applications:cyberdeck-settings-audio.desktop",
            "applications:cyberdeck-settings-system.desktop"
          ]);
          hasIcotasks = true;
        }
      }
    }
  ' >/dev/null 2>&1 || true
fi
touch "${STAMP}"
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-panel-layout"

cat > "${SQ_ROOT}/etc/xdg/autostart/cyberdeck-panel-layout.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=CyberDeckOS Separated Panel Launchers
Exec=/usr/local/bin/cyberdeck-panel-layout
Terminal=false
X-KDE-autostart-after=panel
NoDisplay=true
EOF
cp -f "${SQ_ROOT}/etc/xdg/autostart/cyberdeck-panel-layout.desktop" "${SQ_ROOT}/etc/skel/.config/autostart/cyberdeck-panel-layout.desktop"

# Sync /etc/skel -> /home/whitehat cleanly & ensure whitehat owns everything
chroot "${SQ_ROOT}" /usr/bin/env -i PATH=/usr/sbin:/usr/bin:/sbin:/bin bash -c '
set -euo pipefail
echo "whitehat:admin" | chpasswd
echo "root:admin" | chpasswd
mkdir -p /home/whitehat/.config/autostart /home/whitehat/Desktop
cp -af /etc/skel/Desktop/. /home/whitehat/Desktop/
cp -af /etc/skel/.config/autostart/. /home/whitehat/.config/autostart/
cp -f  /etc/skel/.config/kwinrulesrc /home/whitehat/.config/kwinrulesrc
rm -f  /home/whitehat/.config/cyberconky/config.json
chown -R whitehat:whitehat /home/whitehat /opt/cyberdeck/world-3d
[[ -d /var/lib/ollama ]] && chown -R whitehat:whitehat /var/lib/ollama
chmod +x /home/whitehat/Desktop/*.desktop /home/whitehat/.config/autostart/*.desktop 2>/dev/null || true
kbuildsycoca6 --noincremental 2>/dev/null || true
'

echo "[6/7] Repacking Fast zstd SquashFS..."
rm -f "${ISO_ROOT}/live/filesystem.squashfs"
mksquashfs "${SQ_ROOT}" "${ISO_ROOT}/live/filesystem.squashfs" \
  -comp zstd -Xcompression-level 1 -processors 2 -mem 256M -noappend -no-progress
du -B 1 -s "${SQ_ROOT}" | cut -f1 > "${ISO_ROOT}/live/filesystem.size"
ls -lh "${ISO_ROOT}/live/filesystem.squashfs"

echo "[7/7] Building Hybrid BIOS+UEFI CyberDeckOS-v2.2.0.iso & SHA-256..."
(cd "${ISO_ROOT}" && find . -type f ! -name 'md5sum.txt' ! -path './isolinux/*' -print0 | xargs -0 md5sum > md5sum.txt)

ISOHDPFX="/usr/lib/ISOLINUX/isohdpfx.bin"
xorriso -as mkisofs \
  -R -r -J -joliet-long -l \
  -iso-level 3 \
  -V "CYBERDECKOS_V2_2_0" \
  -A "CyberDeckOS PROFESSIONAL v2.2.0" \
  -publisher "FuturisticSoftwares (Team White Hat)" \
  -isohybrid-mbr "${ISOHDPFX}" \
  -partition_offset 16 \
  -c isolinux/boot.cat \
  -b isolinux/isolinux.bin \
  -no-emul-boot -boot-load-size 4 -boot-info-table \
  -eltorito-alt-boot \
  -e boot/grub/efi.img \
  -no-emul-boot -isohybrid-gpt-basdat -isohybrid-apm-hfsplus \
  -o "${OUT_ISO}" \
  "${ISO_ROOT}" 2>&1 | tail -n 10

xorriso -indev "${OUT_ISO}" -report_el_torito plain 2>&1 | grep -E "El Torito|Boot record" || true
sha256sum "${OUT_ISO}" > "${OUT_ISO}.sha256"
ls -lh "${OUT_ISO}"
cat "${OUT_ISO}.sha256"
echo "[ULTIMATE-AI-SECOPS-ISO-READY] ${OUT_ISO}"
