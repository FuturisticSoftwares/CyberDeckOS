#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v2.5.0 — Zero-Click Boot-Time GitHub Auto-Sync
# Checks latest remote HEAD SHA once after boot (takes <1s when already synced);
# automatically runs `cyberdeck-update all --github-only` only when a newer
# commit is published — zero manual "11 Update CyberDeck" clicks required!
# =============================================================================
set -u

STATE_FILE="/var/lib/cyberdeckos/last-autosync.sha"
LOG_FILE="/var/log/cyberdeck/autosync.log"
mkdir -p /var/lib/cyberdeckos /var/log/cyberdeck 2>/dev/null || true

# Skip if offline
if ! curl -fsSLI --connect-timeout 5 --max-time 8 "https://api.github.com" >/dev/null 2>&1; then
  exit 0
fi

get_sha() {
  git ls-remote "https://github.com/FuturisticSoftwares/${1}.git" refs/heads/main 2>/dev/null | awk '{print $1}' | head -n1
}

S_OS="$(get_sha CyberDeckOS)"
S_CC="$(get_sha CyberConky)"
S_CB="$(get_sha CyberBrowser)"
S_SP="$(get_sha CyberDeckOS-SplashScreen)"
COMBINED="${S_OS}:${S_CC}:${S_CB}:${S_SP}"
[[ -z "${S_OS}" ]] && exit 0

LAST=""
[[ -f "${STATE_FILE}" ]] && LAST="$(cat "${STATE_FILE}" 2>/dev/null || true)"
if [[ "${COMBINED}" == "${LAST}" ]]; then
  exit 0
fi

echo "[$(date -u +%Y-%m-%dT%H:%M:%SZ)] New upstream commit detected -> auto-syncing CyberDeckOS..." >> "${LOG_FILE}"
if [[ -x /usr/local/bin/cyberdeck-update-launcher ]]; then
  /usr/local/bin/cyberdeck-update-launcher all --github-only >> "${LOG_FILE}" 2>&1 || true
elif [[ -x /usr/local/bin/cyberdeck-update ]]; then
  /usr/local/bin/cyberdeck-update all --github-only >> "${LOG_FILE}" 2>&1 || true
fi
printf '%s\n' "${COMBINED}" > "${STATE_FILE}" 2>/dev/null || true
