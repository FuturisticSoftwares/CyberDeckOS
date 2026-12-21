#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v2.0.1 — WHITEHATDEV PowerShell-Matched Konsole HUD
# Matches the exact WHITEHATDEV pixel banner, color scheme & two-line prompt!
# =============================================================================

# Only print on interactive terminals
case "$-" in
  *i*) ;;
  *) return 0 2>/dev/null || exit 0 ;;
esac

_CD_GRN='\033[1;38;2;92;255;148m'
_CD_CYN='\033[1;38;2;56;236;255m'
_CD_YLW='\033[1;38;2;255;214;88m'
_CD_DRED='\033[38;2;185;28;44m'
_CD_RED='\033[1;38;2;255;68;88m'
_CD_DIM='\033[38;2;120;145;165m'
_CD_RST='\033[0m'

# Always apply the exact two-line tactical HUD prompt (bash / zsh)
if [[ -n "${BASH_VERSION:-}" ]]; then
  if [[ "$(id -u)" -eq 0 ]]; then
    export PS1="\n\[\e[38;2;185;28;44m\]┌──F*ckTh3Syst3m(\[\e[1;38;2;255;68;88m\]\u@\h\[\e[0;38;2;185;28;44m\])-[\[\e[1;38;2;56;236;255m\]\w\[\e[0;38;2;185;28;44m\]]\n└─\[\e[1;38;2;255;68;88m\]#\[\e[0m\] "
  else
    export PS1="\n\[\e[38;2;185;28;44m\]┌──F*ckTh3Syst3m(\[\e[1;38;2;255;68;88m\]\u@\h\[\e[0;38;2;185;28;44m\])-[\[\e[1;38;2;56;236;255m\]\w\[\e[0;38;2;185;28;44m\]]\n└─\[\e[1;38;2;92;255;148m\]\$\[\e[0m\] "
  fi
elif [[ -n "${ZSH_VERSION:-}" ]]; then
  export PROMPT=$'\n%{\e[38;2;185;28;44m%}┌──F*ckTh3Syst3m(%{\e[1;38;2;255;68;88m%}%n@%m%{\e[0;38;2;185;28;44m%})-[%{\e[1;38;2;56;236;255m%}%~%{\e[0;38;2;185;28;44m%}]\n└─%{\e[1;38;2;92;255;148m%}$%{\e[0m%} '
fi

# Print the WHITEHATDEV pixel banner once per terminal session
if [[ -n "${CYBERDECK_BANNER_SHOWN:-}" ]]; then
  return 0 2>/dev/null || exit 0
fi
export CYBERDECK_BANNER_SHOWN=1

_CD_USER="${USER:-$(whoami 2>/dev/null || echo whitehat)}"
_CD_HOST="$(hostname 2>/dev/null || echo CYBERDECKOS)"
_CD_SHELL_VER="CyberDeck Bash ${BASH_VERSINFO[0]:-5}.${BASH_VERSINFO[1]:-2}"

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
printf "  ${_CD_GRN}[ STATUS ]  Online${_CD_RST}\n"
printf "${_CD_DIM}─────────────────────────────────────────────────────────────────────────────────────────${_CD_RST}\n"
