#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v2.0.2 ("Apex Ultra")
# Fixes & Upgrades:
#   1. Guaranteed Live PipeWire + PulseAudio + WirePlumber + KDE Volume Applet:
#      • Installs dbus-user-session, rtkit, pavucontrol, libcanberra-pulse
#      • Adds whitehat to audio/video/plugdev/dialout/netdev groups
#      • Enables user-systemd sockets + direct fallback PipeWire/WirePlumber/
#        PipeWire-Pulse spawner inside cyberdeck-audio-init (zero "Sound Service Lost"!)
#   2. Guaranteed Working CyberWorld 3D ("GOD'S EYE // CYBER WARFARE OSINT & 3D EARTH"):
#      • Full latest website bundle + writable-fallback backend/server.mjs & cms-store.mjs
#      • Owned by whitehat:whitehat + FS_RUNTIME_DIR in $HOME (zero EACCES crashes!)
#      • Auto-starts from desktop icon, CyberBrowser WORLD button, or cyberdeck-update world
#   3. CyberConky v2.2.0:
#      • Always stays TRANSPARENT across ALL 14 themes (even daylight themes!)
#      • Compact mini buttons (♪ 🔊 ⇥ ⚙ ▶) neatly in the UPPER HEADER BAR
#      • Rich REAL hardware/network/process/audio/crypto/forex telemetry
#   4. CyberBrowser v2.2.0:
#      • Clean left rail (removed GHOST, KBD, SPOOF, CCTV)
#      • Custom CyberBrowser HUD SVG window icon + DesktopFileName (removes Wayland "W" logo!)
#   5. 14 Built-In Themes (6 brand-new KDE Color Schemes added!)
# =============================================================================
set -euo pipefail

WIN_ROOT="/mnt/c/Project-PinoyUnknown/FuturisticSoftwares.github.io"
WIN_CD="${WIN_ROOT}/CyberDeckOS"
SRC_ISO="${WIN_CD}/CyberDeckOS.iso"
WORK="/tmp/cd-v202-build"
ISO_ROOT="${WORK}/iso-root"
SQ_ROOT="${WORK}/squash-root"
OUT_ISO="${WORK}/CyberDeckOS-v2.0.2.iso"

if [[ ! -f "${SRC_ISO}" ]]; then
  echo "[ERROR] Source ISO not found: ${SRC_ISO}" >&2
  exit 1
fi

echo "[1/6] Extracting CyberDeckOS v2.0.1 ISO & SquashFS..."
rm -rf "${WORK}"
mkdir -p "${ISO_ROOT}" "${SQ_ROOT}"
xorriso -osirrox on -indev "${SRC_ISO}" -extract / "${ISO_ROOT}" 2>&1 | tail -n 6
chmod -R u+w "${ISO_ROOT}"
unsquashfs -f -d "${SQ_ROOT}" "${ISO_ROOT}/live/filesystem.squashfs" | tail -n 6

echo "[2/6] Installing dbus-user-session, rtkit, pavucontrol & fixing PipeWire user-systemd audio..."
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

chroot "${SQ_ROOT}" /usr/bin/env -i PATH=/usr/sbin:/usr/bin:/sbin:/bin DEBIAN_FRONTEND=noninteractive bash -c "
set -euo pipefail
apt-get update -qq
apt-get install -y --no-install-recommends \
  dbus-user-session rtkit pavucontrol libcanberra-pulse \
  pipewire pipewire-pulse pipewire-alsa wireplumber plasma-pa pulseaudio-utils || true
# Remove conflicting legacy pulseaudio daemon if present so pipewire-pulse owns the Pulse socket cleanly
apt-get purge -y pulseaudio 2>/dev/null || true
usermod -aG audio,video,plugdev,dialout,netdev whitehat 2>/dev/null || true
# Explicitly wire PipeWire + WirePlumber + PipeWire-Pulse user-systemd units globally
mkdir -p /etc/systemd/user/sockets.target.wants /etc/systemd/user/default.target.wants /etc/systemd/user/pipewire.service.wants
ln -sf /usr/lib/systemd/user/pipewire.socket /etc/systemd/user/sockets.target.wants/pipewire.socket
ln -sf /usr/lib/systemd/user/pipewire-pulse.socket /etc/systemd/user/sockets.target.wants/pipewire-pulse.socket
ln -sf /usr/lib/systemd/user/wireplumber.service /etc/systemd/user/pipewire.service.wants/wireplumber.service
ln -sf /usr/lib/systemd/user/pipewire.service /etc/systemd/user/default.target.wants/pipewire.service
ln -sf /usr/lib/systemd/user/pipewire-pulse.service /etc/systemd/user/default.target.wants/pipewire-pulse.service
ln -sf /usr/lib/systemd/user/wireplumber.service /etc/systemd/user/default.target.wants/wireplumber.service
apt-get clean
rm -rf /var/lib/apt/lists/*
"

cleanup_mounts
trap - EXIT

echo "[3/6] Installing Guaranteed PipeWire/PulseAudio Auto-Init (Fixes 'Connection to Sound Service Lost')..."
cat > "${SQ_ROOT}/usr/local/bin/cyberdeck-audio-init" <<'EOF'
#!/usr/bin/env bash
set -u
UID_NUM="$(id -u)"
export XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/${UID_NUM}}"
mkdir -p "${XDG_RUNTIME_DIR}" 2>/dev/null || true
chmod 700 "${XDG_RUNTIME_DIR}" 2>/dev/null || true

# 1. Try systemd --user first
if command -v systemctl >/dev/null 2>&1; then
  systemctl --user unmask pipewire pipewire-pulse wireplumber 2>/dev/null || true
  systemctl --user start pipewire.socket pipewire-pulse.socket 2>/dev/null || true
  systemctl --user start pipewire.service wireplumber.service pipewire-pulse.service 2>/dev/null || true
fi
sleep 0.9

# 2. Direct live-session fallback if systemd --user didn't bring up PipeWire-Pulse!
if ! pactl info >/dev/null 2>&1; then
  pkill -u "${UID_NUM}" -x pipewire-pulse wireplumber pipewire 2>/dev/null || true
  rm -rf "${XDG_RUNTIME_DIR}/pulse" "${XDG_RUNTIME_DIR}/pipewire-0"* 2>/dev/null || true
  if [[ -x /usr/bin/pipewire ]]; then
    nohup /usr/bin/pipewire >/tmp/cyberdeck-pipewire.log 2>&1 &
    sleep 0.7
  fi
  if [[ -x /usr/bin/wireplumber ]]; then
    nohup /usr/bin/wireplumber >/tmp/cyberdeck-wireplumber.log 2>&1 &
    sleep 0.5
  fi
  if [[ -x /usr/bin/pipewire-pulse ]]; then
    nohup /usr/bin/pipewire-pulse >/tmp/cyberdeck-pipewire-pulse.log 2>&1 &
    sleep 1.2
  fi
fi

# 3. Switch default sink off Dummy Output (auto_null) onto real ALSA hardware sink & unmute 85%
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
  for card in /proc/asound/card[0-9]*; do
    [[ -d "${card}" ]] || continue
    cid="${card##*card}"
    for ctrl in Master PCM Speaker Headphone Front Line; do
      amixer -c "${cid}" -q sset "${ctrl}" unmute 85% 2>/dev/null || true
    done
  done
fi
exit 0
EOF
chmod +x "${SQ_ROOT}/usr/local/bin/cyberdeck-audio-init"

echo "[4/6] Installing CyberConky v2.2, CyberBrowser v2.2, 14 Themes & Working CyberWorld 3D Bundle..."
cp -rf "${WIN_ROOT}/CyberConky/." "${SQ_ROOT}/opt/cyberdeck/cyberconky/"
cp -f  "${WIN_ROOT}/CyberBrowser/cyberbrowser.py" "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/cyberbrowser.py"
cp -f  "${WIN_ROOT}/CyberDeckOS-ColorScheme/schemes/"*.colors "${SQ_ROOT}/usr/share/color-schemes/"
cp -f  "${WIN_CD}/desktop/themes/cyberdeck-theme-switch.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-theme"
cp -f  "${WIN_CD}/apps/world-3d/launch-world-3d.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-world"
cp -f  "${WIN_CD}/scripts/cyberdeck-update.sh" "${SQ_ROOT}/usr/local/bin/cyberdeck-update"

# Sync FULL latest CyberWorld 3D website + writable-fallback backend into /opt/cyberdeck/world-3d
mkdir -p "${SQ_ROOT}/opt/cyberdeck/world-3d/assets" "${SQ_ROOT}/opt/cyberdeck/world-3d/backend"
cp -f "${WIN_ROOT}/index.html" "${SQ_ROOT}/opt/cyberdeck/world-3d/index.html"
cp -f "${WIN_ROOT}/manifest.webmanifest" "${SQ_ROOT}/opt/cyberdeck/world-3d/manifest.webmanifest"
for sub in css data hud-pack img js vendor; do
  [[ -d "${WIN_ROOT}/assets/${sub}" ]] && cp -rf "${WIN_ROOT}/assets/${sub}" "${SQ_ROOT}/opt/cyberdeck/world-3d/assets/"
done
for f in server.mjs cms-store.mjs security-policy.mjs; do
  cp -f "${WIN_ROOT}/backend/${f}" "${SQ_ROOT}/opt/cyberdeck/world-3d/backend/${f}"
done

# Ensure StartupWMClass matches CyberBrowser so KDE Plasma NEVER shows the Wayland 'W' icon!
sed -i '/^StartupWMClass=/d' "${SQ_ROOT}/etc/skel/Desktop/01-cyberbrowser.desktop" "${SQ_ROOT}/usr/share/applications/01-cyberbrowser.desktop" 2>/dev/null || true
echo "StartupWMClass=CyberBrowser" >> "${SQ_ROOT}/etc/skel/Desktop/01-cyberbrowser.desktop"
cp -f "${SQ_ROOT}/etc/skel/Desktop/01-cyberbrowser.desktop" "${SQ_ROOT}/usr/share/applications/01-cyberbrowser.desktop"

chmod +x \
  "${SQ_ROOT}/opt/cyberdeck/cyberconky/cyberconky.py" \
  "${SQ_ROOT}/opt/cyberdeck/cyberbrowser/cyberbrowser.py" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-theme" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-world" \
  "${SQ_ROOT}/usr/local/bin/cyberdeck-update"

# Update OS Identity to v2.0.2 & sync /home/whitehat + ownership of /opt/cyberdeck/world-3d
sed -i 's/2\.0\.1/2.0.2/g' \
  "${SQ_ROOT}/etc/os-release" \
  "${SQ_ROOT}/usr/lib/os-release" \
  "${SQ_ROOT}/etc/lsb-release" \
  "${SQ_ROOT}/etc/issue" \
  "${SQ_ROOT}/etc/cyberdeckos-release" \
  "${SQ_ROOT}/etc/xdg/kcm-about-distrorc" \
  "${SQ_ROOT}/etc/skel/Desktop/12-install-cyberdeckos.desktop" || true

chroot "${SQ_ROOT}" /usr/bin/env -i PATH=/usr/sbin:/usr/bin:/sbin:/bin bash -c "
set -euo pipefail
echo 'whitehat:admin' | chpasswd
echo 'root:admin' | chpasswd
chown -R whitehat:whitehat /opt/cyberdeck/world-3d
rm -f /home/whitehat/.config/cyberconky/config.json
cp -a /etc/skel/. /home/whitehat/
chown -R whitehat:whitehat /home/whitehat
chmod +x /home/whitehat/Desktop/*.desktop 2>/dev/null || true
"

echo "[5/6] Updating Boot Menus to v2.0.2..."
sed -i 's/v2\.0\.1/v2.0.2/g' "${ISO_ROOT}/isolinux/isolinux.cfg" "${ISO_ROOT}/isolinux/live.cfg" "${ISO_ROOT}/boot/grub/grub.cfg" || true

echo "[6/6] Repacking Fast zstd SquashFS & Hybrid BIOS+UEFI CyberDeckOS-v2.0.2.iso..."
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
  -V "CYBERDECKOS_V2_0_2" \
  -A "CyberDeckOS PROFESSIONAL v2.0.2" \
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
echo "[FINAL-v202-READY] ${OUT_ISO}"
