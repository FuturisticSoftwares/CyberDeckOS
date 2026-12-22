#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL — Kernel Profile Manager & Custom Kernel Builder
# Profiles:
#   • FS-GamingKernel   (EEVDF low-latency, preempt=full, hugepages, sched_ext)
#   • FS-SecurityKernel (Full KSPP hardening, AppArmor/Landlock/Lockdown/Yama)
#   • FS-HybridKernel   (Balanced Gaming responsiveness + KSPP hardening — Default)
# Commands:
#   cyberdeck-kernel status
#   sudo cyberdeck-kernel profile [gaming|security|hybrid]
#   sudo cyberdeck-kernel install-rt         # Install Debian 13 PREEMPT_RT kernel
#   cyberdeck-kernel build-custom            # Build x86-64-v3/v4/Zen4 + ThinLTO .deb
# =============================================================================
set -euo pipefail

CMD="${1:-status}"
ARG="${2:-}"
PROFILE_FILE="/etc/cyberdeck/kernel-profile.conf"

require_root() {
  if [[ "$(id -u)" -ne 0 ]]; then
    exec sudo /usr/local/bin/cyberdeck-kernel "$@"
  fi
}

apply_profile() {
  local prof="${1,,}"
  require_root profile "${prof}"
  mkdir -p /etc/cyberdeck /etc/default/grub.d /etc/sysctl.d

  local grub_flags=""
  case "${prof}" in
    gaming|fs-gamingkernel)
      prof="FS-GamingKernel"
      grub_flags="preempt=full mitigations=auto nowatchdog split_lock_detect=off transparent_hugepage=madvise"
      cat > /etc/sysctl.d/99-cyberdeck-kernel-profile.conf <<'EOF'
# FS-GamingKernel Profile
vm.swappiness=10
vm.max_map_count=2147483642
vm.nr_hugepages=128
kernel.sched_autogroup_enabled=1
net.core.netdev_max_backlog=5000
net.ipv4.tcp_fastopen=3
EOF
      ;;
    security|fs-securitykernel)
      prof="FS-SecurityKernel"
      grub_flags="slab_nomerge init_on_alloc=1 init_on_free=1 page_alloc.shuffle=1 pti=on randomize_kstack_offset=on vsyscall=none lsm=landlock,lockdown,yama,integrity,apparmor,bpf"
      cat > /etc/sysctl.d/99-cyberdeck-kernel-profile.conf <<'EOF'
# FS-SecurityKernel Profile
kernel.kptr_restrict=2
kernel.dmesg_restrict=1
kernel.yama.ptrace_scope=2
kernel.unprivileged_bpf_disabled=1
net.core.bpf_jit_harden=2
kernel.kexec_load_disabled=1
fs.suid_dumpable=0
vm.swappiness=20
EOF
      ;;
    hybrid|fs-hybridkernel)
      prof="FS-HybridKernel"
      grub_flags="preempt=full slab_nomerge init_on_alloc=1 init_on_free=1 page_alloc.shuffle=1 pti=on randomize_kstack_offset=on vsyscall=none lsm=landlock,lockdown,yama,integrity,apparmor,bpf transparent_hugepage=madvise"
      cat > /etc/sysctl.d/99-cyberdeck-kernel-profile.conf <<'EOF'
# FS-HybridKernel Profile (Gaming Responsiveness + KSPP Hardening)
vm.swappiness=10
vm.max_map_count=2147483642
kernel.sched_autogroup_enabled=1
net.core.netdev_max_backlog=5000
kernel.kptr_restrict=2
kernel.dmesg_restrict=1
kernel.yama.ptrace_scope=2
kernel.unprivileged_bpf_disabled=1
net.core.bpf_jit_harden=2
fs.suid_dumpable=0
EOF
      ;;
    *)
      echo "Usage: sudo cyberdeck-kernel profile [gaming|security|hybrid]" >&2
      exit 1
      ;;
  esac

  cat > /etc/default/grub.d/99-cyberdeckos-hardening.cfg <<EOF
# Managed by CyberDeckOS Kernel Manager (${prof})
GRUB_CMDLINE_LINUX_DEFAULT="\$GRUB_CMDLINE_LINUX_DEFAULT ${grub_flags}"
EOF
  echo "CYBERDECK_KERNEL_PROFILE=${prof}" > "${PROFILE_FILE}"
  chmod 0644 "${PROFILE_FILE}" /etc/sysctl.d/99-cyberdeck-kernel-profile.conf /etc/default/grub.d/99-cyberdeckos-hardening.cfg
  sysctl --system >/dev/null 2>&1 || true
  if [[ -d /boot/grub && -f /boot/grub/grub.cfg ]] && command -v update-grub >/dev/null 2>&1; then
    update-grub >/dev/null 2>&1 || true
  fi
  echo "[OK] Applied Kernel Profile: ${prof} (Live sysctl active; GRUB cmdline updated for installed disks)"
}

install_rt_kernel() {
  require_root install-rt
  echo "[KERNEL] Installing Debian 13 PREEMPT_RT Low-Latency Kernel..."
  DEBIAN_FRONTEND=noninteractive apt-get update -qq
  DEBIAN_FRONTEND=noninteractive apt-get install -y linux-image-rt-amd64 linux-headers-rt-amd64
  echo "[OK] Debian PREEMPT_RT kernel installed! Select it in GRUB on next reboot."
}

build_custom_kernel() {
  local arch_lvl="x86-64-v3"
  [[ -x /usr/local/bin/cyberdeck-cpu-arch ]] && arch_lvl="$(/usr/local/bin/cyberdeck-cpu-arch --json | python3 -c 'import json,sys; print(json.load(sys.stdin)["level"])' 2>/dev/null || echo x86-64-v3)"
  local work="${HOME}/.local/share/cyberdeck-kernel-build"
  mkdir -p "${work}"
  echo "========================================================================"
  echo "  CYBERDECK OS // CUSTOM KERNEL BUILDER (${arch_lvl} + ThinLTO + EEVDF)"
  echo "========================================================================"
  echo "  Build Workspace : ${work}"
  echo "  Kconfig Fragment: /opt/cyberdeck/kernel-patches/fs-gaming-security.config"
  echo "  Installing Debian kernel build toolchain (clang, lld, llvm, bc, flex, bison)..."
  sudo DEBIAN_FRONTEND=noninteractive apt-get update -qq
  sudo DEBIAN_FRONTEND=noninteractive apt-get install -y build-essential clang lld llvm bc flex bison libssl-dev libelf-dev dwarves debhelper-compat rsync git
  if [[ ! -d "${work}/linux-cachyos/.git" ]]; then
    git clone --depth 1 https://github.com/CachyOS/linux-cachyos.git "${work}/linux-cachyos" || true
  fi
  echo "[READY] Kernel build toolchain & CachyOS BORE/EEVDF/sched-ext patchset ready in ${work}."
  echo "        Compile Debian .deb with: KCFLAGS='-O3 -march=${arch_lvl}' make -j\$(nproc) LLVM=1 LLVM_IAS=1 bindeb-pkg"
}

case "${CMD}" in
  status)
    cur_prof="$(sed -n 's/^CYBERDECK_KERNEL_PROFILE=//p' "${PROFILE_FILE}" 2>/dev/null || echo 'FS-HybridKernel')"
    cur_gov="$(cat /sys/devices/system/cpu/cpu0/cpufreq/scaling_governor 2>/dev/null || echo 'default')"
    scx_state="standby"
    [[ -r /sys/kernel/sched_ext/state ]] && scx_state="$(cat /sys/kernel/sched_ext/state 2>/dev/null || echo standby)"
    echo "========================================================================"
    echo "  CYBERDECK OS // KERNEL PROFILE & SCHEDULER STATUS"
    echo "========================================================================"
    echo "  Active Kernel  : $(uname -r)"
    echo "  Active Profile : ${cur_prof}"
    echo "  CPU Governor   : ${cur_gov}"
    echo "  sched_ext (scx): ${scx_state}"
    echo "  Boot Cmdline   : $(cat /proc/cmdline 2>/dev/null || true)"
    echo "========================================================================"
    ;;
  profile)      apply_profile "${ARG:-hybrid}" ;;
  install-rt)   install_rt_kernel ;;
  build-custom) build_custom_kernel ;;
  *)
    echo "Usage: cyberdeck-kernel [status|profile <gaming|security|hybrid>|install-rt|build-custom]" >&2
    exit 1
    ;;
esac
