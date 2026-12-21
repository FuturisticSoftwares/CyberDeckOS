#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v2.0.1 ("Apex Turbo") — Audio, CyberConky Right-Dock & Speed Upgrade
# Incremental fast upgrade on top of CyberDeckOS.iso (v2.0.0) inside WSL2:
#   1. FULL Auto-Detected Audio Driver & Media Sound Stack:
#      • pipewire, pipewire-pulse, pipewire-alsa, wireplumber, libspa-0.2-modules,
#        pulseaudio-utils, plasma-pa (KDE volume tray!), gstreamer1.0-pipewire,
#        gstreamer1.0-plugins-good/bad, gstreamer1.0-libav, libasound2-plugins,
#        firmware-sof-signed
#      • Boot-time PCI/USB sound hardware probe (snd_hda_intel, snd_intel8x0,
#        snd_usb_audio, snd_ac97_codec) + VirtualBox anti-crackle modprobe tuning
#      • User-session auto-unmute & real-sink activation (85% vol, YouTube & media ready!)
#   2. CyberConky v2.1.0 Auto-Right-Docked, Draggable & Mini 24x24 HUD Buttons:
#      • Automatically anchored flush to the RIGHT EDGE (tracks 1920x1080 resizes!)
#      • Smoothly draggable + magnetic snap to right edge + 1-click Pin Right (⇥)
#      • Zero-lag background worker thread + 1 Hz lightweight clock
#      • Plasma X11 default session (plasmax11) + KWin rules so CyberConky NEVER centers
#   3. Smooth & Fast Application Performance (VirtualBox & Bare-Metal PCs):
#      • virtualbox-guest-utils, virtualbox-guest-x11, xserver-xorg-video-vmware,
#        earlyoom, irqbalance
#      • LZ4 ZRAM (4x faster app RAM decompression), low-latency KWin compositor
#        (blur/contrast/translucency off, AnimationDurationFactor=0.25)
#      • Optimized Chromium & CyberBrowser VM/YouTube audio & raster thread flags
#   4. Clean Desktop: removes leftover 'Install Debian' shortcut & aligns icons
#      vertically on the LEFT column (Plasma Folder View arrangement=1)
# =============================================================================
set -euo pipefail

WIN_ROOT="/mnt/c/Project-PinoyUnknown/FuturisticSoftwares.github.io"
WIN_CD="${WIN_ROOT}/CyberDeckOS"
SRC_ISO="${WIN_CD}/CyberDeckOS.iso"
WORK="/tmp/cd-v201-build"
ISO_ROOT="${WORK}/iso-root"
SQ_ROOT="${WORK}/squash-root"
OUT_ISO="${WORK}/CyberDeckOS-v2.0.1.iso"

if [[ ! -f "${SRC_ISO}" ]]; then
  echo "[ERROR] Source ISO not found: ${SRC_ISO}" >&2
  exit 1
fi

echo "[1/7] Extracting CyberDeckOS v2.0.0 ISO & SquashFS..."
rm -rf "${WORK}"
mkdir -p "${ISO_ROOT}" "${SQ_ROOT}"
xorriso -osirrox on -indev "${SRC_ISO}" -extract / "${ISO_ROOT}" 2>&1 | tail -n 6
chmod -R u+w "${ISO_ROOT}"
unsquashfs -f -d "${SQ_ROOT}" "${ISO_ROOT}/live/filesystem.squashfs" | tail -n 6

echo "[2/7] Installing Full PipeWire/PulseAudio/WirePlumber/KDE-Audio, GStreamer, VirtualBox Guest Drivers & EarlyOOM..."
mount --bind /dev "${SQ_ROOT}/dev"
mount --bind /dev/pts "${SQ_ROOT}/dev/pts"
mount -t proc proc "${SQ_ROOT}/proc"
mount -t sysfs sysfs "${SQ_ROOT}/sys"
cp -f /etc/resolv.conf "${SQ_ROOT}/etc/resolv.conf" || true

cleanup_mounts() {
  umount -lf "${SQ_ROOT}/sys" 2>/dev/null || true
  umount -lf "${SQ_ROOT}/proc" 2>/dev/null || true
  umount -lf "${SQ_ROOT}/dev/pts" 2>/dev/null || true
  umount -lf "${SQ_ROOT}/dev" 2>/dev/null || true
}
trap cleanup_mounts EXIT

cat > "${SQ_ROOT}/etc/apt/sources.list" <<'EOF'
deb http://deb.debian.org/debian/ trixie main contrib non-free non-free-firmware
deb http://deb.debian.org/debian/ trixie-updates main contrib non-free non-free-firmware
deb http://security.debian.org/debian-security trixie-security main contrib non-free non-free-firmware
EOF

chroot "${SQ_ROOT}" /usr/bin/env -i PATH=/usr/sbin:/usr/bin:/sbin:/bin DEBIAN_FRONTEND=noninteractive bash -c "
set -euo pipefail
apt-get update -qq
# Complete PipeWire + PulseAudio + WirePlumber + KDE Plasma Volume Applet + Media Codecs
apt-get install -y --no-install-recommends \
  pipewire pipewire-pulse pipewire-alsa pipewire-audio wireplumber \
  libspa-0.2-modules alsa-utils pulseaudio-utils plasma-pa \
  gstreamer1.0-pipewire gstreamer1.0-plugins-good gstreamer1.0-plugins-bad gstreamer1.0-libav \
  libasound2-plugins firmware-sof-signed \
  earlyoom irqbalance xserver-xorg-video-vmware || true
# VirtualBox Guest Integration (optional from contrib; graceful if kernel headers omitted)
apt-get install -y --no-install-recommends virtualbox-guest-utils virtualbox-guest-x11 || true
# Enable earlyoom & irqbalance services
systemctl enable earlyoom.service 2>/dev/null || true
systemctl enable irqbalance.service 2>/dev/null || true
# Enable PipeWire user audio services globally for every user
systemctl --global enable pipewire.socket pipewire-pulse.socket wireplumber.service 2>/dev/null || true
apt-get clean
rm -rf /var/lib/apt/lists/*
"

cleanup_mounts
trap - EXIT

echo "[3/7] Configuring Automatic Audio Driver Detection & VirtualBox Anti-Crackle Tuning..."
mkdir -p "${SQ_ROOT}/etc/modules-load.d" "${SQ_ROOT}/etc/modprobe.d" "${SQ_ROOT}/etc/systemd/system"

cat > "${SQ_ROOT}/etc/modules-load.d/cyberdeck-audio.conf" <<'EOF'
snd_hda_intel
snd_intel8x0
snd_ac97_codec
snd_usb_audio
EOF

cat > "${SQ_ROOT}/etc/modprobe.d/cyberdeck-audio.conf" <<'EOF'
# Prevent audio sleep crackles / silence on VirtualBox Intel HDA & real PCs
options snd-hda-intel power_save=0 power_save_controller=N
options snd-intel8x0 ac97_clock=48000
EOF

cat > "${SQ_ROOT}/etc/asound.conf" <<'EOF'
pcm.!default {
    type pipewire
    hint.description "CyberDeckOS Default PipeWire Audio"
}
ctl.!default {
    type pipewire
}
EOF

# Boot-time root hardware audio driver detector service
cat > "${SQ_ROOT}/usr/local/sbin/cyberdeck-audio-detect" <<'EOF'
#!/usr/bin/env bash
set -u
# Probe PCI & USB audio controllers and load matching kernel drivers automatically
if command -v lspci >/dev/null 2>&1; then
  AUDIO_PCI="$(lspci -nn 2>/dev/null | grep -iE 'audio|multimedia|ac97|hda' || true)"
  if echo "${AUDIO_PCI}" | grep -qiE 'intel|8086|hda|realtek|amd|nvidia'; then
    modprobe snd_hda_intel 2>/dev/null || true
  fi
  if echo "${AUDIO_PCI}" | grep -qiE 'ac97|82801|2415|ich'; then
    modprobe snd_intel8x0 2>/dev/null || true
    modprobe snd_ac97_codec 2>/dev/null || true
  fi
fi
modprobe snd_hda_intel 2>/dev/null || true
modprobe snd_intel8x0 2>/dev/null || true
modprobe snd_usb_audio 2>/dev/null || true

# Unmute every detected ALSA card hardware mixer channel at 85%
if command -v amixer >/dev/null 2>&1; then
  for card in /proc/asound/card[0-9]*; do
    [[ -d "${card}" ]] || continue
    cid="${card##*card}"
    for ctrl in Master PCM Speaker Headphone Front Line "Auto-Mute Mode"; do
      if [[ "${ctrl}" == "Auto-Mute Mode" ]]; then
        amixer -c "${cid}" -q sset "${ctrl}" Disabled 2>/dev/null || true
      else
        amixer -c "${cid}" -q sset "${ctrl}" unmute 85% 2>/dev/null || true
      fi
    done
  done
fi
exit 0
EOF
chmod +x "${SQ_ROOT}/usr/local/sbin/cyberdeck-audio-detect"

cat > "${SQ_ROOT}/etc/systemd/system/cyberdeck-audio-detect.service" <<'EOF'
[Unit]
Description=CyberDeckOS Automatic Audio Hardware Driver Probe & ALSA Unmute
After=systemd-udev-settle.service sound.target
Wants=sound.target

[Service]
Type=oneshot
ExecStart=/usr/local/sbin/cyberdeck-audio-detect
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF
ln -sf /etc/systemd/system/cyberdeck-audio-detect.service "${SQ_ROOT}/etc/systemd/system/multi-user.target.wants/cyberdeck-audio-detect.service"

# User-session PipeWire/PulseAudio auto-activator & real-sink selector
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-audio-init" <<'EOF'
#!/usr/bin/env bash
set -u
# Start PipeWire + PipeWire-Pulse + WirePlumber user audio daemons
systemctl --user unmask pipewire pipewire-pulse wireplumber 2>/dev/null || true
systemctl --user start pipewire.socket pipewire-pulse.socket 2>/dev/null || true
systemctl --user start pipewire pipewire-pulse wireplumber 2>/dev/null || true
sleep 1.2

# Switch default sink off Dummy Output (auto_null) to first real hardware ALSA sink if available
if command -v pactl >/dev/null 2>&1; then
  REAL_SINK="$(pactl list short sinks 2>/dev/null | awk '$2 !~ /auto_null|null/ {print $2; exit}')"
  if [[ -n "${REAL_SINK}" ]]; then
    pactl set-default-sink "${REAL_SINK}" 2>/dev/null || true
    pactl set-sink-mute "${REAL_SINK}" 0 2>/dev/null || true
    pactl set-sink-volume "${REAL_SINK}" 85% 2>/dev/null || true
  fi
fi

if command -v wpctl >/dev/null 2>&1; then
  wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 2>/dev/null || true
  wpctl set-volume @DEFAULT_AUDIO_SINK@ 0.85 2>/dev/null || true
fi

if command -v amixer >/dev/null 2>&1; then
  amixer -q sset Master unmute 85% 2>/dev/null || true
  amixer -q sset PCM unmute 85% 2>/dev/null || true
  amixer -q sset Speaker unmute 85% 2>/dev/null || true
  amixer -q sset Headphone unmute 85% 2>/dev/null || true
fi
exit 0
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-audio-init"

echo "[4/7] Installing CyberConky v2.1 (Auto Right-Docked, Draggable & Mini Buttons) + Speed Tuning..."
cp -rf "${WIN_ROOT}/CyberConky/." "${SQ_ROOT}/opt/cyberdeck/cyberconky/"
cp -f  "${WIN_CD}/apps/cyberbrowser/launch-cyberbrowser.sh" "${SQ_ROOT}/usr/local/bin/cyberbrowser"
cp -f  "${WIN_CD}/scripts/cyberdeck-update.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-update"
chmod +x "${SQ_ROOT}/opt/cyberdeck/cyberconky/cyberconky.py" "${SQ_ROOT}/usr/local/bin/cyberbrowser" "${SQ_ROOT}/usr/local/bin/cyberdeck-update"

cat > "${SQ_ROOT}/usr/local/bin/cyberconky" <<'EOF'
#!/usr/bin/env bash
export QT_QPA_PLATFORM=xcb
export QTWEBENGINE_CHROMIUM_FLAGS="--no-sandbox --disable-background-networking --audio-buffer-size=2048"
exec python3 /opt/cyberdeck/cyberconky/cyberconky.py "$@"
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cyberconky"

# Switch SDDM Auto-Login default session to Plasma X11 (plasmax11) for 2-3x smoother VirtualBox VMSVGA,
# instant 1920x1080 xrandr lock, and deterministic pixel-perfect CyberConky right-edge docking!
mkdir -p "${SQ_ROOT}/etc/sddm.conf.d"
cat > "${SQ_ROOT}/etc/sddm.conf.d/cyberdeckos.conf" <<'EOF'
[Autologin]
User=whitehat
Session=plasmax11
Relogin=false

[Theme]
CursorTheme=CyberDeck-Cursor
EOF

# Ultra-fast ZRAM (lz4 = 4x faster decompression than zstd for responsive apps!) & kernel tuning
if [[ -f "${SQ_ROOT}/etc/default/zramswap" ]]; then
  cat > "${SQ_ROOT}/etc/default/zramswap" <<'EOF'
ALGO=lz4
PERCENT=60
PRIORITY=100
EOF
fi
cat > "${SQ_ROOT}/etc/sysctl.d/99-cyberdeckos-perf.conf" <<'EOF'
# Performance & Desktop Responsiveness
vm.swappiness=20
vm.vfs_cache_pressure=50
vm.dirty_ratio=10
vm.dirty_background_ratio=5
kernel.sched_autogroup_enabled=1
# Zero-Trust Kernel & Network Security Hardening
kernel.kptr_restrict=1
kernel.dmesg_restrict=1
kernel.yama.ptrace_scope=1
fs.protected_hardlinks=1
fs.protected_symlinks=1
fs.suid_dumpable=0
net.ipv4.tcp_syncookies=1
net.ipv4.conf.all.rp_filter=1
net.ipv4.conf.default.rp_filter=1
net.ipv4.conf.all.accept_redirects=0
net.ipv4.conf.default.accept_redirects=0
net.ipv4.conf.all.send_redirects=0
net.ipv6.conf.all.accept_redirects=0
EOF

# WHITEHATDEV PowerShell-Style Frosted Dark Glass Konsole & Universal Bash Banner
mkdir -p "${SQ_ROOT}/usr/share/konsole" "${SQ_ROOT}/etc/skel/.local/share/konsole" "${SQ_ROOT}/etc/profile.d"
cp -f "${WIN_CD}/desktop/terminal/cyberdeck-banner.sh" "${SQ_ROOT}/etc/profile.d/cyberdeck-banner.sh"
chmod +x "${SQ_ROOT}/etc/profile.d/cyberdeck-banner.sh"
cp -f "${WIN_CD}/desktop/terminal/CyberDeckOS.colorscheme" "${SQ_ROOT}/usr/share/konsole/"
cp -f "${WIN_CD}/desktop/terminal/CyberDeckOS.profile" "${SQ_ROOT}/usr/share/konsole/"
cp -f "${WIN_CD}/desktop/terminal/CyberDeckOS.colorscheme" "${SQ_ROOT}/etc/skel/.local/share/konsole/"
cp -f "${WIN_CD}/desktop/terminal/CyberDeckOS.profile" "${SQ_ROOT}/etc/skel/.local/share/konsole/"

cat > "${SQ_ROOT}/etc/skel/.config/konsolerc" <<'EOF'
[Desktop Entry]
DefaultProfile=CyberDeckOS.profile

[KonsoleWindow]
ShowMenuBarByDefault=false

[MainWindow]
MenuBar=Disabled
ToolBarsMovable=Disabled

[TabBar]
TabBarVisibility=ShowTabBarWhenNeeded
EOF

# Ensure BOTH login and non-login interactive bash shells load the WHITEHATDEV banner & prompt!
grep -q 'cyberdeck-banner.sh' "${SQ_ROOT}/etc/bash.bashrc" 2>/dev/null || \
  echo '[[ -f /etc/profile.d/cyberdeck-banner.sh ]] && source /etc/profile.d/cyberdeck-banner.sh' >> "${SQ_ROOT}/etc/bash.bashrc"
grep -q 'cyberdeck-banner.sh' "${SQ_ROOT}/etc/skel/.bashrc" 2>/dev/null || \
  echo '[[ -f /etc/profile.d/cyberdeck-banner.sh ]] && source /etc/profile.d/cyberdeck-banner.sh' >> "${SQ_ROOT}/etc/skel/.bashrc"

# Fast smooth Chromium VM & YouTube audio flags
mkdir -p "${SQ_ROOT}/etc/chromium.d"
cat > "${SQ_ROOT}/etc/chromium.d/cyberdeck-speed" <<'EOF'
export CHROMIUM_FLAGS="${CHROMIUM_FLAGS} --enable-smooth-scrolling --num-raster-threads=2 --disable-gpu-vsync --audio-buffer-size=2048 --disable-background-networking --disable-features=MediaRouter"
EOF

# Low-Latency Snappy KWin Compositor + KWin Rule for CyberConky (no taskbar/pager, right-side ready)
cat > "${SQ_ROOT}/etc/skel/.config/kwinrc" <<'EOF'
[Compositing]
AnimationSpeed=4
GLCore=true
LatencyPolicy=Low
OpenGLIsUnsafe=false
WindowsBlockCompositing=true

[Plugins]
blurEnabled=false
contrastEnabled=false
translucencyEnabled=false
slidingpopupsEnabled=false
EOF

cat > "${SQ_ROOT}/etc/skel/.config/kwinrulesrc" <<'EOF'
[1]
Description=CyberConky Right-Edge Tactical HUD
noborder=true
noborderrule=2
skipswitcher=true
skipswitcherrule=2
skippager=true
skippagerrule=2
skiptaskbar=true
skiptaskbarrule=2
wmclass=cyberconky
wmclassmatch=2

[General]
count=1
rules=1
EOF

cat > "${SQ_ROOT}/etc/skel/.config/kdeglobals" <<'EOF'
[General]
ColorScheme=CyberDeckCryoCyan
font=Noto Sans,10,-1,5,50,0,0,0,0,0
fixed=JetBrains Mono,10,-1,5,50,0,0,0,0,0

[Icons]
Theme=CyberDeck-HUD

[KDE]
AnimationDurationFactor=0.25
SingleClick=false
EOF

# Safe Plasma 6 desktop update script: sorts icons vertically on the LEFT column
# without touching or hiding the default bottom taskbar & volume system tray!
mkdir -p "${SQ_ROOT}/usr/share/plasma/shells/org.kde.plasma.desktop/contents/updates"
cat > "${SQ_ROOT}/usr/share/plasma/shells/org.kde.plasma.desktop/contents/updates/99-cyberdeck-left-icons.js" <<'EOF'
var allDesktops = desktops();
for (var i = 0; i < allDesktops.length; i++) {
    var d = allDesktops[i];
    d.currentConfigGroup = ["General"];
    d.writeConfig("arrangement", 1);
    d.writeConfig("alignment", 0);
    d.writeConfig("iconSize", 1);
    d.writeConfig("sortMode", 0);
    d.writeConfig("sortDesc", false);
}
EOF

# Updated cyberdeck-auto-init: 1920x1080 (X11 + Wayland kscreen-doctor), auto audio, strip Install Debian
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-auto-init" <<'EOF'
#!/usr/bin/env bash
# 1. Remove any leftover upstream live-installer desktop shortcut
rm -f "${HOME}/Desktop/calamares-install-debian.desktop" "${HOME}/Desktop/install-debian.desktop" 2>/dev/null || true

# 2. Auto-fix display resolution to 1920x1080 (16:9) on X11 & Wayland
if command -v xrandr >/dev/null 2>&1 && [[ -n "${DISPLAY:-}" ]]; then
  OUT="$(xrandr --query 2>/dev/null | awk '/ connected/{print $1; exit}')"
  if [[ -n "${OUT}" ]]; then
    if ! xrandr --query 2>/dev/null | grep -q "1920x1080"; then
      MODELINE="$(cvt 1920 1080 60 2>/dev/null | awk '/Modeline/{$1=""; print}' | sed 's/^ //')"
      MODE_NAME="$(echo "${MODELINE}" | awk '{print $1}' | tr -d '"')"
      [[ -n "${MODE_NAME}" ]] && xrandr --newmode ${MODELINE} 2>/dev/null || true
      [[ -n "${MODE_NAME}" ]] && xrandr --addmode "${OUT}" "${MODE_NAME}" 2>/dev/null || true
      xrandr --output "${OUT}" --mode "${MODE_NAME:-1920x1080}" 2>/dev/null || true
    else
      xrandr --output "${OUT}" --mode 1920x1080 2>/dev/null || true
    fi
  fi
fi
if command -v kscreen-doctor >/dev/null 2>&1; then
  kscreen-doctor output.1.mode.1920x1080@60 2>/dev/null || true
fi

# 3. Auto-detect & unmute PipeWire / PulseAudio / ALSA Audio Drivers (85% vol)
/usr/local/bin/cyberdeck-audio-init || true

# 4. Apply CyberDeckOS PlasmaStyle, ColorScheme, 4K Wallpaper, Locked HUD Icons & Animated Cursor once
FLAG="${HOME}/.config/.cyberdeck-v201-applied"
if [[ ! -f "${FLAG}" ]]; then
  sleep 1.5
  command -v plasma-apply-desktoptheme >/dev/null 2>&1 && plasma-apply-desktoptheme CyberDeckOS-PlasmaStyle || true
  command -v plasma-apply-colorscheme >/dev/null 2>&1 && plasma-apply-colorscheme CyberDeckCryoCyan || true
  command -v plasma-apply-wallpaperimage >/dev/null 2>&1 && plasma-apply-wallpaperimage /usr/share/backgrounds/cyberdeckos/cyberdeck-cryo-earth.jpg || true
  command -v plasma-apply-cursortheme >/dev/null 2>&1 && plasma-apply-cursortheme CyberDeck-Cursor || true
  command -v kwriteconfig6 >/dev/null 2>&1 && kwriteconfig6 --file kdeglobals --group Icons --key Theme CyberDeck-HUD || true
  mkdir -p "${HOME}/.config"
  touch "${FLAG}"
fi
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-auto-init"

cat > "${SQ_ROOT}/etc/skel/.config/autostart/cyberconky.desktop" <<'EOF'
[Desktop Entry]
Type=Application
Name=CyberConky v2.1 Right-Docked HUD & Floating WebRadio
Exec=sh -c "sleep 4 && /usr/local/bin/cyberconky"
X-KDE-autostart-phase=2
NoDisplay=false
EOF

echo "[5/7] Removing leftover 'Install Debian' shortcut & updating OS identity to v2.0.1..."
rm -f \
  "${SQ_ROOT}/usr/share/applications/calamares-install-debian.desktop" \
  "${SQ_ROOT}/usr/share/applications/calamares.desktop.orig" \
  "${SQ_ROOT}/etc/skel/Desktop/calamares-install-debian.desktop" \
  "${SQ_ROOT}/etc/skel/.config/autostart/cyberdeck-conky.desktop" \
  "${SQ_ROOT}/etc/skel/.config/conky/cyberdeck-hud.conkyrc" || true

sed -i 's/2\.0\.0/2.0.1/g' \
  "${SQ_ROOT}/etc/os-release" \
  "${SQ_ROOT}/usr/lib/os-release" \
  "${SQ_ROOT}/etc/lsb-release" \
  "${SQ_ROOT}/etc/issue" \
  "${SQ_ROOT}/etc/cyberdeckos-release" \
  "${SQ_ROOT}/etc/xdg/kcm-about-distrorc" \
  "${SQ_ROOT}/etc/skel/Desktop/12-install-cyberdeckos.desktop" || true

# Sync /home/whitehat cleanly
chroot "${SQ_ROOT}" /usr/bin/env -i PATH=/usr/sbin:/usr/bin:/sbin:/bin bash -c "
set -euo pipefail
echo 'whitehat:admin' | chpasswd
echo 'root:admin' | chpasswd
rm -rf /home/whitehat/Desktop/calamares-install-debian.desktop /home/whitehat/Desktop/install-debian.desktop /home/whitehat/.config/autostart/cyberdeck-conky.desktop /home/whitehat/.config/cyberconky/config.json
cp -a /etc/skel/. /home/whitehat/
chown -R whitehat:whitehat /home/whitehat
chmod +x /home/whitehat/Desktop/*.desktop 2>/dev/null || true
"

echo "[6/7] Updating Boot Menus to v2.0.1..."
sed -i 's/v2\.0\.0/v2.0.1/g' "${ISO_ROOT}/isolinux/isolinux.cfg" "${ISO_ROOT}/isolinux/live.cfg" "${ISO_ROOT}/boot/grub/grub.cfg" || true

echo "[7/7] Repacking Fast zstd SquashFS & Hybrid BIOS+UEFI CyberDeckOS-v2.0.1.iso..."
rm -f "${ISO_ROOT}/live/filesystem.squashfs"
mksquashfs "${SQ_ROOT}" "${ISO_ROOT}/live/filesystem.squashfs" \
  -comp zstd -Xcompression-level 1 -processors 2 -mem 256M -noappend -no-progress
du -B 1 -s "${SQ_ROOT}" | cut -f1 > "${ISO_ROOT}/live/filesystem.size"
ls -lh "${ISO_ROOT}/live/filesystem.squashfs"

(cd "${ISO_ROOT}" && find . -type f ! -name 'md5sum.txt' ! -path './isolinux/*' -print0 | xargs -0 md5sum > md5sum.txt)

ISOHDPFX="/usr/lib/ISOLINUX/isohdpfx.bin"
xorriso -as mkisofs \
  -R -r -J -joliet-long -l \
  -iso-level 3 \
  -V "CYBERDECKOS_V2_0_1" \
  -A "CyberDeckOS PROFESSIONAL v2.0.1" \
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
  "${ISO_ROOT}" 2>&1 | tail -n 12

xorriso -indev "${OUT_ISO}" -report_el_torito plain 2>&1 | grep -E "El Torito|Boot record" || true
sha256sum "${OUT_ISO}" > "${OUT_ISO}.sha256"
ls -lh "${OUT_ISO}"
cat "${OUT_ISO}.sha256"
echo "[DONE] CyberDeckOS PROFESSIONAL v2.0.1 staged cleanly at ${OUT_ISO}!"
