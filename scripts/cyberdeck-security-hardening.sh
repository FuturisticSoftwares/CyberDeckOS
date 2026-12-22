#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL — Full-Stack Kernel, Architecture & OS Hardener
# Standards : Linux Kernel Self-Protection Project (KSPP) + CIS Benchmark
# Commands  :
#   sudo cyberdeck-harden              # Apply full Kernel/OS hardening + seal
#   sudo cyberdeck-harden --apply      # Apply hardening + SHA-256 integrity seal
#   sudo cyberdeck-harden --seal       # Re-seal SHA-256 tamper manifest
#   sudo cyberdeck-harden --verify     # Verify zero tampering on OS & apps
#   sudo cyberdeck-harden --audit      # Full live kernel/network/app audit
# =============================================================================
set -euo pipefail

MODE="${1:---apply}"
INTEGRITY_DIR="/etc/cyberdeck/integrity"
MANIFEST_FILE="${INTEGRITY_DIR}/sha256-manifest.seal"

require_root() {
  if [[ "$(id -u)" -ne 0 ]]; then
    echo "[ERROR] Run with sudo: sudo cyberdeck-harden ${MODE}" >&2
    exit 1
  fi
}

apply_kernel_hardening() {
  echo "[1/7] Applying KSPP Kernel Self-Protection & Network Stack Hardening..."
  mkdir -p /etc/sysctl.d /etc/modprobe.d /etc/security/limits.d /etc/systemd/coredump.conf.d /etc/default/grub.d

  cat > /etc/sysctl.d/99-cyberdeckos-security.conf <<'EOF'
# =============================================================================
# CyberDeckOS PROFESSIONAL — Hardened Kernel, Anti-Debug & Network Sysctl
# =============================================================================

# --- Kernel Memory, KASLR & Anti-Reverse-Engineering / Anti-Debug Shield ---
kernel.kptr_restrict=2
kernel.dmesg_restrict=1
kernel.yama.ptrace_scope=2
kernel.perf_event_paranoid=3
kernel.unprivileged_bpf_disabled=1
net.core.bpf_jit_harden=2
kernel.kexec_load_disabled=1
kernel.sysrq=0
kernel.randomize_va_space=2
vm.mmap_min_addr=65536
dev.tty.ldisc_autoload=0
kernel.core_uses_pid=1

# --- Filesystem & Anti-Privilege-Escalation Shield ---
fs.suid_dumpable=0
fs.protected_hardlinks=1
fs.protected_symlinks=1
fs.protected_fifos=2
fs.protected_regular=2

# --- Hardened IPv4 / IPv6 Network Stack (Anti-Spoofing, Anti-MITM, Anti-SYN) ---
net.ipv4.tcp_syncookies=1
net.ipv4.tcp_rfc1337=1
net.ipv4.tcp_timestamps=0
net.ipv4.conf.all.rp_filter=1
net.ipv4.conf.default.rp_filter=1
net.ipv4.conf.all.accept_redirects=0
net.ipv4.conf.default.accept_redirects=0
net.ipv4.conf.all.secure_redirects=0
net.ipv4.conf.default.secure_redirects=0
net.ipv4.conf.all.send_redirects=0
net.ipv4.conf.default.send_redirects=0
net.ipv4.conf.all.accept_source_route=0
net.ipv4.conf.default.accept_source_route=0
net.ipv4.icmp_echo_ignore_broadcasts=1
net.ipv4.icmp_ignore_bogus_error_responses=1
net.ipv4.conf.all.log_martians=1
net.ipv6.conf.all.accept_redirects=0
net.ipv6.conf.default.accept_redirects=0
net.ipv6.conf.all.accept_source_route=0
net.ipv6.conf.default.accept_source_route=0
net.ipv6.conf.all.accept_ra=0
net.ipv6.conf.default.accept_ra=0

# --- Desktop & Low-RAM Performance Stability ---
vm.swappiness=20
vm.vfs_cache_pressure=50
vm.dirty_ratio=10
vm.dirty_background_ratio=5
kernel.sched_autogroup_enabled=1
EOF
  chmod 0644 /etc/sysctl.d/99-cyberdeckos-security.conf

  # Disable unprivileged & systemd core dumps (prevents memory/secret extraction!)
  cat > /etc/security/limits.d/99-cyberdeckos-nocore.conf <<'EOF'
* hard core 0
* soft core 0
EOF
  chmod 0644 /etc/security/limits.d/99-cyberdeckos-nocore.conf

  cat > /etc/systemd/coredump.conf.d/99-cyberdeckos.conf <<'EOF'
[Coredump]
Storage=none
ProcessSizeMax=0
EOF
  chmod 0644 /etc/systemd/coredump.conf.d/99-cyberdeckos.conf

  # Blacklist legacy exploitable protocols, exotic filesystems & DMA buses
  cat > /etc/modprobe.d/99-cyberdeckos-blacklist.conf <<'EOF'
# CyberDeckOS Kernel Module Attack-Surface Reduction
install dccp /bin/false
install sctp /bin/false
install rds /bin/false
install tipc /bin/false
install n-hdlc /bin/false
install ax25 /bin/false
install netrom /bin/false
install x25 /bin/false
install rose /bin/false
install decnet /bin/false
install econet /bin/false
install af_802154 /bin/false
install ipx /bin/false
install appletalk /bin/false
install psnap /bin/false
install p8023 /bin/false
install p8022 /bin/false
install can /bin/false
install atm /bin/false
install cramfs /bin/false
install freevxfs /bin/false
install jffs2 /bin/false
install hfs /bin/false
install hfsplus /bin/false
install udf /bin/false
install firewire-core /bin/false
install thunderbolt /bin/false
EOF
  chmod 0644 /etc/modprobe.d/99-cyberdeckos-blacklist.conf

  # Hardened GRUB Kernel Boot Parameters (for disk installs & rebuilds)
  cat > /etc/default/grub.d/99-cyberdeckos-hardening.cfg <<'EOF'
GRUB_CMDLINE_LINUX_DEFAULT="$GRUB_CMDLINE_LINUX_DEFAULT slab_nomerge init_on_alloc=1 init_on_free=1 page_alloc.shuffle=1 pti=on randomize_kstack_offset=on vsyscall=none lsm=landlock,lockdown,yama,integrity,apparmor,bpf"
EOF
  chmod 0644 /etc/default/grub.d/99-cyberdeckos-hardening.cfg

  sysctl --system >/dev/null 2>&1 || true
  if [[ -d /boot/grub && -f /boot/grub/grub.cfg ]] && command -v update-grub >/dev/null 2>&1; then
    update-grub >/dev/null 2>&1 || true
  fi
}

apply_firewall_and_services() {
  echo "[2/7] Locking Down Inbound Firewall (UFW Default-Deny) & Localhost Services..."
  if command -v ufw >/dev/null 2>&1; then
    ufw --force default deny incoming >/dev/null 2>&1 || true
    ufw --force default allow outgoing >/dev/null 2>&1 || true
    ufw --force enable >/dev/null 2>&1 || true
  fi

  # Lock Ollama strictly to loopback 127.0.0.1:11434 (never 0.0.0.0!)
  mkdir -p /etc/systemd/system/ollama.service.d
  cat > /etc/systemd/system/ollama.service.d/99-cyberdeckos-loopback.conf <<'EOF'
[Service]
Environment="OLLAMA_HOST=127.0.0.1:11434"
Environment="OLLAMA_ORIGINS=http://127.0.0.1:*,http://localhost:*"
NoNewPrivileges=true
PrivateTmp=true
ProtectSystem=full
EOF
  chmod 0644 /etc/systemd/system/ollama.service.d/99-cyberdeckos-loopback.conf

  echo "[3/7] Hardening SSH Configuration & Enabling AppArmor MAC..."
  mkdir -p /etc/ssh/sshd_config.d
  cat > /etc/ssh/sshd_config.d/99-cyberdeckos-hardening.conf <<'EOF'
# CyberDeckOS Zero-Trust SSH Hardening
Protocol 2
PermitRootLogin no
PermitEmptyPasswords no
PasswordAuthentication no
KbdInteractiveAuthentication no
MaxAuthTries 3
MaxSessions 2
X11Forwarding no
AllowTcpForwarding no
AllowAgentForwarding no
ClientAliveInterval 300
ClientAliveCountMax 2
LoginGraceTime 30
EOF
  chmod 0644 /etc/ssh/sshd_config.d/99-cyberdeckos-hardening.conf
  systemctl disable --now ssh.service sshd.service >/dev/null 2>&1 || true
  systemctl enable --now apparmor.service >/dev/null 2>&1 || true
  systemctl daemon-reload >/dev/null 2>&1 || true
}

apply_permissions_and_antitamper() {
  echo "[4/7] Applying Root-Owned Anti-Tamper Permissions to /opt/cyberdeck & System Files..."
  chmod 0700 /root 2>/dev/null || true
  chmod 0600 /etc/crontab 2>/dev/null || true
  for d in /etc/cron.d /etc/cron.daily /etc/cron.hourly /etc/cron.monthly /etc/cron.weekly; do
    [[ -d "${d}" ]] && chmod 0700 "${d}" 2>/dev/null || true
  done
  [[ -f /etc/shadow ]] && chmod 0640 /etc/shadow 2>/dev/null || true
  [[ -f /etc/gshadow ]] && chmod 0640 /etc/gshadow 2>/dev/null || true

  # Lock /opt/cyberdeck read-only to non-root users (defeats drive-by tampering by browser/user procs!)
  if [[ -d /opt/cyberdeck ]]; then
    chown -R root:root /opt/cyberdeck 2>/dev/null || true
    find /opt/cyberdeck -type d -exec chmod 0755 {} + 2>/dev/null || true
    find /opt/cyberdeck -type f ! -name "*.py" ! -name "*.sh" -exec chmod 0644 {} + 2>/dev/null || true
    find /opt/cyberdeck -type f \( -name "*.py" -o -name "*.sh" \) -exec chmod 0755 {} + 2>/dev/null || true
    # Strip any accidental UTF-8 BOMs from Python/Shell scripts
    python3 - <<'PYBOM' 2>/dev/null || true
from pathlib import Path
for root in [Path("/opt/cyberdeck"), Path("/usr/local/bin")]:
    if not root.exists():
        continue
    for p in root.rglob("*"):
        if p.is_file() and p.suffix in (".py", ".sh"):
            try:
                b = p.read_bytes()
                if b.startswith(b"\xef\xbb\xbf"):
                    p.write_bytes(b[3:])
            except Exception:
                pass
PYBOM
    # Pre-compile verified Python bytecode for fast, clean execution
    python3 -m compileall -q /opt/cyberdeck 2>/dev/null || true
  fi

  # Remove any exposed internal guides/docs if present inside /opt/cyberdeck
  find /opt/cyberdeck -maxdepth 3 -type d -name "docs" -exec rm -rf {} + 2>/dev/null || true
  find /opt/cyberdeck -maxdepth 3 -type f \( -iname "*GUIDE*.md" -o -iname "*HOW-TO*.md" -o -iname "*MANUAL*.md" \) -delete 2>/dev/null || true
}

seal_integrity_manifest() {
  echo "[5/7] Sealing Cryptographic SHA-256 Anti-Tamper Manifest..."
  mkdir -p "${INTEGRITY_DIR}"
  chmod 0700 "${INTEGRITY_DIR}"
  local tmp_seal
  tmp_seal="$(mktemp)"
  {
    find /usr/local/bin -maxdepth 1 -type f -name "cyber*" 2>/dev/null | sort
    for f in /etc/sysctl.d/99-cyberdeckos-security.conf /etc/modprobe.d/99-cyberdeckos-blacklist.conf /etc/security/limits.d/99-cyberdeckos-nocore.conf /etc/profile.d/cyberdeck-banner.sh /etc/ssh/sshd_config.d/99-cyberdeckos-hardening.conf; do
      [[ -f "${f}" ]] && echo "${f}"
    done
    if [[ -d /opt/cyberdeck ]]; then
      find /opt/cyberdeck -type f \( -name "*.py" -o -name "*.sh" -o -name "*.js" -o -name "*.mjs" -o -name "*.html" -o -name "*.css" \) 2>/dev/null | sort
    fi
  } | xargs -r sha256sum > "${tmp_seal}"
  mv -f "${tmp_seal}" "${MANIFEST_FILE}"
  chmod 0600 "${MANIFEST_FILE}"
  local cnt
  cnt="$(wc -l < "${MANIFEST_FILE}" | tr -d ' ')"
  echo "      Sealed ${cnt} critical OS binaries, kernel configs & CyberDeckOS application files -> ${MANIFEST_FILE}"
}

install_integrity_timer() {
  echo "[6/7] Installing Boot-Time Anti-Tamper Integrity Verifier Service..."
  cat > /etc/systemd/system/cyberdeck-integrity.service <<'EOF'
[Unit]
Description=CyberDeckOS Kernel Hardening & SHA-256 Anti-Tamper Verification
After=local-fs.target

[Service]
Type=oneshot
ExecStart=/usr/local/bin/cyberdeck-harden --verify
RemainAfterExit=yes

[Install]
WantedBy=multi-user.target
EOF
  systemctl daemon-reload >/dev/null 2>&1 || true
  systemctl enable cyberdeck-integrity.service >/dev/null 2>&1 || true
}

verify_integrity() {
  if [[ ! -f "${MANIFEST_FILE}" ]]; then
    echo "[WARN] No integrity manifest sealed yet. Run: sudo cyberdeck-harden --seal"
    return 1
  fi
  echo "[VERIFY] Checking cryptographic SHA-256 anti-tamper manifest..."
  if sha256sum -c --quiet "${MANIFEST_FILE}"; then
    local cnt
    cnt="$(wc -l < "${MANIFEST_FILE}" | tr -d ' ')"
    echo "[PASS] ALL ${cnt} sealed CyberDeckOS binaries, kernel configs & apps verified intact (0 tampered)!"
    return 0
  else
    echo "[ALERT] TAMPERING OR MODIFICATION DETECTED! Review modified files above or run cyberdeck-update + sudo cyberdeck-harden --seal." >&2
    return 2
  fi
}

run_audit() {
  echo "========================================================================"
  echo "  CYBERDECK OS PROFESSIONAL // FULL-STACK SECURITY & KERNEL AUDIT"
  echo "========================================================================"
  local pass=0 total=0

  chk() {
    local label="$1" cond="$2" detail="$3"
    total=$((total + 1))
    if [[ "${cond}" == "PASS" ]]; then
      pass=$((pass + 1))
      printf "  [PASS] %-42s : %s\n" "${label}" "${detail}"
    else
      printf "  [WARN] %-42s : %s\n" "${label}" "${detail}"
    fi
  }

  local kptr dmesg yama bpf aslr syncook core_lim
  kptr="$(sysctl -n kernel.kptr_restrict 2>/dev/null || echo 0)"
  dmesg="$(sysctl -n kernel.dmesg_restrict 2>/dev/null || echo 0)"
  yama="$(sysctl -n kernel.yama.ptrace_scope 2>/dev/null || echo 0)"
  bpf="$(sysctl -n kernel.unprivileged_bpf_disabled 2>/dev/null || echo 0)"
  aslr="$(sysctl -n kernel.randomize_va_space 2>/dev/null || echo 0)"
  syncook="$(sysctl -n net.ipv4.tcp_syncookies 2>/dev/null || echo 0)"
  core_lim="$(sysctl -n fs.suid_dumpable 2>/dev/null || echo 1)"

  chk "Kernel Pointer Hide (kptr_restrict)" "$([[ "${kptr}" -ge 2 ]] && echo PASS || echo WARN)" "kptr_restrict=${kptr}"
  chk "Kernel Log Lock (dmesg_restrict)" "$([[ "${dmesg}" == "1" ]] && echo PASS || echo WARN)" "dmesg_restrict=${dmesg}"
  chk "Anti-Debug / Anti-RE (yama.ptrace_scope)" "$([[ "${yama}" -ge 2 ]] && echo PASS || echo WARN)" "ptrace_scope=${yama} (root-only)"
  chk "eBPF Exploit Lock (unprivileged_bpf)" "$([[ "${bpf}" -ge 1 ]] && echo PASS || echo WARN)" "unprivileged_bpf_disabled=${bpf}"
  chk "Full ASLR (randomize_va_space)" "$([[ "${aslr}" == "2" ]] && echo PASS || echo WARN)" "randomize_va_space=${aslr}"
  chk "SYN-Flood Shield (tcp_syncookies)" "$([[ "${syncook}" == "1" ]] && echo PASS || echo WARN)" "tcp_syncookies=${syncook}"
  chk "SUID Core Dump Block (suid_dumpable)" "$([[ "${core_lim}" == "0" ]] && echo PASS || echo WARN)" "suid_dumpable=${core_lim}"
  chk "Kernel Module Attack Blacklist" "$([[ -f /etc/modprobe.d/99-cyberdeckos-blacklist.conf ]] && echo PASS || echo WARN)" "/etc/modprobe.d/99-cyberdeckos-blacklist.conf"

  local ufw_st="inactive"
  command -v ufw >/dev/null 2>&1 && ufw_st="$(ufw status 2>/dev/null | head -n 1 || echo inactive)"
  chk "Default-Deny Inbound Firewall (UFW)" "$(echo "${ufw_st}" | grep -qi "active" && echo PASS || echo WARN)" "${ufw_st}"

  local aa_st="inactive"
  systemctl is-active --quiet apparmor 2>/dev/null && aa_st="active"
  chk "AppArmor Mandatory Access Control" "$([[ "${aa_st}" == "active" ]] && echo PASS || echo WARN)" "${aa_st}"

  local pub_ports
  pub_ports="$(ss -tuln 2>/dev/null | awk 'NR>1 && $5 !~ /^(127\.|\[::1\]|::1)/ && $5 ~ /:[0-9]+$/ {print $5}' | tr '\n' ' ' | sed 's/ $//')"
  chk "Zero Exposed Non-Loopback TCP/UDP Ports" "$([[ -z "${pub_ports}" ]] && echo PASS || echo WARN)" "${pub_ports:-NONE (100% Loopback-Only)}"

  local seal_st="WARN" seal_msg="Not sealed yet"
  if [[ -f "${MANIFEST_FILE}" ]] && sha256sum -c --quiet "${MANIFEST_FILE}" 2>/dev/null; then
    seal_st="PASS"
    seal_msg="$(wc -l < "${MANIFEST_FILE}" | tr -d ' ') files verified intact"
  fi
  chk "SHA-256 Anti-Tamper Integrity Seal" "${seal_st}" "${seal_msg}"

  echo "------------------------------------------------------------------------"
  echo "  SECURITY POSTURE SCORE: ${pass}/${total} CHECKS PASSED"
  echo "========================================================================"
}

case "${MODE}" in
  --apply)
    require_root
    apply_kernel_hardening
    apply_firewall_and_services
    apply_permissions_and_antitamper
    seal_integrity_manifest
    install_integrity_timer
    echo "[7/7] Running Verification Audit..."
    run_audit
    ;;
  --seal)
    require_root
    apply_permissions_and_antitamper
    seal_integrity_manifest
    ;;
  --verify)
    require_root
    verify_integrity
    ;;
  --audit)
    require_root
    run_audit
    ;;
  *)
    echo "Usage: sudo cyberdeck-harden [--apply|--seal|--verify|--audit]" >&2
    exit 1
    ;;
esac
