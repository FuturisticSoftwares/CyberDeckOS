#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v1.0.0 — WORLD 3D Earth & Cyber-Orbital OSINT Launcher
# Starts the local loopback WORLD 3D + TerminalDeck engine (127.0.0.1:8765)
# and launches directly inside CyberBrowser v1.0.0!
# =============================================================================
set -euo pipefail

WORLD_DIR="/opt/cyberdeck/world-3d"
PORT="${CYBERDECK_WORLD_PORT:-8765}"
URL="http://127.0.0.1:${PORT}/index.html?open=world"

# Ensure local Node.js WORLD 3D telemetry server is running on loopback only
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
