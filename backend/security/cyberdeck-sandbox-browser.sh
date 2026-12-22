#!/usr/bin/env bash
# Launch isolated browsing session inside Firejail / Bubblewrap sandbox
set -euo pipefail
TARGET_BIN="$(command -v chromium 2>/dev/null || command -v firefox 2>/dev/null || echo /usr/local/bin/cyberbrowser)"
if command -v firejail >/dev/null 2>&1; then
  if [[ -r /etc/firejail/cyberdeck-browser.profile ]]; then
    exec firejail --profile=/etc/firejail/cyberdeck-browser.profile "${TARGET_BIN}" "$@"
  fi
  exec firejail --private-tmp --noroot --seccomp "${TARGET_BIN}" "$@"
fi
exec "${TARGET_BIN}" "$@"
