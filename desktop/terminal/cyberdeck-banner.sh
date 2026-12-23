#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v2.2.0 — WHITEHATDEV Holographic Konsole HUD
# Displays WHITEHATDEV pixel banner + live CYBER // ANONYMOUS MODE state & IP!
# =============================================================================

case "$-" in
  *i*) ;;
  *) return 0 2>/dev/null || exit 0 ;;
esac

_CD_GRN='\033[1;38;2;92;255;148m'
_CD_CYN='\033[1;38;2;56;236;255m'
_CD_MAG='\033[1;38;2;217;70;239m'
_CD_YLW='\033[1;38;2;255;214;88m'
_CD_DRED='\033[38;2;185;28;44m'
_CD_RED='\033[1;38;2;255;68;88m'
_CD_DIM='\033[38;2;120;145;165m'
_CD_RST='\033[0m'

_cyber_anon_prompt_tag() {
  local sf="/run/cyber-anonymous/state.json"
  if [[ -r "${sf}" ]] && grep -q '"active": true' "${sf}" 2>/dev/null; then
    local ip persona
    ip="$(sed -n 's/.*"ipv4": *"\([^"]*\)".*/\1/p' "${sf}" | head -n1)"
    persona="$(sed -n 's/.*"persona": *"\([^"]*\)".*/\1/p' "${sf}" | head -n1)"
    printf '-[\033[1;38;2;92;255;148m● ANON:%s %s\033[0;38;2;185;28;44m]' "${ip:-TOR}" "${persona:-GHOST}"
  fi
}

if [[ -n "${BASH_VERSION:-}" ]]; then
  if [[ "$(id -u)" -eq 0 ]]; then
    export PS1="\n\[\e[38;2;185;28;44m\]┌──F*ckTh3Syst3m(\[\e[1;38;2;255;68;88m\]\u@\h\[\e[0;38;2;185;28;44m\])-[\[\e[1;38;2;56;236;255m\]\w\[\e[0;38;2;185;28;44m\]]\$(_cyber_anon_prompt_tag)\n└─\[\e[1;38;2;255;68;88m\]#\[\e[0m\] "
  else
    export PS1="\n\[\e[38;2;185;28;44m\]┌──F*ckTh3Syst3m(\[\e[1;38;2;255;68;88m\]\u@\h\[\e[0;38;2;185;28;44m\])-[\[\e[1;38;2;56;236;255m\]\w\[\e[0;38;2;185;28;44m\]]\$(_cyber_anon_prompt_tag)\n└─\[\e[1;38;2;92;255;148m\]\$\[\e[0m\] "
  fi
elif [[ -n "${ZSH_VERSION:-}" ]]; then
  export PROMPT=$'\n%{\e[38;2;185;28;44m%}┌──F*ckTh3Syst3m(%{\e[1;38;2;255;68;88m%}%n@%m%{\e[0;38;2;185;28;44m%})-[%{\e[1;38;2;56;236;255m%}%~%{\e[0;38;2;185;28;44m%}]\n└─%{\e[1;38;2;92;255;148m%}$%{\e[0m%} '
fi

if [[ -n "${CYBERDECK_BANNER_SHOWN:-}" ]]; then
  return 0 2>/dev/null || exit 0
fi
export CYBERDECK_BANNER_SHOWN=1

_CD_USER="${USER:-$(whoami 2>/dev/null || echo whitehat)}"
_CD_HOST="$(hostname 2>/dev/null || echo CYBERDECKOS)"
_CD_SHELL_VER="CyberDeck Bash ${BASH_VERSINFO[0]:-5}.${BASH_VERSINFO[1]:-2}"
_CD_ANON_LINE="○ STANDBY (DIRECT)  — run 'cyber-anonymous' to engage Tor + IPv6 + Fingerprint Shield"
if [[ -r /run/cyber-anonymous/state.json ]] && grep -q '"active": true' /run/cyber-anonymous/state.json 2>/dev/null; then
  _A_IP="$(sed -n 's/.*"ipv4": *"\([^"]*\)".*/\1/p' /run/cyber-anonymous/state.json | head -n1)"
  _A_ID="$(sed -n 's/.*"persona": *"\([^"]*\)".*/\1/p' /run/cyber-anonymous/state.json | head -n1)"
  _CD_ANON_LINE="● ACTIVE [TOR EXIT ${_A_IP:-TOR}] | IPv6: SHIELDED | ID: ${_A_ID:-GHOST}"
fi

printf "\033[2J\033[H"
printf "${_CD_GRN}"
cat <<'BANNER'
██╗    ██╗██╗  ██╗██╗████████╗███████╗██╗  ██╗ █████╗ ████████╗██████╗ ███████╗██╗   ██╗
██║    ██║██║  ██║██║╚══██╔══╝██╔════╝██║  ██║██╔══██╗╚══██╔══╝██╔══██╗██╔════╝██║   ██║
██║ █╗ ██║███████║██║   ██║   █████╗  ███████║███████║   ██║   ██║  ██║█████╗  ██║   ██║
██║███╗██║██╔══██║██║   ██║   ██╔══╝  ██╔══██║██╔══██║   ██║   ██║  ██║██╔══╝  ╚██╗ ██╔╝
╚███╔███╔╝██║  ██║██║   ██║   ███████╗██║  ██║██║  ██║   ██║   ██████╔╝███████╗ ╚████╔╝ 
 ╚══╝╚══╝ ╚═╝  ╚═╝╚═╝   ╚═╝   ╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝   ╚═╝   ╚═════╝ ╚══════╝  ╚═══╝  

                         instagram.com/pinoyunknown
BANNER
printf "${_CD_RST}\n"
printf "  ${_CD_GRN}[ USER   ]  %s${_CD_RST}\n" "${_CD_USER}"
printf "  ${_CD_CYN}[ SYSTEM ]  %s${_CD_RST}\n" "${_CD_HOST^^}"
printf "  ${_CD_YLW}[ SHELL  ]  %s${_CD_RST}\n" "${_CD_SHELL_VER}"
printf "  ${_CD_MAG}[ ANON   ]  %s${_CD_RST}\n" "${_CD_ANON_LINE}"
printf "  ${_CD_CYN}[ CLI    ]  Type 'cyberdeck' | 'cyberdeck help' | 'cyberdeck --version' | 'cyberdeck --update' | 'cyberdeck --upgrade'${_CD_RST}\n"
printf "  ${_CD_CYN}[ TOOLS  ]  Type 'tools' or 'usage <nmap|nikto|sqlmap|gobuster|wifi|web|harden>' for instant commands${_CD_RST}\n"
printf "${_CD_DIM}─────────────────────────────────────────────────────────────────────────────────────────${_CD_RST}\n"

# Built-In CyberTerminal Tactical Scanner & Usage Helpers
tools()    { /usr/local/bin/cybersec-term --list; }
scanners() { /usr/local/bin/cybersec-term --list; }
usage()    { /usr/local/bin/cybersec-term --print "${1:-all}"; }
files()    { /usr/local/bin/cyberdeck-explorer "${1:-$PWD}" >/dev/null 2>&1 & }
