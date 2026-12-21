#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v2.0 — CyberWorld 3D & TerminalDeck Launcher
# Starts the local loopback engine (127.0.0.1:8765) and launches CyberBrowser
# to the TerminalDeck -> CyberWorld gate (login admin <your-os-user>).
# =============================================================================
set -euo pipefail

WORLD_DIR="/opt/cyberdeck/world-3d"
PORT="${CYBERDECK_WORLD_PORT:-8765}"
OS_USER="$(whoami 2>/dev/null || echo whitehat)"
URL="http://127.0.0.1:${PORT}/index.html?osuser=${OS_USER}"

if ! python3 -c "import socket; s=socket.create_connection(('127.0.0.1', ${PORT}), 0.3); s.close()" 2>/dev/null; then
  if [[ -f "${WORLD_DIR}/backend/server.mjs" ]] && command -v node >/dev/null 2>&1; then
    nohup node "${WORLD_DIR}/backend/server.mjs" "${PORT}" >/tmp/cyberdeck-world3d.log 2>&1 &
    for _ in $(seq 1 25); do
      sleep 0.2
      if python3 -c "import socket; s=socket.create_connection(('127.0.0.1', ${PORT}), 0.2); s.close()" 2>/dev/null; then
        break
      fi
    done
  fi
fi

exec /usr/local/bin/cyberbrowser "${URL}"
