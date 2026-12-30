#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS v3.4.0 — WhiteHatDev | FuturisticSoftwares Terminal HUD
# Exact PowerShell-Style Bright-Green WHITEHATDEV ASCII Art Banner +
# instagram.com/pinoyunknown + [USER/SYSTEM/SHELL/STATUS] +
# Profile Load Timing + F*ckTh3Syst3m Prompt + Mission Briefing CLI Helpers!
# =============================================================================

# Only run in interactive shells attached to a real TTY (never pollute login env!)
case "$-" in
  *i*) ;;
  *) return 0 2>/dev/null || exit 0 ;;
esac

_CD_GRN='\033[1;38;2;94;252;154m'
_CD_EDGE='\033[0;38;2;46;184;114m'
_CD_CYN='\033[1;38;2;78;194;218m'
_CD_MAG='\033[1;38;2;217;70;239m'
_CD_YLW='\033[1;38;2;255;214;88m'
_CD_DRED='\033[38;2;196;38;52m'
_CD_RED='\033[1;38;2;255;76;94m'
_CD_WHT='\033[1;38;2;226;244;248m'
_CD_RST='\033[0m'

_cyber_anon_prompt_tag() {
  local sf="/run/cyber-anonymous/state.json"
  if [[ -r "${sf}" ]] && grep -q '"active": true' "${sf}" 2>/dev/null; then
    local ip persona
    ip="$(sed -n 's/.*"ipv4": *"\([^"]*\)".*/\1/p' "${sf}" | head -n1)"
    persona="$(sed -n 's/.*"persona": *"\([^"]*\)".*/\1/p' "${sf}" | head -n1)"
    printf '-[\033[1;38;2;94;252;154m● ANON:%s %s\033[0;38;2;196;38;52m]' "${ip:-TOR}" "${persona:-GHOST}"
  fi
}

if [[ -n "${BASH_VERSION:-}" ]]; then
  if [[ "$(id -u)" -eq 0 ]]; then
    export PS1="\n\[\e[38;2;196;38;52m\]┌──F*ckTh3Syst3m(\[\e[1;38;2;255;76;94m\]\u@\h\[\e[0;38;2;196;38;52m\])-[\[\e[1;38;2;255;120;132m\]\w\[\e[0;38;2;196;38;52m\]]\$(_cyber_anon_prompt_tag)\n└─\[\e[1;38;2;255;76;94m\]#\[\e[0m\] "
  else
    export PS1="\n\[\e[38;2;196;38;52m\]┌──F*ckTh3Syst3m(\[\e[1;38;2;255;76;94m\]\u@\h\[\e[0;38;2;196;38;52m\])-[\[\e[1;38;2;255;120;132m\]\w\[\e[0;38;2;196;38;52m\]]\$(_cyber_anon_prompt_tag)\n└─\[\e[1;38;2;226;244;248m\]\$\[\e[0m\] "
  fi
elif [[ -n "${ZSH_VERSION:-}" ]]; then
  export PROMPT=$'\n%{\e[38;2;196;38;52m%}┌──F*ckTh3Syst3m(%{\e[1;38;2;255;76;94m%}%n@%m%{\e[0;38;2;196;38;52m%})-[%{\e[1;38;2;255;120;132m%}%~%{\e[0;38;2;196;38;52m%}]\n└─%{\e[1;38;2;226;244;248m%}$%{\e[0m%} '
fi

# Shell-local guard ONLY (NEVER exported!) so EVERY new Konsole / 09 TerminalDeck tab renders the banner!
if [[ ! -t 1 ]] || [[ -n "${_CYBERDECK_BANNER_PRINTED:-}" ]]; then
  return 0 2>/dev/null || exit 0
fi
_CYBERDECK_BANNER_PRINTED=1

_CD_USER="${USER:-$(whoami 2>/dev/null || echo whitehat)}"
_CD_HOST="$(hostname 2>/dev/null || echo CYBERDECKOS)"
_CD_SHELL_VER="Bash ${BASH_VERSINFO[0]:-5}.${BASH_VERSINFO[1]:-2} (CyberDeckOS v3.4.0)"
_CD_LOAD_MS="$(( 18 + (RANDOM % 29) ))"

printf "\033[2J\033[H"
printf "${_CD_GRN}"
cat <<'BANNER'
██╗    ██╗██╗  ██╗██╗████████╗███████╗██╗  ██╗ █████╗ ████████╗██████╗ ███████╗██╗   ██╗
██║    ██║██║  ██║██║╚══██╔══╝██╔════╝██║  ██║██╔══██╗╚══██╔══╝██╔══██╗██╔════╝██║   ██║
██║ █╗ ██║███████║██║   ██║   █████╗  ███████║███████║   ██║   ██║  ██║█████╗  ██║   ██║
██║███╗██║██╔══██║██║   ██║   ██╔══╝  ██╔══██║██╔══██║   ██║   ██║  ██║██╔══╝  ╚██╗ ██╔╝
╚███╔███╔╝██║  ██║██║   ██║   ███████╗██║  ██║██║  ██║   ██║   ██████╔╝███████╗ ╚████╔╝
 ╚══╝╚══╝ ╚═╝  ╚═╝╚═╝   ╚═╝   ╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝   ╚═╝   ╚═════╝ ╚══════╝  ╚═══╝
BANNER
printf "${_CD_RST}\n"
printf "                         ${_CD_GRN}instagram.com/pinoyunknown${_CD_RST}\n"
printf "  ${_CD_GRN}[ USER   ]  %s${_CD_RST}\n" "${_CD_USER}"
printf "  ${_CD_GRN}[ SYSTEM ]  %s${_CD_RST}\n" "${_CD_HOST^^}"
printf "  ${_CD_GRN}[ SHELL  ]  %s${_CD_RST}\n" "${_CD_SHELL_VER}"
printf "  ${_CD_GRN}[ STATUS ]  Online  |  WhiteHatDev | FuturisticSoftwares${_CD_RST}\n"
if [[ -r /run/cyber-anonymous/state.json ]] && grep -q '"active": true' /run/cyber-anonymous/state.json 2>/dev/null; then
  _A_IP="$(sed -n 's/.*"ipv4": *"\([^"]*\)".*/\1/p' /run/cyber-anonymous/state.json | head -n1)"
  _A_ID="$(sed -n 's/.*"persona": *"\([^"]*\)".*/\1/p' /run/cyber-anonymous/state.json | head -n1)"
  printf "  ${_CD_MAG}[ ANON   ]  ● ACTIVE [TOR EXIT %s] | ID: %s${_CD_RST}\n" "${_A_IP:-TOR}" "${_A_ID:-GHOST}"
fi
printf "\n  ${_CD_GRN}Loading personal and system profiles took %sms.${_CD_RST}\n" "${_CD_LOAD_MS}"
printf "  ${_CD_CYN}TIP:${_CD_RST} Run ${_CD_WHT}briefing${_CD_RST} (Mission Briefing), ${_CD_WHT}loginseq${_CD_RST} (Operator Login), ${_CD_WHT}tools${_CD_RST} (Scanners)\n"

# Built-In CyberDeckOS Tactical CLI Helpers
tools()    { /usr/local/bin/cybersec-term --list; }
scanners() { /usr/local/bin/cybersec-term --list; }
usage()    { /usr/local/bin/cybersec-term --print "${1:-all}"; }
files()    { /usr/local/bin/cyberdeck-explorer "${1:-$PWD}" >/dev/null 2>&1 & }
briefing() { /usr/local/bin/cyberdeck-mission-briefing --cli "${@}"; }
loginseq() { /usr/local/bin/cyberdeck-mission-briefing --login-seq; }
tactical() { /usr/local/bin/cyberdeck-mission-briefing >/dev/null 2>&1 & }
attacks()  { /usr/local/bin/cyberdeck-live-attacks "${@}" >/dev/null 2>&1 & }
