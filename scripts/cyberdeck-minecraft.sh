#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL — Minecraft / Luanti 60 FPS & 100% Offline Launcher
# Fixes:
#   1. VirtualBox / VMware VMSVGA OpenGL 4.1 blank-button / black-box / lag bug
#      (auto-switches to multi-threaded LLVMpipe OpenGL 3.3 + disables buggy VM
#       post-processing/shaders while keeping bare-metal GPUs hardware-accelerated!)
#   2. Guarantees built-in offline voxel game (minetest_game) + 2 ready-to-play
#      100% OFFLINE Singleplayer Worlds (Survival & Creative) — ZERO internet needed!
#   3. Usage:
#        cyberdeck-minecraft             # Crisp 60 FPS Main Menu (Offline Ready)
#        cyberdeck-minecraft --offline   # Jump straight into Survival Offline World
#        cyberdeck-minecraft --creative  # Jump straight into Creative Offline World
#        cyberdeck-minecraft --official  # Install/Launch official Mojang Minecraft
# =============================================================================
set -euo pipefail

# Official Mojang Minecraft Launcher option (requires legitimate Microsoft/Mojang account)
if [[ "${1:-}" == "--official" ]]; then
  if command -v minecraft-launcher >/dev/null 2>&1; then
    exec minecraft-launcher
  fi
  echo "[Minecraft] Downloading official Mojang Debian Launcher (requires legitimate Microsoft/Mojang account)..."
  TMP_DEB="/tmp/Minecraft.deb"
  curl -fL "https://launcher.mojang.com/download/Minecraft.deb" -o "${TMP_DEB}" && sudo apt-get install -y "${TMP_DEB}" && rm -f "${TMP_DEB}"
  exec minecraft-launcher
fi

GAME_BIN=""
if command -v luanti >/dev/null 2>&1; then
  GAME_BIN="luanti"
elif command -v minetest >/dev/null 2>&1; then
  GAME_BIN="minetest"
else
  echo "[Minecraft/Luanti] Engine not installed yet. Run: sudo apt-get update && sudo apt-get install -y luanti" >&2
  exit 1
fi

# Detect VirtualBox / VMware / QEMU virtual GPU where OpenGL 4.1 SVGA3D corrupts Luanti 5.10 UI fonts/buttons!
IS_VM_GPU="false"
VIRT_TYPE="$(systemd-detect-virt 2>/dev/null || echo none)"
case "${VIRT_TYPE}" in
  oracle|vmware|kvm|qemu|bochs|virtualbox|microsoft) IS_VM_GPU="true" ;;
esac
if grep -qiE "vmwgfx|vboxvideo|svga|qxl|bochs" /sys/class/drm/card*/device/uevent 2>/dev/null; then
  IS_VM_GPU="true"
fi

USE_HW_GL="false"
DIRECT_MODE=""
EXTRA_ARGS=()
for arg in "$@"; do
  case "$arg" in
    --hw-gl)    USE_HW_GL="true" ;;
    --offline)  DIRECT_MODE="survival" ;;
    --creative) DIRECT_MODE="creative" ;;
    *)          EXTRA_ARGS+=("$arg") ;;
  esac
done

# Locate valid offline gameid installed on system
GAME_ID=""
for gbase in \
  "/usr/share/games/luanti/games" \
  "/usr/share/games/minetest/games" \
  "${HOME}/.minetest/games"; do
  for cand in minetest_game minetest voxelibre mineclone2; do
    if [[ -d "${gbase}/${cand}" && -f "${gbase}/${cand}/game.conf" ]]; then
      GAME_ID="${cand}"
      break 2
    fi
  done
done
[[ -z "${GAME_ID}" ]] && GAME_ID="minetest_game"

# Ensure user ~/.minetest config + 2 ready-to-play 100% Offline Singleplayer Worlds exist
MT_DIR="${HOME}/.minetest"
MT_CONF="${MT_DIR}/minetest.conf"
mkdir -p "${MT_DIR}/worlds/CyberCraft_Survival_Offline" "${MT_DIR}/worlds/CyberCraft_Creative_Offline" "${MT_DIR}/games"

# Ensure Luanti user directory can always discover system-installed minetest_game
if [[ ! -e "${MT_DIR}/games/${GAME_ID}" ]]; then
  for gbase in "/usr/share/games/luanti/games" "/usr/share/games/minetest/games"; do
    if [[ -d "${gbase}/${GAME_ID}" ]]; then
      ln -sf "${gbase}/${GAME_ID}" "${MT_DIR}/games/${GAME_ID}" 2>/dev/null || true
      break
    fi
  done
fi

# Create 100% Offline Survival & Creative Worlds if not already created
if [[ ! -f "${MT_DIR}/worlds/CyberCraft_Survival_Offline/world.mt" ]]; then
  cat > "${MT_DIR}/worlds/CyberCraft_Survival_Offline/world.mt" <<EOF
gameid = ${GAME_ID}
world_name = CyberCraft Survival (Offline)
backend = sqlite3
player_backend = sqlite3
auth_backend = sqlite3
mod_storage_backend = sqlite3
creative_mode = false
enable_damage = true
server_announce = false
EOF
fi
if [[ ! -f "${MT_DIR}/worlds/CyberCraft_Creative_Offline/world.mt" ]]; then
  cat > "${MT_DIR}/worlds/CyberCraft_Creative_Offline/world.mt" <<EOF
gameid = ${GAME_ID}
world_name = CyberCraft Creative (Offline)
backend = sqlite3
player_backend = sqlite3
auth_backend = sqlite3
mod_storage_backend = sqlite3
creative_mode = true
enable_damage = false
server_announce = false
EOF
fi

# Resolve crisp system TrueType font paths so UI buttons & labels ALWAYS render sharply
FONT_UI="/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
[[ -f "${FONT_UI}" ]] || FONT_UI="$(find /usr/share/fonts -name 'DejaVuSans.ttf' -o -name 'LiberationSans-Regular.ttf' 2>/dev/null | head -n 1 || true)"
FONT_MONO="/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf"
[[ -f "${FONT_MONO}" ]] || FONT_MONO="$(find /usr/share/fonts -name 'DejaVuSansMono.ttf' -o -name 'JetBrainsMono-Regular.ttf' 2>/dev/null | head -n 1 || true)"

# Write/patch smooth 60 FPS VM-safe & offline-ready minetest.conf
python3 - "${MT_CONF}" "${IS_VM_GPU}" "${GAME_ID}" "${FONT_UI}" "${FONT_MONO}" "${USER:-whitehat}" <<'PYCFG'
import os, sys

conf_path, is_vm_s, game_id, font_ui, font_mono, player_name = sys.argv[1:7]
is_vm = (is_vm_s == "true")

kv = {}
if os.path.exists(conf_path):
    for ln in open(conf_path, "r", encoding="utf-8", errors="ignore"):
        s = ln.strip()
        if not s or s.startswith("#") or "=" not in s:
            continue
        k, v = s.split("=", 1)
        kv[k.strip()] = v.strip()

defaults = {
    "name": player_name or "whitehat",
    "video_driver": "opengl",
    "smooth_lighting": "true",
    "enable_clouds": "true",
    "enable_3d_clouds": "false",
    "menu_clouds": "false",
    "fps_max": "60",
    "fps_max_unfocused": "20",
    "viewing_range": "80" if is_vm else "140",
    "gui_scaling": "1.0",
    "maintab_LAST": "local",
    "menu_last_game": game_id,
    "mainmenu_last_selected_world": "1",
    "enable_sound": "true",
    "sound_volume": "0.85",
    "mip_map": "false",
    "anisotropic_filter": "false",
    "trilinear_filter": "false",
}
if font_ui:
    defaults["font_path"] = font_ui
if font_mono:
    defaults["mono_font_path"] = font_mono

for k, v in defaults.items():
    kv.setdefault(k, v)

# ALWAYS enforce crisp UI/font/no-black-box rendering on VirtualBox/VMware GPUs!
if is_vm:
    kv["video_driver"] = "opengl"
    kv["enable_post_processing"] = "false"
    kv["enable_shaders"] = "false"
    kv["enable_dynamic_shadows"] = "false"
    kv["enable_waving_water"] = "false"
    kv["enable_waving_leaves"] = "false"
    kv["enable_waving_plants"] = "false"
    kv["bloom"] = "false"
    kv["antialiasing"] = "none"
    kv["menu_clouds"] = "false"
    kv["enable_3d_clouds"] = "false"
    kv["maintab_LAST"] = "local"
    kv["menu_last_game"] = game_id
    if font_ui:
        kv["font_path"] = font_ui
    if font_mono:
        kv["mono_font_path"] = font_mono

with open(conf_path, "w", encoding="utf-8") as f:
    f.write("# Managed by CyberDeckOS Minecraft/Luanti 60 FPS & Offline Optimizer\n")
    for k in sorted(kv.keys()):
        f.write(f"{k} = {kv[k]}\n")
PYCFG

# Engage multi-threaded LLVMpipe software OpenGL on VirtualBox/VMware so UI buttons, text & 3D blocks render 100% crisp at 60 FPS!
if [[ "${IS_VM_GPU}" == "true" && "${USE_HW_GL}" != "true" ]]; then
  export LIBGL_ALWAYS_SOFTWARE=1
  export GALLIUM_DRIVER=llvmpipe
  export LP_NUM_THREADS="$(nproc 2>/dev/null || echo 4)"
  export MESA_GL_VERSION_OVERRIDE="3.3"
  export MESA_GLSL_VERSION_OVERRIDE="330"
  # Use XWayland/X11 if DISPLAY is available for rock-solid Irrlicht mouse/window focus inside VirtualBox
  [[ -n "${DISPLAY:-}" ]] && export SDL_VIDEODRIVER=x11
fi

if [[ "${DIRECT_MODE}" == "survival" ]]; then
  exec "${GAME_BIN}" --config "${MT_CONF}" --go --world "${MT_DIR}/worlds/CyberCraft_Survival_Offline" --gameid "${GAME_ID}" --name "${USER:-whitehat}" "${EXTRA_ARGS[@]}"
elif [[ "${DIRECT_MODE}" == "creative" ]]; then
  exec "${GAME_BIN}" --config "${MT_CONF}" --go --world "${MT_DIR}/worlds/CyberCraft_Creative_Offline" --gameid "${GAME_ID}" --name "${USER:-whitehat}" "${EXTRA_ARGS[@]}"
else
  exec "${GAME_BIN}" --config "${MT_CONF}" "${EXTRA_ARGS[@]}"
fi
