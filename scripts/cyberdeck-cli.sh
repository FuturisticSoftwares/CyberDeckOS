#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL — Unified Master CLI (`cyberdeck`)
# Commands:
#   cyberdeck                           # Full CyberDeckOS overview, live telemetry & apps
#   cyberdeck help | --help | -h        # Complete command reference & built-in app usages
#   cyberdeck --version | -v | version  # OS version + all built-in component & tool versions
#   cyberdeck info | --info | status    # Live hardware, network, AI, firewall & OS telemetry
#   cyberdeck apps | --apps | list      # Full catalog of all 22+ built-in CyberDeckOS apps
#   cyberdeck usage | --usage [topic]   # Detailed usage & examples for every app & scanner
#   cyberdeck tools | --tools           # Built-in CyberSec, OSINT, Web & Wi-Fi scanner deck
#   cyberdeck doctor | --doctor         # Live system health, CyberConky, audio & seal check
#   cyberdeck --update | update [mode]  # 1-click GitHub hot-update (default: all --github-only)
#   cyberdeck --upgrade | upgrade       # Full upgrade (all GitHub repos + OS/security/audio pkgs)
#   cyberdeck --theme | --firewall | --anon | --gaming | --security | --audit | --gpu | --conky | --sandbox | --steam | --explorer | --ai
# =============================================================================
set -u

CD_VERSION="3.1.0"
CD_CODENAME="NEON APEX CINEMA"
CD_EDITION="CyberDeckOS PROFESSIONAL"
CD_ORG="FuturisticSoftwares (Team White Hat / PinoyUnknown)"
CD_REPO="https://github.com/FuturisticSoftwares/CyberDeckOS"

C_CYN=$'\033[1;38;2;56;236;255m'
C_GRN=$'\033[1;38;2;92;255;148m'
C_MAG=$'\033[1;38;2;217;70;239m'
C_YLW=$'\033[1;38;2;255;214;88m'
C_RED=$'\033[1;38;2;255;68;88m'
C_WHT=$'\033[1;38;2;235;250;255m'
C_DIM=$'\033[38;2;125;155;175m'
C_RST=$'\033[0m'

print_header() {
  local subtitle="${1:-UNIFIED MASTER CLI & BUILT-IN APPLICATION COMMAND DECK}"
  printf "${C_CYN}═══════════════════════════════════════════════════════════════════════════════════════════${C_RST}\n"
  printf "${C_GRN}  ◈ %s v%s (%s)${C_RST}\n" "${CD_EDITION}" "${CD_VERSION}" "${CD_CODENAME}"
  printf "${C_CYN}    %s${C_RST}\n" "${subtitle}"
  printf "${C_DIM}    %s  •  %s${C_RST}\n" "${CD_ORG}" "${CD_REPO}"
  printf "${C_CYN}═══════════════════════════════════════════════════════════════════════════════════════════${C_RST}\n"
}

check_bin_tag() {
  local bin="$1"
  if command -v "${bin}" >/dev/null 2>&1 || [[ -x "${bin}" ]]; then
    printf "${C_GRN}● READY${C_RST}"
  else
    printf "${C_YLW}○ AVAIL${C_RST}"
  fi
}

get_active_theme() {
  local tf="${HOME}/.config/cyberdeck-theme.conf"
  if [[ -r "${tf}" ]]; then
    sed -n 's/^CYBERDECK_THEME=//p' "${tf}" | head -n1
  else
    echo "cryo-cyan"
  fi
}

get_firewall_state() {
  if [[ -r /etc/cyberdeckos/network-state ]]; then
    cat /etc/cyberdeckos/network-state 2>/dev/null | head -n1
  else
    echo "Standard"
  fi
}

get_anon_summary() {
  local sf="/run/cyber-anonymous/state.json"
  if [[ -r "${sf}" ]] && grep -q '"active": true' "${sf}" 2>/dev/null; then
    local ip persona
    ip="$(sed -n 's/.*"ipv4": *"\([^"]*\)".*/\1/p' "${sf}" | head -n1)"
    persona="$(sed -n 's/.*"persona": *"\([^"]*\)".*/\1/p' "${sf}" | head -n1)"
    printf "${C_GRN}● ACTIVE [TOR EXIT %s | %s]${C_RST}" "${ip:-TOR}" "${persona:-GHOST}"
  else
    printf "${C_DIM}○ STANDBY (DIRECT) — run 'cyber-anonymous start'${C_RST}"
  fi
}

get_py_version_var() {
  local file="$1"
  local fallback="${2:-built-in}"
  if [[ -r "${file}" ]]; then
    local v
    v="$(sed -n 's/^APP_VERSION *= *"\([^"]*\)".*/\1/p' "${file}" | head -n1)"
    [[ -n "${v}" ]] && echo "v${v}" && return 0
  fi
  echo "${fallback}"
}

cmd_version() {
  print_header "VERSION & BUILT-IN COMPONENT MANIFEST"
  local kern pyver nodever gitver ffver olver nmapver plasma_v isa_v
  kern="$(uname -r 2>/dev/null || echo unknown)"
  pyver="$(python3 --version 2>/dev/null | awk '{print $2}' || echo N/A)"
  nodever="$(node --version 2>/dev/null || echo N/A)"
  gitver="$(git --version 2>/dev/null | awk '{print $3}' || echo N/A)"
  olver="$(ollama --version 2>/dev/null | tail -n1 | awk '{print $NF}')"
  [[ -z "${olver}" ]] && olver="built-in"
  nmapver="$(nmap --version 2>/dev/null | head -n1 | awk '{print $3}')"
  [[ -z "${nmapver}" ]] && nmapver="built-in"
  plasma_v="$(plasmashell --version 2>/dev/null | head -n1 | awk '{print $2}')"
  [[ -z "${plasma_v}" ]] && plasma_v="6.x"
  ffver="$(ffmpeg -version 2>/dev/null | head -n1 | awk '{print $3}')"
  [[ -z "${ffver}" ]] && ffver="built-in"
  isa_v="$(/usr/local/bin/cyberdeck-cpu-arch 2>/dev/null | awk -F': ' '/Target ISA/{print $2; exit}' | awk '{print $1}')"
  [[ -z "${isa_v}" ]] && isa_v="$(uname -m)"

  printf "\n${C_YLW}  [OPERATING SYSTEM]${C_RST}\n"
  printf "    OS Release     : ${C_WHT}%s v%s (%s)${C_RST}\n" "${CD_EDITION}" "${CD_VERSION}" "${CD_CODENAME}"
  printf "    Kernel / Arch  : ${C_CYN}%s${C_RST} (%s | ISA: %s)\n" "${kern}" "$(uname -m)" "${isa_v}"
  printf "    Desktop HUD    : KDE Plasma %s • CyberDeckOS-PlasmaStyle • 16 Themes (820 HUD SVGs)\n" "${plasma_v}"
  printf "    Active Theme   : ${C_GRN}%s${C_RST}\n" "$(get_active_theme)"

  printf "\n${C_YLW}  [BUILT-IN CYBERDECKOS APPLICATIONS]${C_RST}\n"
  printf "    %-26s : ${C_CYN}%-10s${C_RST} %s\n" "CyberBrowser"             "$(get_py_version_var /opt/cyberdeck/cyberbrowser/cyberbrowser.py v3.0.0)"  "HYPER-TURBO 150+ Blocker, GPU Raster & Smart QUIC"
  printf "    %-26s : ${C_CYN}%-10s${C_RST} %s\n" "CyberTrace OSINT"         "$(get_py_version_var /opt/cyberdeck/cybertrace-osint/cybertrace.py v1.0.0)" "Zero-Contact Unmasking, PTR Decoder & 3D Map Pin"
  printf "    %-26s : ${C_CYN}%-10s${C_RST} %s\n" "CyberSentry Tracker"      "$(get_py_version_var /opt/cyberdeck/cybersentry/cybersentry.py v1.0.0)"    "Fingerprint Correlator, IP Attribution & NetWatch"
  printf "    %-26s : ${C_CYN}%-10s${C_RST} %s\n" "ProxyChains-NG Studio"    "$(get_py_version_var /opt/cyberdeck/proxychains-studio/cyberdeck_proxychains.py v1.0.0)" "Kali/Parrot Multi-Hop Proxychaining + proxy_dns"
  printf "    %-26s : ${C_CYN}%-10s${C_RST} %s\n" "CyberUnmask Lab"          "$(get_py_version_var /opt/cyberdeck/cyberdeck-unmask/cyberdeck_unmask.py v1.0.0)"       "Lawful VPN/Proxy/Router Pivot & Log Correlator"
  printf "    %-26s : ${C_CYN}%-10s${C_RST} %s\n" "CyberShield Anti-DDoS"    "$(get_py_version_var /opt/cyberdeck/cyberdeck-antiddos/cyberdeck_antiddos.py v1.1.0)"   "4-Layer Kernel/L7 Scrubbing & Anycast Defender"
  printf "    %-26s : ${C_CYN}%-10s${C_RST} %s\n" "Operator Field Manual"    "$(get_py_version_var /opt/cyberdeck/cyberdeck-manual/cyberdeck_manual.py v2.5.0)"         "Complete Anonymity, VPN, Anti-DDoS & OSINT Guide"
  printf "    %-26s : ${C_CYN}%-10s${C_RST} %s\n" "CyberAudit Studio"        "$(get_py_version_var /opt/cyberdeck/cyberaudit-studio/cyberaudit_studio.py v3.0.0)"       "Concurrent Web/Spider/Nmap/Nikto/ZAP/Burp Suite"
  printf "    %-26s : ${C_CYN}%-10s${C_RST} %s\n" "CyberConky HUD"           "$(get_py_version_var /opt/cyberdeck/cyberconky/cyberconky.py v3.5.0)"     "Zero-Fork HUD, Live Logs, VPN/WARP & BTOP/HTOP"
  printf "    %-26s : ${C_CYN}%-10s${C_RST} %s\n" "CyberDeck VPN/WARP Hub"   "$(get_py_version_var /opt/cyberdeck/vpn-hub/cyberdeck_vpn_gui.py v1.0.0)" "WireGuard, CloudWARP, CF-Tunnel, OVPN & SSH"
  printf "    %-26s : ${C_CYN}%-10s${C_RST} %s\n" "CyberExplorer HUD"        "$(get_py_version_var /opt/cyberdeck/cyberexplorer/cyberdeck_explorer.py v1.2.0)" "Live Image/SVG/Video Thumbnail File Explorer"
  printf "    %-26s : ${C_CYN}%-10s${C_RST} %s\n" "CyberDeck Control Center" "$(get_py_version_var /opt/cyberdeck/control-center/cyberdeck_control_center.py v1.1.0)" "Gaming, Security, FS-Proton & Kernel Deck"
  printf "    %-26s : ${C_CYN}%-10s${C_RST} %s\n" "CyberDeck-PUBLIC-CCTV"    "$(get_py_version_var /opt/cyberdeck/public-cctv/cyberdeck_cctv.py v2.2.0)" "Zero-Freeze Global 13x13 Live IP CCTV"
  printf "    %-26s : ${C_CYN}%-10s${C_RST} %s\n" "Intl WebRadio HUD"        "$(get_py_version_var /opt/cyberdeck/webradio-app/cyberdeck_webradio.py v2.4.0)" "250-Country Broadcast Lower-Third Radio"
  printf "    %-26s : ${C_CYN}%-10s${C_RST} %s\n" "Ollama Local AI Deck"     "$(get_py_version_var /opt/cyberdeck/ollama-ai/cyberdeck_ollama_ai.py v1.1.0)" "100% Local Offline LLM Console"
  printf "    %-26s : ${C_CYN}%-10s${C_RST} %s\n" "LiveFX Wallpaper Studio"  "$(get_py_version_var /opt/cyberdeck/live-fx/cyberdeck_livefx.py v1.1.0)"  "9 Live Animations + Gauge Lockscreen"
  printf "    %-26s : ${C_CYN}%-10s${C_RST} %s\n" "VirtualDisplay OS"        "v2.2.0"                                                                     "13-App Virtual Desktop & CyberShell"
  printf "    %-26s : ${C_CYN}%-10s${C_RST} %s\n" "CyberWorld 3D (God's Eye)" "v2.3.0"                                                                    "Real-Time 3D Earth OSINT & Threat Map"

  printf "\n${C_YLW}  [CORE RUNTIMES & TOOLCHAINS]${C_RST}\n"
  printf "    Python %-10s | Node %-10s | Git %-10s | Ollama %-10s\n" "${pyver}" "${nodever}" "${gitver}" "${olver}"
  printf "    FFmpeg %-10s | Nmap %-10s | Steam %s | VS Code %s\n" \
    "${ffver}" "${nmapver}" \
    "$(command -v steam >/dev/null 2>&1 && echo 'BUILT-IN' || echo 'READY')" \
    "$(command -v code >/dev/null 2>&1 && echo 'BUILT-IN' || echo 'READY')"
  printf "${C_DIM}───────────────────────────────────────────────────────────────────────────────────────────${C_RST}\n"
}

cmd_info() {
  print_header "LIVE SYSTEM, HARDWARE, NETWORK, AI & SECURITY TELEMETRY"
  local host_n kern uptime_s cpu_m cores isa_v ram_line disk_line gpu_m
  local iface priv_ip gw_ip dns_s audio_s ollama_s world_s conky_s seal_cnt ufw_s

  host_n="$(hostname 2>/dev/null || echo CYBERDECKOS)"
  kern="$(uname -r 2>/dev/null || echo unknown)"
  uptime_s="$(uptime -p 2>/dev/null || echo up)"
  cpu_m="$(awk -F': ' '/model name/{print $2; exit}' /proc/cpuinfo 2>/dev/null | sed 's/(R)//g; s/(TM)//g; s/  */ /g' | cut -c1-44)"
  cores="$(nproc 2>/dev/null || echo 2)"
  isa_v="$(/usr/local/bin/cyberdeck-cpu-arch 2>/dev/null | awk -F': ' '/Target ISA/{print $2; exit}' | awk '{print $1}')"
  [[ -z "${isa_v}" ]] && isa_v="$(uname -m)"
  ram_line="$(free -h 2>/dev/null | awk '/Mem:/{printf "%s used / %s total (Avail: %s)", $3, $2, $7}' || echo N/A)"
  disk_line="$(df -h / 2>/dev/null | awk 'NR==2{printf "%s used / %s total (%s free, %s)", $3, $2, $4, $5}' || echo N/A)"
  gpu_m="$(lspci 2>/dev/null | grep -iE 'vga|3d|display' | head -n1 | sed 's/.*: //' | cut -c1-52)"
  [[ -z "${gpu_m}" ]] && gpu_m="Standard Graphics Adapter"

  iface="$(ip -o -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="dev") print $(i+1)}' | head -n1)"
  priv_ip="$(ip -o -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="src") print $(i+1)}' | head -n1)"
  gw_ip="$(ip -o -4 route get 1.1.1.1 2>/dev/null | awk '{for(i=1;i<=NF;i++) if($i=="via") print $(i+1)}' | head -n1)"
  dns_s="$(awk '/^nameserver/{print $2; exit}' /etc/resolv.conf 2>/dev/null || echo AUTO)"

  audio_s="$(pactl get-default-sink 2>/dev/null | awk -F'.' '{print $NF}' || echo 'PipeWire Ready')"
  ollama_s="$(ss -lntH 2>/dev/null | grep -q ':11434 ' && echo 'ONLINE (127.0.0.1:11434)' || echo 'STANDBY (run: ollama serve)')"
  world_s="$(ss -lntH 2>/dev/null | grep -q ':8765 ' && echo 'ONLINE (127.0.0.1:8765)' || echo 'STANDBY (run: cyberdeck-world)')"
  conky_s="$(pgrep -f '/opt/cyberdeck/cyberconky/cyberconky.py' >/dev/null 2>&1 && echo 'RUNNING (Right-Edge HUD)' || echo 'STOPPED (run: cyberconky)')"
  seal_cnt="$(sudo wc -l < /etc/cyberdeck/integrity/sha256-manifest.seal 2>/dev/null || wc -l < /etc/cyberdeck/integrity/sha256-manifest.seal 2>/dev/null || echo 'sealed')"
  ufw_s="$(sudo -n ufw status 2>/dev/null | head -n1 || echo 'Adaptive Firewall Ready')"

  printf "\n${C_YLW}  [HARDWARE & SYSTEM]${C_RST}\n"
  printf "    Host / OS      : ${C_WHT}%s${C_RST}  •  %s v%s (%s)\n" "${host_n}" "${CD_EDITION}" "${CD_VERSION}" "${CD_CODENAME}"
  printf "    Kernel / Up    : ${C_CYN}%s${C_RST}  •  %s\n" "${kern}" "${uptime_s}"
  printf "    CPU / ISA      : %s (%s Threads • ISA: ${C_GRN}%s${C_RST})\n" "${cpu_m:-x86_64}" "${cores}" "${isa_v}"
  printf "    GPU Adapter    : %s\n" "${gpu_m}"
  printf "    Memory (RAM)   : %s\n" "${ram_line}"
  printf "    Root Storage   : %s\n" "${disk_line}"
  printf "    Audio / Theme  : %s  •  Theme: ${C_GRN}%s${C_RST}\n" "${audio_s}" "$(get_active_theme)"

  printf "\n${C_YLW}  [NETWORK, PRIVACY & SECURITY POSTURE]${C_RST}\n"
  printf "    NIC / IP / GW  : %s -> ${C_CYN}%s${C_RST} (GW: %s | DNS: %s)\n" "${iface:-offline}" "${priv_ip:-127.0.0.1}" "${gw_ip:-N/A}" "${dns_s}"
  printf "    Anonymous Mode : " ; get_anon_summary ; printf "\n"
  printf "    Firewall Mode  : ${C_CYN}%s${C_RST} (%s)\n" "$(get_firewall_state)" "${ufw_s}"
  printf "    Anti-Tamper    : SHA-256 Integrity Seal (%s files) — run '${C_CYN}sudo cyberdeck-harden --audit${C_RST}'\n" "${seal_cnt}"

  printf "\n${C_YLW}  [LIVE SERVICES & LOCAL AI]${C_RST}\n"
  printf "    CyberConky HUD : %s\n" "${conky_s}"
  printf "    Ollama LocalAI : %s\n" "${ollama_s}"
  printf "    CyberWorld 3D  : %s\n" "${world_s}"
  if command -v ollama >/dev/null 2>&1; then
    local mods
    mods="$(ollama list 2>/dev/null | awk 'NR>1{print $1}' | paste -sd ', ' -)"
    [[ -n "${mods}" ]] && printf "    Local Models   : ${C_GRN}%s${C_RST}\n" "${mods}"
  fi

  printf "\n${C_YLW}  [OFFICIAL FUTURISTICSOFTWARES ECOSYSTEM REPOSITORIES]${C_RST}\n"
  printf "    • OS Core & ISO  : https://github.com/FuturisticSoftwares/CyberDeckOS\n"
  printf "    • Browsers & HUD : CyberBrowser • CyberConky • VirtualDisplay • CyberKeyboard-FloatingUI\n"
  printf "    • OSINT & Media  : CyberDeck-PUBLIC-CCTV • CyberWorld 3D (FuturisticSoftwares.github.io)\n"
  printf "    • Terminal Suite : TerminalDeck • TerminalDeck-WebUI • TerminalDeck-Python\n"
  printf "${C_DIM}───────────────────────────────────────────────────────────────────────────────────────────${C_RST}\n"
}

cmd_apps() {
  print_header "COMPLETE BUILT-IN CYBERDECKOS APPLICATIONS CATALOG (01–22 + ENGINES)"

  app_row() {
    printf "  ${C_CYN}%-4s${C_RST} ${C_WHT}%-26s${C_RST} ${C_GRN}%-26s${C_RST} %s  %s\n" "$1" "$2" "$3" "$(check_bin_tag "$4")" "$5"
  }

  printf "\n${C_YLW}  [CORE BROWSERS, OSINT, 3D WORLD & MEDIA]${C_RST}\n"
  app_row "01" "CyberBrowser v2.5"          "cyberbrowser"               "cyberbrowser"            "Privacy browser + Zero-Install Local Ollama AI"
  app_row "02" "Chromium Browser"           "chromium"                   "chromium"                "Built-in Chromium + WebRadio & SHOW-INFO"
  app_row "03" "CyberWorld 3D (God's Eye)"  "cyberdeck-world"            "cyberdeck-world"         "Real-time 3D Earth OSINT, Geo-Nav & Threats"
  app_row "04" "CyberCloud9 IDE"            "cybercloud9"                "cybercloud9"             "Graph & cloud network topology workbench"
  app_row "05" "Public CCTV Live v2.2"      "cyberdeck-cctv"             "cyberdeck-cctv"          "Zero-freeze 13x13 Global Live IP & Traffic HUD"
  app_row "06" "SpoofingBrowser Tools"      "spoofingbrowser-tools"      "spoofingbrowser-tools"   "Anti-fingerprint & Tor/privacy toolkit"
  app_row "14" "Intl WebRadio HUD v2.4"     "cyberdeck-webradio"         "cyberdeck-webradio"      "250-country Lower-Third live radio (MPV audio)"

  printf "\n${C_YLW}  [HOLOGRAPHIC DESKTOP, HUD, AI & FILE EXPLORER]${C_RST}\n"
  app_row "07" "VirtualDisplay OS v2.2"     "cyberdeck-vdisplay"         "cyberdeck-vdisplay"      "13-app virtual desktop + CyberShell banner"
  app_row "08" "CyberKeyboard RGB"          "cyberkeyboard"              "cyberkeyboard"           "Standalone floating mechanical RGB keyboard"
  app_row "09" "TerminalDeck WebUI"         "terminaldeck"               "terminaldeck"            "Sci-fi holographic terminal deck UI"
  app_row "10" "CyberDeck Themes (16)"      "cyberdeck-theme"            "cyberdeck-theme"         "Switch 16 themes, 4K wallpapers & HUD icons"
  app_row "11" "1-Click System Updater"     "cyberdeck-update all"       "cyberdeck-update"        "Zero-bloat GitHub hot-updater for all repos"
  app_row "18" "Ollama Local AI Deck"       "cyberdeck-ai"               "cyberdeck-ai"            "100% offline local LLM console (qwen2.5:0.5b)"
  app_row "19" "CyberConky HUD v2.7"        "cyberconky"                 "cyberconky"              "Transparent right-panel telemetry & SmartWatch"
  app_row "20" "Live Wallpaper & Screensvr" "cyberdeck-livefx"           "cyberdeck-livefx"        "9 live animations + rotating gauge lockscreen"
  app_row "21" "CyberExplorer HUD v1.2"     "cyberdeck-explorer"         "cyberdeck-explorer"      "Live image/SVG/video thumbnail file explorer"
  app_row "22" "CyberDeck Control Center"   "cyberdeck-control-center"   "cyberdeck-control-center" "Gaming, Security, Firewall, Proton & Kernel HUD"

  printf "\n${C_YLW}  [SECURITY, ANONYMITY, SANDBOXES & SYSTEM ENGINES]${C_RST}\n"
  app_row "13" "CYBER // ANONYMOUS MODE"    "cyber-anonymous"            "cyber-anonymous"         "Fail-closed Tor v3.6 + Anti-OS-FP + Zero-Trace Wipe"
  app_row "23" "VPN, WireGuard & CloudWARP" "cyberdeck-vpn gui"          "cyberdeck-vpn"           "WireGuard, CloudWARP 1.1.1.1, CF-Tunnel & OVPN"
  app_row "24" "Root Admin Terminal"        "cyberdeck-admin-run"        "cyberdeck-admin-run"     "Full Administrator root shell & Run-as-Root menu"
  app_row "25" "CyberTrace OSINT & DFIR"    "cyberdeck trace <ip|dom>"   "cyberdeck-trace"         "Zero-contact unmasking, PTR decoder & 3D Map lock"
  app_row "26" "About CyberDeckOS & Mission" "cyberdeck about"           "cyberdeck-about"         "Lawful Cyber-Defense Mission & Privacy Policy"
  app_row "27" "CyberSentry Tracker Lab"    "cyberdeck sentry"           "cyberdeck-sentry"        "Fingerprint correlator, VPN-hop & IP attribution"
  app_row "28" "ProxyChains-NG Studio"      "cyberdeck proxychains"      "cyberdeck-proxychains"   "Kali/Parrot multi-hop proxychains4 + proxy_dns"
  app_row "29" "CyberUnmask Attribution"    "cyberdeck unmask [ip|log]"  "cyberdeck-unmask"        "Lawful VPN/Proxy/Router pivot & CERT dossier"
  app_row "30" "CyberShield Anti-DDoS"      "cyberdeck antiddos"         "cyberdeck-antiddos"      "4-layer kernel/L7 scrubbing & Anycast defender"
  app_row "31" "Operator Field Manual"      "cyberdeck manual"           "cyberdeck-manual"        "Complete Anonymity, VPN, Anti-DDoS & OSINT Guide"
  app_row "32" "CyberAudit Studio v3.0"     "cyberdeck webaudit"         "cyberdeck-audit"         "All-in-1 Web/Spider/Nmap/Nikto/ZAP/Burp/Defense"
  app_row "TR" "AndroidOS Transitions"      "cyberdeck transitions"      "cyberdeck-transitions"   "6 AndroidOS app transition curves + fast cursor"
  app_row "NW" "CyberDeck NetWatch Live"    "cyberdeck netwatch"         "cyberdeck-netwatch"      "Real-time process-to-remote-IP socket monitor"
  app_row "FW" "Adaptive Firewall Engine"   "cyberdeck-firewall-auto"    "cyberdeck-firewall-auto" "4 modes: Standard/Public-WiFi/VPN-Only/Lockdown"
  app_row "SB" "Firejail Browser Sandbox"   "cyberdeck-sandbox-browser"  "cyberdeck-sandbox-browser" "Isolated browser blocking ~/.ssh & ~/.gnupg"
  app_row "AG" "Air-Gapped Analysis Shell"  "cyberdeck-sandbox-analysis" "cyberdeck-sandbox-analysis" "Offline --net=none malware/DFIR sandbox"
  app_row "HD" "KSPP Kernel & Seal Audit"   "sudo cyberdeck-harden"      "cyberdeck-harden"        "Kernel hardening, UFW, AppArmor & SHA-256 seal"
  app_row "GP" "Universal GPU Auto-Driver"  "cyberdeck-gpu-detect"       "cyberdeck-gpu-detect"    "Intel/AMD/NVIDIA/VM GPU & Vulkan auto-setup"
  app_row "CT" "CyberConky 4-Theme Switch"  "start-cyberconky <theme>"   "start-cyberconky"        "neon-grid | holo-rings | system-sphere | stealth"

  printf "\n${C_YLW}  [DEV, GAMING & PRODUCTIVITY]${C_RST}\n"
  app_row "15" "Visual Studio Code"         "code"                       "code"                    "Built-in VS Code IDE"
  app_row "16" "Python 3.13 IDE"            "python3"                    "python3"                 "Latest Python + pip + venv + dev toolchain"
  app_row "17" "Steam Gaming (CEF Fixed)"   "cyberdeck-steam"            "cyberdeck-steam"         "Pre-configured Steam + Proton-GE + Vulkan"
  app_row "GM" "Gaming & Security Modes"    "cyberdeck-gaming-mode"      "cyberdeck-gaming-mode"   "CPU performance, GameMode, MangoHUD & ZRAM"
  app_row "PR" "FS-Proton Manager"          "cyberdeck-proton"           "cyberdeck-proton"        "Manage Proton-GE & DXVK/VKD3D game runtime"
  app_row "SC" "CyberSec Scanner Deck"      "tools / usage <tool>"       "cybersec-term"           "Nmap, Nikto, SQLMap, Gobuster, Aircrack, DFIR"
  printf "${C_DIM}───────────────────────────────────────────────────────────────────────────────────────────${C_RST}\n"
  printf "  Tip: Run ${C_GRN}cyberdeck usage <name>${C_RST} (e.g. ${C_CYN}cyberdeck usage firewall${C_RST}, ${C_CYN}cyberdeck usage steam${C_RST}, ${C_CYN}cyberdeck usage nmap${C_RST})!\n"
}

cmd_usage() {
  local topic="${1:-all}"
  topic="${topic,,}"

  if [[ "${topic}" == "all" || "${topic}" == "" ]]; then
    print_header "BUILT-IN APPLICATIONS & COMMANDS — COMPLETE USAGE GUIDE"
    cat <<EOF

  ${C_YLW}[1. SYSTEM MASTER CLI, UPDATES & FULL UPGRADE]${C_RST}
    cyberdeck                                  # Full OS overview, live status & app deck
    cyberdeck help | --help | -h               # Complete CLI help & built-in usage guide
    cyberdeck --version | -v                   # OS version + every built-in app & runtime version
    cyberdeck info | --info | status           # Live hardware, GPU, network, AI & security status
    cyberdeck apps | --apps                    # List all 22+ built-in apps & CLI commands
    cyberdeck usage <app|tool>                 # Detailed usage for a specific app or scanner
    cyberdeck doctor | --doctor                # Instant health check (Conky, audio, AI, firewall)
    cyberdeck --update [all|os|browser|world]  # Fast 1-click GitHub hot-update (zero bloat)
    cyberdeck --upgrade                        # Full OS upgrade (GitHub repos + system/security pkgs)
    cyberdeck --theme [theme-name]             # Switch 16 full-system themes & 4K wallpapers
    cyberdeck --firewall [status|set <mode>]   # Adaptive Firewall (Standard/Public-WiFi/VPN-Only/Lockdown)
    cyberdeck --anon [start|stop|changeid]     # CYBER // ANONYMOUS MODE (Tor IPv4 + IPv6 shield)
    cyberdeck --gaming [on|off|status]         # Toggle CyberDeckOS Gaming Mode
    cyberdeck --security [on|off|status]       # Toggle Hardened SecOps Mode
    cyberdeck --audit                          # Run full 12-point KSPP Kernel & SHA-256 audit
    cyberdeck --gpu [--install]                # Auto-detect GPU & install Vulkan/OpenGL/VA-API
    cyberdeck --conky [neon-grid|holo-rings]   # Launch or switch CyberConky v2.7 HUD theme
    cyberdeck --sandbox [browser|analysis]     # Launch Firejail isolated browser or air-gapped shell
    cyberdeck --steam | --explorer | --ai      # Instant launchers for Steam, CyberExplorer & Local AI

  ${C_YLW}[2. HOLOGRAPHIC HUD, EXPLORER, THEMES & LIVE WALLPAPERS]${C_RST}
    cyberconky                                 # Launch / restore right-edge CyberConky v2.7 HUD
    start-cyberconky holo-rings                # Switch Conky style (neon-grid|holo-rings|system-sphere|stealth-minimal)
    cyberdeck-explorer [folder]                # Open CyberExplorer v1.2 (live image/SVG/video thumbnails!)
    cyberdeck-theme                            # Interactive 16-theme + wallpaper + HUD icon switcher
    cyberdeck-livefx                           # Open 20 Live Wallpaper & Screensaver Studio
    cyberdeck-screensaver                      # Launch interactive holographic screensaver immediately
    cyberdeck-control-center                   # Open 22 CyberDeck Control Center (Gaming/Security/Kernel)

  ${C_YLW}[3. PRIVACY, ADAPTIVE FIREWALL, SANDBOXES & HARDENING]${C_RST}
    cyber-anonymous start|stop|changeid|status # Engage/rotate Tor IPv4 + IPv6 block + YOUR IP masked logs
    cyber-anonymous-gui                        # Open Holographic CYBER // ANONYMOUS MODE Control GUI
    cyberdeck-vpn gui                          # Open 23 CyberDeck VPN, WireGuard, CloudWARP & Tunnel Hub
    cyberdeck-vpn warp-on | warp-off           # Connect / disconnect Cloudflare WARP (1.1.1.1 / WG-WARP)
    cyberdeck-vpn wg-import <file.conf>        # Import WireGuard .conf & run: cyberdeck-vpn wg-up <name>
    cyberdeck-vpn cf-quick <port|url>          # Launch Cloudflare Quick Tunnel (trycloudflare.com)
    cyberdeck-vpn ovpn-up <name> | ssh-socks   # Run OpenVPN client or encrypted SSH SOCKS5 tunnel
    sudo cyberdeck-firewall-auto set <mode>    # Set mode: Standard | Public-WiFi | VPN-Only | Lockdown
    cyberdeck-firewall-auto status             # Inspect active Adaptive Firewall rules & state
    cyberdeck-sandbox-browser [url]            # Launch Firejail-isolated browser (blocks ~/.ssh & ~/.gnupg)
    cyberdeck-sandbox-analysis [dir]           # Launch offline (--net=none) malware/DFIR analysis shell
    sudo cyberdeck-harden --audit              # Run 12-point KSPP Kernel, UFW, AppArmor & SHA-256 audit

  ${C_YLW}[4. BROWSERS, 3D WORLD, PUBLIC CCTV, RADIO & LOCAL AI]${C_RST}
    cyberbrowser [url]                         # Open CyberBrowser v2.5 (Built-In Local Ollama AI)
    cyberdeck-world                            # Launch CyberWorld 3D (God's Eye OSINT & Live Threats)
    cyberdeck-cctv                             # Launch 13x13 Zero-Freeze Global Public IP CCTV HUD
    cyberdeck-vdisplay                         # Open VirtualDisplay OS v2.2 (13 built-in virtual apps)
    cyberdeck-webradio [--lower-third]         # Launch 250-Country International WebRadio HUD (MPV)
    cyberdeck-ai                               # Launch 18 Ollama Local AI Console (100% offline)
    ollama list | ollama run qwen2.5:0.5b      # Run or pull local LLMs directly in terminal

  ${C_YLW}[5. GAMING, STEAM, GPU DRIVERS & PERFORMANCE]${C_RST}
    cyberdeck-steam                            # Launch Steam (auto VirtualBox CEF fix + Proton-GE)
    sudo cyberdeck-gaming-mode on|off|status   # Toggle Gaming Mode (CPU perf, GameMode, MangoHUD)
    sudo cyberdeck-security-mode on|off|status # Toggle Hardened SecOps Mode
    cyberdeck-proton status|install-ge         # Check or install latest GE-Proton compatibility tool
    cyberdeck-gpu-detect [--install]           # Auto-detect Intel/AMD/NVIDIA/VM GPU & install drivers
    cyberdeck-cpu-arch                         # Show CPU ISA tier (x86-64-v2/v3/v4/Zen4)

  ${C_YLW}[6. CYBERSEC, OSINT, WEB & WI-FI SCANNERS]${C_RST}
    tools                                      # List all built-in Kali/Parrot/Arch security scanners
    usage <nmap|nikto|sqlmap|gobuster|wifi|web|tshark|dnsrecon|exiftool|binwalk|john|lynis|harden>
EOF
    printf "${C_DIM}───────────────────────────────────────────────────────────────────────────────────────────${C_RST}\n"
    return 0
  fi

  case "${topic}" in
    conky|cyberconky|hud)
      print_header "USAGE: CYBERCONKY v2.7.0 // TRANSPARENT RIGHT-PANEL HUD"
      printf "  cyberconky                                   # Launch / restore expanded HUD on right edge\n"
      printf "  start-cyberconky neon-grid                   # Cyan matrix digital preset\n"
      printf "  start-cyberconky holo-rings                  # Ultraviolet SmartWatch rings preset\n"
      printf "  start-cyberconky system-sphere               # Emerald tactical glass preset\n"
      printf "  start-cyberconky stealth-minimal             # Minimal carbon stealth preset\n"
      printf "  cat ~/.cache/cyberconky.log                  # Inspect live CyberConky startup & status log\n"
      ;;
    explorer|files|cyberexplorer)
      print_header "USAGE: CYBEREXPLORER v1.2.0 // LIVE MEDIA & FILE EXPLORER"
      printf "  cyberdeck-explorer                           # Open Home with live image/SVG/video thumbnails\n"
      printf "  cyberdeck-explorer /usr/share/backgrounds/cyberdeckos   # Browse all 16 4K wallpapers\n"
      printf "  files /opt/cyberdeck                         # Quick alias to open any folder in CyberExplorer\n"
      printf "  Features: S/M/L thumbnail zoom, Hover Live-Preview, Video 3-frame scrubber, Split-Pane, SHA-256\n"
      ;;
    vpn|wireguard|warp|cloudwarp|tunnel|cloudflared|openvpn)
      print_header "USAGE: CYBERDECK VPN, WIREGUARD, CLOUDWARP & TUNNEL HUB"
      printf "  cyberdeck-vpn gui                            # Open Holographic VPN & Tunnel Control Hub\n"
      printf "  cyberdeck-vpn status [--json]                # Live WireGuard, CloudWARP, CF-Tunnel & OVPN status\n"
      printf "  sudo cyberdeck-vpn warp-on [warp|warp+doh]   # Connect Cloudflare WARP (warp-cli or kernel WG-WARP)\n"
      printf "  sudo cyberdeck-vpn warp-off                  # Disconnect Cloudflare WARP\n"
      printf "  sudo cyberdeck-vpn wg-import <file.conf>     # Import WireGuard profile (chmod 600)\n"
      printf "  sudo cyberdeck-vpn wg-up <profile> | wg-down # Connect / disconnect WireGuard VPN\n"
      printf "  cyberdeck-vpn cf-quick 8765 | cf-stop        # Start / stop Cloudflare Quick Tunnel\n"
      printf "  sudo cyberdeck-vpn ovpn-import <file.ovpn>   # Import & run OpenVPN client\n"
      printf "  cyberdeck-vpn ssh-socks user@host 1080       # Open encrypted SSH SOCKS5 dynamic tunnel\n"
      ;;
    firewall|fw|ufw)
      print_header "USAGE: ADAPTIVE FIREWALL AUTO-RULES ENGINE"
      printf "  cyberdeck-firewall-auto status               # Show active network profile & UFW rules\n"
      printf "  sudo cyberdeck-firewall-auto set Standard    # Balanced desktop protection (default deny in)\n"
      printf "  sudo cyberdeck-firewall-auto set Public-WiFi # Strict public Wi-Fi isolation + no LAN leaks\n"
      printf "  sudo cyberdeck-firewall-auto set VPN-Only    # Kill-switch: block all traffic outside VPN/Tor\n"
      printf "  sudo cyberdeck-firewall-auto set Lockdown    # Emergency full inbound+outbound isolation\n"
      ;;
    sandbox|firejail|isolation)
      print_header "USAGE: HARDENED FIREJAIL SANDBOXES"
      printf "  cyberdeck-sandbox-browser [url]              # Isolated browser blocking ~/.ssh, ~/.gnupg, /etc/cyberdeck\n"
      printf "  cyberdeck-sandbox-analysis [work_dir]        # Offline (--net=none) shell for malware/DFIR inspection\n"
      ;;
    steam|gaming|proton)
      print_header "USAGE: BUILT-IN STEAM, FS-PROTON & GAMING MODE"
      printf "  cyberdeck-steam                              # Launch Steam (auto VirtualBox CEF white-screen fix)\n"
      printf "  cyberdeck-proton status                      # Show Vulkan, DXVK, VKD3D & installed Proton builds\n"
      printf "  cyberdeck-proton install-ge                  # Download & install latest GloriousEggroll Proton-GE\n"
      printf "  sudo cyberdeck-gaming-mode on|off|status     # Boost CPU governor, GameMode, MangoHUD & PipeWire\n"
      printf "  cyberdeck-steam-telemetry --all              # Refresh all 30 JSON telemetry feeds in /var/lib/cyberdeckos/\n"
      ;;
    ollama|ai|llm)
      print_header "USAGE: BUILT-IN 100% LOCAL OLLAMA AI"
      printf "  cyberdeck-ai                                 # Open 18 Ollama Local AI Holographic GUI\n"
      printf "  ollama list                                  # Show installed offline models (default: qwen2.5:0.5b)\n"
      printf "  ollama run qwen2.5:0.5b                      # Interactive local AI chat in Konsole\n"
      printf "  ollama pull llama3.2:1b                      # Pull additional fast 4 GB RAM local model\n"
      ;;
    theme|themes|wallpaper|livefx|screensaver)
      print_header "USAGE: 16 THEMES, 4K WALLPAPERS & LIVE SCREENSAVERS"
      printf "  cyberdeck-theme                              # Interactive switcher for all 16 full-system themes\n"
      printf "  cyberdeck-theme <theme-name>                 # Direct switch (e.g. cryo-cyan, neon-tokyo, emerald-matrix)\n"
      printf "  cyberdeck-livefx                             # Open 20 Live Wallpaper & Screensaver Studio\n"
      printf "  cyberdeck-screensaver                        # Launch holographic screensaver immediately\n"
      ;;
    gpu|driver|drivers)
      print_header "USAGE: UNIVERSAL GPU & GRAPHICS DRIVER AUTO-DETECTOR"
      printf "  cyberdeck-gpu-detect                         # Detect GPU(s), OpenGL, Vulkan & VA-API status\n"
      printf "  sudo cyberdeck-gpu-detect --install          # Auto-install optimal drivers for detected hardware\n"
      printf "  cyberdeck-gpu-gui                            # Open visual GPU Driver Manager HUD\n"
      ;;
    update|updater|upgrade)
      print_header "USAGE: 1-CLICK GITHUB & SYSTEM UPDATER"
      printf "  cyberdeck-update all --github-only           # Fast zero-bloat GitHub sync of ALL 14 repos\n"
      printf "  cyberdeck-update os --github-only            # Sync OS core, CyberConky, CyberExplorer & Control Center\n"
      printf "  cyberdeck-update browser --github-only       # Sync CyberBrowser & TerminalDeck-WebUI\n"
      printf "  cyberdeck-update world --github-only         # Sync CyberWorld 3D Earth live\n"
      printf "  cyberdeck-update all                         # Full GitHub sync + Debian security/audio packages\n"
      ;;
    browser|cyberbrowser|cctv|world|radio|vdisplay)
      print_header "USAGE: BROWSER, 3D WORLD, PUBLIC CCTV, VIRTUAL DISPLAY & RADIO"
      printf "  cyberbrowser [url]                           # CyberBrowser v2.5 + Local Ollama AI & Privacy Shield\n"
      printf "  cyberdeck-world                              # CyberWorld 3D (God's Eye Earth, OSINT & Live Threats)\n"
      printf "  cyberdeck-cctv                               # 13x13 Zero-Freeze Global Live IP CCTV & Traffic Monitor\n"
      printf "  cyberdeck-vdisplay                           # VirtualDisplay v2.2 (13 virtual apps + CyberShell)\n"
      printf "  cyberdeck-webradio --lower-third             # 250-Country Broadcast Lower-Third Radio HUD\n"
      ;;
    *)
      if [[ -x /usr/local/bin/cybersec-term ]]; then
        /usr/local/bin/cybersec-term --print "${topic}"
      else
        printf "${C_YLW}Unknown usage topic '${topic}'. Run 'cyberdeck usage' to view all built-in apps.${C_RST}\n"
      fi
      ;;
  esac
}

cmd_doctor() {
  print_header "LIVE SYSTEM DIAGNOSTIC & HEALTH CHECK"
  chk_line() {
    local name="$1" ok="$2" detail="$3"
    if [[ "${ok}" == "1" ]]; then
      printf "  ${C_GRN}[PASS]${C_RST} %-30s : %s\n" "${name}" "${detail}"
    else
      printf "  ${C_YLW}[WARN]${C_RST} %-30s : %s\n" "${name}" "${detail}"
    fi
  }
  pgrep -f '/opt/cyberdeck/cyberconky/cyberconky.py' >/dev/null 2>&1 \
    && chk_line "CyberConky v2.7 HUD" 1 "Running cleanly on Right Edge" \
    || chk_line "CyberConky v2.7 HUD" 0 "Not running (launch with: cyberconky)"

  pactl info >/dev/null 2>&1 \
    && chk_line "PipeWire / Pulse Audio" 1 "Connected ($(pactl get-default-sink 2>/dev/null | awk -F'.' '{print $NF}'))" \
    || chk_line "PipeWire / Pulse Audio" 0 "Sound server standby (run: cyberdeck-audio-init)"

  ss -lntH 2>/dev/null | grep -q ':11434 ' \
    && chk_line "Local Ollama AI (:11434)" 1 "Online (100% Loopback)" \
    || chk_line "Local Ollama AI (:11434)" 0 "Standby (start with: ollama serve &)"

  [[ -x /opt/cyberdeck/cyberexplorer/cyberdeck_explorer.py ]] \
    && chk_line "CyberExplorer v1.2 Media HUD" 1 "Installed (live thumbnails active)" \
    || chk_line "CyberExplorer v1.2 Media HUD" 0 "Missing — run cyberdeck-update os --github-only"

  [[ -x /usr/local/bin/cyberdeck-firewall-auto ]] \
    && chk_line "Adaptive Firewall Engine" 1 "Profile: $(get_firewall_state)" \
    || chk_line "Adaptive Firewall Engine" 0 "Missing — run cyberdeck-update os --github-only"

  local free_mb
  free_mb="$(df -Pm / 2>/dev/null | awk 'NR==2{print $4}' || echo 0)"
  (( free_mb >= 500 )) \
    && chk_line "Root Filesystem Free Space" 1 "${free_mb} MB available" \
    || chk_line "Root Filesystem Free Space" 0 "Low space (${free_mb} MB) — run cyberdeck-update os --github-only"

  local stale_cc
  stale_cc="$(grep -lri 'v2\.5' /usr/share/applications/ 2>/dev/null | wc -l | tr -d ' ')"
  [[ "${stale_cc}" == "0" ]] \
    && chk_line "Menu Integrity (Lost & Found)" 1 "0 stale CyberConky v2.5 entries" \
    || chk_line "Menu Integrity (Lost & Found)" 0 "${stale_cc} stale entries found — run cyberdeck-update os --github-only"

  printf "${C_DIM}───────────────────────────────────────────────────────────────────────────────────────────${C_RST}\n"
}

cmd_help() {
  print_header "MASTER CLI HELP & COMMAND REFERENCE"
  cat <<EOF

  ${C_YLW}USAGE:${C_RST}
    ${C_GRN}cyberdeck${C_RST}                                 Display complete CyberDeckOS summary, live status & app commands
    ${C_GRN}cyberdeck help${C_RST} | ${C_CYN}--help${C_RST} | ${C_CYN}-h${C_RST}              Show this complete CLI help & built-in app usage guide
    ${C_GRN}cyberdeck --version${C_RST} | ${C_CYN}-v${C_RST} | ${C_CYN}version${C_RST}        Show OS release version & all built-in app / runtime versions
    ${C_GRN}cyberdeck info${C_RST} | ${C_CYN}--info${C_RST} | ${C_CYN}status${C_RST}          Show real-time hardware, GPU, network, Tor, AI & firewall telemetry
    ${C_GRN}cyberdeck apps${C_RST} | ${C_CYN}--apps${C_RST} | ${C_CYN}list${C_RST}            List all 22+ built-in CyberDeckOS applications & CLI launchers
    ${C_GRN}cyberdeck usage${C_RST} | ${C_CYN}--usage${C_RST} ${C_CYN}[app|tool]${C_RST}      Show complete usage guide (or specific app/scanner examples)
    ${C_GRN}cyberdeck tools${C_RST} | ${C_CYN}--tools${C_RST} | ${C_CYN}scanners${C_RST}      Show Kali/Parrot/Arch-grade CyberSec, Web, Wi-Fi & DFIR tools
    ${C_GRN}cyberdeck doctor${C_RST} | ${C_CYN}--doctor${C_RST} | ${C_CYN}--check${C_RST}     Run live diagnostic check (CyberConky, Audio, AI, Firewall, Menu)
    ${C_GRN}cyberdeck --update${C_RST} | ${C_CYN}update${C_RST} ${C_CYN}[all|os|...]${C_RST}  Fast 1-click GitHub hot-update (default: all --github-only)
    ${C_GRN}cyberdeck --upgrade${C_RST} | ${C_CYN}upgrade${C_RST}             Full upgrade (all 14 GitHub repos + Debian OS/security/audio pkgs)

  ${C_YLW}QUICK CONTROL FLAGS:${C_RST}
    ${C_CYN}--theme [name]${C_RST}       Switch 16 CyberDeckOS themes      ${C_CYN}--firewall [args]${C_RST}   Adaptive Firewall Engine
    ${C_CYN}--anon [args]${C_RST}        CYBER // ANONYMOUS MODE (Tor)     ${C_CYN}--gaming [args]${C_RST}     Gaming Mode (CPU/Proton)
    ${C_CYN}--security [args]${C_RST}    Hardened SecOps Mode              ${C_CYN}--audit${C_RST}             12-Point Kernel/Seal Audit
    ${C_CYN}--gpu [--install]${C_RST}    GPU & Driver Auto-Detector        ${C_CYN}--conky [theme]${C_RST}     CyberConky v2.7 HUD
    ${C_CYN}--sandbox [mode]${C_RST}     Firejail Browser / Air-Gap Shell  ${C_CYN}--steam${C_RST}             Steam (VirtualBox CEF Fix)
    ${C_CYN}--explorer [dir]${C_RST}     CyberExplorer v1.2 Live Media     ${C_CYN}--ai${C_RST}                Ollama Local AI Deck

  ${C_YLW}EXAMPLES:${C_RST}
    cyberdeck
    cyberdeck help
    cyberdeck --version
    cyberdeck info
    cyberdeck --update
    cyberdeck --update os
    cyberdeck --upgrade
    cyberdeck usage firewall
    cyberdeck usage nmap
    cyberdeck --firewall status
    cyberdeck --conky holo-rings
    cyberdeck doctor

EOF
  cmd_usage "all"
}

cmd_overview() {
  cmd_info
  cmd_apps
  printf "\n  ${C_YLW}MORE COMMANDS:${C_RST} ${C_GRN}cyberdeck help${C_RST}  •  ${C_GRN}cyberdeck --version${C_RST}  •  ${C_GRN}cyberdeck --update${C_RST}  •  ${C_GRN}cyberdeck --upgrade${C_RST}  •  ${C_GRN}cyberdeck usage${C_RST}  •  ${C_GRN}cyberdeck doctor${C_RST}\n\n"
}

SUB="${1:-overview}"
shift || true

case "${SUB,,}" in
  ""|overview)                        cmd_overview ;;
  help|-h|--help)                     cmd_help ;;
  version|-v|--version)               cmd_version ;;
  info|-i|--info|sysinfo|status|--status|about)
                                      cmd_info ;;
  apps|--apps|list|--list|catalog)    cmd_apps ;;
  usage|-u|--usage|examples|manual)   cmd_usage "${1:-all}" ;;
  tools|--tools|scanners|--scanners|cybersec)
                                      /usr/local/bin/cybersec-term --list ;;
  doctor|--doctor|check|--check|diag|health)
                                      cmd_doctor ;;
  update|-u-sync|--update|sync|--sync)
    if (( $# > 0 )); then
      exec /usr/local/bin/cyberdeck-update "$@" --github-only
    else
      exec /usr/local/bin/cyberdeck-update all --github-only
    fi
    ;;
  upgrade|--upgrade|full-upgrade|--full-upgrade)
    if (( $# > 0 )); then
      exec /usr/local/bin/cyberdeck-update "$@"
    else
      exec /usr/local/bin/cyberdeck-update all
    fi
    ;;
  theme|--theme|themes|--themes)
    exec /usr/local/bin/cyberdeck-theme "$@"
    ;;
  firewall|--firewall|fw|--fw)
    if [[ "${1:-status}" == "set" || "${1:-status}" == "apply" ]]; then
      exec sudo /usr/local/bin/cyberdeck-firewall-auto "$@"
    else
      exec /usr/local/bin/cyberdeck-firewall-auto "${@:-status}"
    fi
    ;;
  anon|--anon|anonymous|--anonymous)
    exec /usr/local/bin/cyber-anonymous "${@:-status}"
    ;;
  wipe|--wipe|zero-trace|scrub)
    exec /usr/local/bin/cyber-anonymous wipe
    ;;
  trace|--trace|osint|--osint|forensics|--forensics|cybertrace)
    exec /usr/local/bin/cyberdeck-trace "$@"
    ;;
  sentry|--sentry|tracker|--tracker|cybersentry)
    exec /usr/local/bin/cyberdeck-sentry "$@"
    ;;
  netwatch|--netwatch|sockets|--sockets)
    exec /usr/local/bin/cyberdeck-netwatch "$@"
    ;;
  proxychains|--proxychains|proxychains4|chain|--chain)
    exec /usr/local/bin/cyberdeck-proxychains "$@"
    ;;
  unmask|--unmask|cyberunmask|--cyberunmask)
    exec /usr/local/bin/cyberdeck-unmask "$@"
    ;;
  antiddos|--antiddos|ddos|--ddos|shield|--shield|cybershield)
    exec /usr/local/bin/cyberdeck-antiddos "$@"
    ;;
  manual|--manual|guide|--guide|docs|--docs|handbook)
    exec /usr/local/bin/cyberdeck-manual "$@"
    ;;
  webaudit|--webaudit|cyberaudit|--cyberaudit|spider|webscan)
    exec /usr/local/bin/cyberdeck-audit "$@"
    ;;
  transitions|--transitions|anim|--anim|cursor|--cursor)
    exec /usr/local/bin/cyberdeck-transitions "$@"
    ;;
  about|--about|mission|--mission|privacy|--privacy)
    if [[ -t 1 && "${1:-}" != "--gui" ]]; then
      exec /usr/local/bin/cyberdeck-about --cli
    else
      exec /usr/local/bin/cyberdeck-about "$@"
    fi
    ;;
  vpn|--vpn|wireguard|--wireguard|warp|--warp|cloudwarp|--cloudwarp|tunnel|--tunnel)
    if [[ $# -eq 0 ]]; then
      exec /usr/local/bin/cyberdeck-vpn status
    elif [[ "$1" == "gui" ]]; then
      exec /usr/local/bin/cyberdeck-vpn-gui
    else
      exec /usr/local/bin/cyberdeck-vpn "$@"
    fi
    ;;
  gaming|--gaming)
    if [[ "${1:-status}" == "on" || "${1:-status}" == "off" ]]; then
      exec sudo /usr/local/bin/cyberdeck-gaming-mode "$@"
    else
      exec /usr/local/bin/cyberdeck-gaming-mode "${@:-status}"
    fi
    ;;
  security|--security)
    if [[ "${1:-status}" == "on" || "${1:-status}" == "off" ]]; then
      exec sudo /usr/local/bin/cyberdeck-security-mode "$@"
    else
      exec /usr/local/bin/cyberdeck-security-mode "${@:-status}"
    fi
    ;;
  audit|--audit|harden|--harden)
    exec sudo /usr/local/bin/cyberdeck-harden "${@:---audit}"
    ;;
  gpu|--gpu|drivers|--drivers)
    if [[ "${1:-}" == "--install" ]]; then
      exec sudo /usr/local/bin/cyberdeck-gpu-detect "$@"
    else
      exec /usr/local/bin/cyberdeck-gpu-detect "$@"
    fi
    ;;
  conky|--conky|cyberconky|--cyberconky)
    if (( $# > 0 )); then
      exec /usr/local/bin/start-cyberconky "$@"
    elif [[ -t 1 ]] && command -v setsid >/dev/null 2>&1; then
      setsid -f /usr/local/bin/cyberconky --show >/dev/null 2>&1 < /dev/null
      sleep 0.8
      if pgrep -f "/opt/cyberdeck/cyberconky/cyberconky.py" >/dev/null 2>&1; then
        printf "${C_GRN}[OK] CyberConky v2.7.1 LIVE & DOCKED on Right Panel!${C_RST}\n"
      else
        printf "${C_RED}[WARN] CyberConky did not start — log (${HOME}/.cache/cyberconky.log):${C_RST}\n"
        tail -n 10 "${HOME}/.cache/cyberconky.log" 2>/dev/null || true
      fi
    else
      exec /usr/local/bin/cyberconky --show
    fi
    ;;
  sandbox|--sandbox)
    if [[ "${1:-browser}" == "analysis" || "${1:-browser}" == "airgap" ]]; then
      shift || true
      exec /usr/local/bin/cyberdeck-sandbox-analysis "$@"
    else
      [[ "${1:-}" == "browser" ]] && shift || true
      exec /usr/local/bin/cyberdeck-sandbox-browser "$@"
    fi
    ;;
  steam|--steam)
    exec /usr/local/bin/cyberdeck-steam "$@"
    ;;
  explorer|--explorer|files|--files)
    exec /usr/local/bin/cyberdeck-explorer "${1:-$PWD}"
    ;;
  ai|--ai|ollama|--ollama)
    exec /usr/local/bin/cyberdeck-ai "$@"
    ;;
  *)
    # Smart fallback: if user typed `cyberdeck nmap` or `cyberdeck firewall`, print its usage!
    cmd_usage "${SUB}"
    ;;
esac
