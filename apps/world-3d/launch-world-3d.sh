#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v2.0.2 — CyberWorld 3D & TerminalDeck Launcher
# Starts the local loopback engine (127.0.0.1:8765) with writable per-user
# runtime dir (zero EACCES crashes!) and launches CyberBrowser straight to
# GOD'S EYE // CYBER WARFARE OSINT & REAL 3D EARTH.
# =============================================================================
set -euo pipefail

WORLD_DIR="/opt/cyberdeck/world-3d"
PORT="${CYBERDECK_WORLD_PORT:-8765}"
OS_USER="$(whoami 2>/dev/null || echo whitehat)"
EXTRA_QS=""
if [[ "${1:-}" == "--pin" && -n "${2:-}" && -n "${3:-}" ]]; then
  PIN_LAT="$2"
  PIN_LON="$3"
  PIN_LBL="${4:-Traced Target}"
  PIN_MODE="${5:-openfreemap3d}"
  ENC_LBL="$(python3 -c 'import sys,urllib.parse; print(urllib.parse.quote(sys.argv[1]))' "${PIN_LBL}" 2>/dev/null || echo "Traced")"
  EXTRA_QS="&pinlat=${PIN_LAT}&pinlon=${PIN_LON}&pinlabel=${ENC_LBL}&mapmode=${PIN_MODE}"
fi
URL="http://127.0.0.1:${PORT}/index.html?osuser=${OS_USER}&world=1&cyberbrowser=1${EXTRA_QS}"
export FS_RUNTIME_DIR="${HOME}/.local/share/cyberdeck-world"
mkdir -p "${FS_RUNTIME_DIR}"

server_ready() {
  python3 -c "import socket; s=socket.create_connection(('127.0.0.1', ${PORT}), 0.3); s.close()" 2>/dev/null
}

if ! server_ready; then
  if [[ -f "${WORLD_DIR}/backend/server.mjs" ]] && command -v node >/dev/null 2>&1; then
    nohup env FS_RUNTIME_DIR="${FS_RUNTIME_DIR}" node "${WORLD_DIR}/backend/server.mjs" "${PORT}" >/tmp/cyberdeck-world3d.log 2>&1 &
    for _ in $(seq 1 35); do
      sleep 0.2
      if server_ready; then break; fi
    done
  fi
  # Guaranteed fallback static server if node failed for any reason
  if ! server_ready && [[ -f "${WORLD_DIR}/index.html" ]]; then
    nohup python3 -m http.server "${PORT}" --bind 127.0.0.1 --directory "${WORLD_DIR}" >/tmp/cyberdeck-world3d-http.log 2>&1 &
    for _ in $(seq 1 20); do
      sleep 0.2
      if server_ready; then break; fi
    done
  fi
fi

if [[ "${1:-}" == "--server-only" ]]; then
  exit 0
fi

exec /usr/local/bin/cyberbrowser "${URL}"
