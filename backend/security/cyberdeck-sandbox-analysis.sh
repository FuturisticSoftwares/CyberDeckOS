#!/usr/bin/env bash
# Launch offline air-gapped forensic/malware analysis shell inside Firejail / Bubblewrap
set -euo pipefail
echo "========================================================================"
echo "  CYBERDECK OS // AIR-GAPPED SECURE ANALYSIS SANDBOX (NET=NONE, PRIVATE)"
echo "========================================================================"
if command -v firejail >/dev/null 2>&1; then
  exec firejail --net=none --private --private-tmp --noroot --caps.drop=all --seccomp -- /bin/bash
elif command -v bwrap >/dev/null 2>&1; then
  exec bwrap --unshare-all --ro-bind /usr /usr --ro-bind /lib /lib --ro-bind /bin /bin --ro-bind /sbin /sbin --ro-bind /etc /etc --proc /proc --dev /dev --tmpfs /tmp --tmpfs /home --die-with-parent /bin/bash
else
  echo "[WARN] Install firejail or bubblewrap: sudo apt install -y firejail bubblewrap"
  exit 1
fi
