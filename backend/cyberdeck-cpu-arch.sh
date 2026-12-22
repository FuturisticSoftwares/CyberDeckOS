#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL — CPU Microarchitecture & Handheld Profile Detector
# Detects x86-64-v1/v2/v3/v4, AMD Zen 4/5, Intel Core, Steam Deck & ROG Ally,
# and generates optimal compiler flags (-march, ThinLTO, PGO) for local builds.
# =============================================================================
set -euo pipefail

MODE="${1:---detect}"
CPUINFO="/proc/cpuinfo"
DMI_PROD="$(cat /sys/class/dmi/id/product_name 2>/dev/null || echo 'Generic-PC')"
DMI_VENDOR="$(cat /sys/class/dmi/id/sys_vendor 2>/dev/null || echo 'Unknown')"

detect_vendor() {
  awk -F: '/vendor_id/{gsub(/^[ \t]+/,"",$2); print $2; exit}' "${CPUINFO}" 2>/dev/null || echo "Unknown"
}

detect_model() {
  awk -F: '/model name/{gsub(/^[ \t]+/,"",$2); print $2; exit}' "${CPUINFO}" 2>/dev/null || echo "Unknown CPU"
}

has_flag() {
  grep -m1 '^flags' "${CPUINFO}" 2>/dev/null | grep -qw "$1"
}

detect_x86_level() {
  local arch
  arch="$(uname -m)"
  if [[ "${arch}" != "x86_64" ]]; then
    echo "${arch}"
    return
  fi
  local lvl="x86-64"
  if has_flag cx16 && has_flag lahf_lm && has_flag popcnt && has_flag sse4_1 && has_flag sse4_2 && has_flag ssse3; then
    lvl="x86-64-v2"
  fi
  if [[ "${lvl}" == "x86-64-v2" ]] && has_flag avx && has_flag avx2 && has_flag bmi1 && has_flag bmi2 && has_flag f16c && has_flag fma && has_flag movbe; then
    lvl="x86-64-v3"
  fi
  if [[ "${lvl}" == "x86-64-v3" ]] && has_flag avx512f && has_flag avx512bw && has_flag avx512cd && has_flag avx512dq && has_flag avx512vl; then
    lvl="x86-64-v4"
  fi
  local model vendor
  vendor="$(detect_vendor)"
  model="$(detect_model)"
  if [[ "${vendor}" == "AuthenticAMD" && "${lvl}" == "x86-64-v4" ]]; then
    if echo "${model}" | grep -qiE "Ryzen [579] 7[0-9]{3}|Ryzen [579] 8[0-9]{3}|Ryzen [579] 9[0-9]{3}|EPYC 9[0-9]{3}"; then
      lvl="znver4"
    fi
  fi
  echo "${lvl}"
}

detect_handheld() {
  local comb="${DMI_VENDOR} ${DMI_PROD}"
  if echo "${comb}" | grep -qiE "Jupiter|Galileo|Steam Deck"; then
    echo "steam-deck"
  elif echo "${comb}" | grep -qiE "ROG Ally|RC71L|RC72L"; then
    echo "rog-ally"
  elif echo "${comb}" | grep -qiE "Legion Go"; then
    echo "legion-go"
  else
    echo "desktop"
  fi
}

VENDOR="$(detect_vendor)"
MODEL="$(detect_model)"
LEVEL="$(detect_x86_level)"
HANDHELD="$(detect_handheld)"
CORES="$(nproc 2>/dev/null || echo 4)"
MARCH_FLAG="-march=${LEVEL}"
[[ "${LEVEL}" == "aarch64" ]] && MARCH_FLAG="-mcpu=native"

case "${MODE}" in
  --json)
    printf '{"vendor":"%s","model":"%s","level":"%s","march":"%s","cores":%s,"handheld":"%s","product":"%s"}\n' \
      "${VENDOR}" "${MODEL//\"/}" "${LEVEL}" "${MARCH_FLAG}" "${CORES}" "${HANDHELD}" "${DMI_PROD//\"/}"
    ;;
  --write-flags)
    mkdir -p /etc/cyberdeck /etc/profile.d
    cat > /etc/cyberdeck/cpu-opt.conf <<EOF
CYBERDECK_CPU_VENDOR="${VENDOR}"
CYBERDECK_CPU_MODEL="${MODEL}"
CYBERDECK_CPU_LEVEL="${LEVEL}"
CYBERDECK_CPU_CORES="${CORES}"
CYBERDECK_HANDHELD_PROFILE="${HANDHELD}"
CYBERDECK_CFLAGS="-O3 ${MARCH_FLAG} -pipe -flto=auto -fomit-frame-pointer"
CYBERDECK_CXXFLAGS="-O3 ${MARCH_FLAG} -pipe -flto=auto -fomit-frame-pointer"
CYBERDECK_LDFLAGS="-Wl,-O1,--as-needed,-z,relro,-z,now"
CYBERDECK_RUSTFLAGS="-C target-cpu=native -C opt-level=3 -C lto=thin"
EOF
    chmod 0644 /etc/cyberdeck/cpu-opt.conf
    echo "[OK] Wrote CPU-tuned compiler & ThinLTO flags -> /etc/cyberdeck/cpu-opt.conf (${LEVEL} / ${HANDHELD})"
    ;;
  *)
    echo "========================================================================"
    echo "  CYBERDECK OS // CPU MICROARCHITECTURE & HANDHELD DETECTOR"
    echo "========================================================================"
    echo "  Vendor          : ${VENDOR}"
    echo "  Model           : ${MODEL}"
    echo "  Logical Cores   : ${CORES}"
    echo "  Target ISA      : ${LEVEL} (${MARCH_FLAG} + ThinLTO/PGO ready)"
    echo "  Device Profile  : ${HANDHELD} (${DMI_VENDOR} ${DMI_PROD})"
    echo "========================================================================"
    ;;
esac
