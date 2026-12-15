#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL v1.0.0 — WHITEHATDEV Terminal HUD Banner & Prompt
# Matches TERMINALDECK // FS-OS // CYBERDECK UI & Virtual Screen Display art!
# =============================================================================

# Only print on interactive terminals
case "$-" in
  *i*) ;;
  *) return 0 2>/dev/null || exit 0 ;;
esac

# Avoid double-printing inside nested subshells
if [[ -n "${CYBERDECK_BANNER_SHOWN:-}" ]]; then
  return 0 2>/dev/null || exit 0
fi
export CYBERDECK_BANNER_SHOWN=1

_CD_CYN='\033[1;38;2;56;236;255m'
_CD_GRN='\033[1;38;2;74;255;156m'
_CD_EMR='\033[38;2;46;242;164m'
_CD_DIM='\033[38;2;120;175;195m'
_CD_RED='\033[1;38;2;255;85;120m'
_CD_RST='\033[0m'

_CD_USER="${USER:-$(whoami 2>/dev/null || echo whitehat)}"
_CD_HOST="$(hostname 2>/dev/null || echo CYBERDECKOS)"
_CD_SHELL="$(basename "${SHELL:-bash}")"
_CD_KERN="$(uname -r 2>/dev/null | cut -d- -f1)"
_CD_VER="v1.1.0"

printf "\n"
printf "${_CD_GRN}"
cat <<'BANNER'
 ██╗    ██╗██╗  ██╗██╗████████╗███████╗██╗  ██╗ █████╗ ████████╗██████╗ ███████╗██╗   ██╗
 ██║    ██║██║  ██║██║╚══██╔══╝██╔════╝██║  ██║██╔══██╗╚══██╔══╝██╔══██╗██╔════╝██║   ██║
 ██║ █╗ ██║███████║██║   ██║   █████╗  ███████║███████║   ██║   ██║  ██║█████╗  ██║   ██║
 ██║███╗██║██╔══██║██║   ██║   ██╔══╝  ██╔══██║██╔══██║   ██║   ██║  ██║██╔══╝  ╚██╗ ██╔╝
 ╚███╔███╔╝██║  ██║██║   ██║   ███████╗██║  ██║██║  ██║   ██║   ██████╔╝███████╗ ╚████╔╝ 
  ╚══╝╚══╝ ╚═╝  ╚═╝╚═╝   ╚═╝   ╚══════╝╚═╝  ╚═╝╚═╝  ╚═╝   ╚═╝   ╚═════╝ ╚══════╝  ╚═══╝  
BANNER
printf "${_CD_RST}"
printf "${_CD_EMR}                          instagram.com/pinoyunknown  //  CyberDeckOS %s${_CD_RST}\n\n" "${_CD_VER}"
printf "  ${_CD_CYN}[ USER   ]${_CD_RST}  %s\n" "${_CD_USER}"
printf "  ${_CD_CYN}[ SYSTEM ]${_CD_RST}  %s (CyberDeckOS PROFESSIONAL %s // Kernel %s)\n" "${_CD_HOST^^}" "${_CD_VER}" "${_CD_KERN}"
printf "  ${_CD_CYN}[ SHELL  ]${_CD_RST}  %s // FS-OS TerminalDeck HUD\n" "${_CD_SHELL}"
printf "  ${_CD_CYN}[ STATUS ]${_CD_RST}  ${_CD_GRN}Online${_CD_RST}  |  Apps: ${_CD_CYN}cyberbrowser${_CD_RST} · ${_CD_CYN}cyberdeck-world${_CD_RST} · ${_CD_CYN}cyberdeck-vdisplay${_CD_RST} · ${_CD_CYN}cyberdeck-update${_CD_RST}\n"
printf "${_CD_DIM}──────────────────────────────────────────────────────────────────────────────────────────${_CD_RST}\n\n"

# Apply matching two-line tactical HUD prompt for bash / zsh
if [[ -n "${BASH_VERSION:-}" ]]; then
  export PS1="\[\e[38;2;255;85;120m\]┌──WhiteHatDev(\[\e[1;38;2;56;236;255m\]\u@\h\[\e[0;38;2;255;85;120m\])-[\[\e[1;38;2;74;255;156m\]\w\[\e[0;38;2;255;85;120m\]]\n└─\[\e[1;38;2;56;236;255m\]\$\[\e[0m\] "
elif [[ -n "${ZSH_VERSION:-}" ]]; then
  export PROMPT=$'%{\e[38;2;255;85;120m%}┌──WhiteHatDev(%{\e[1;38;2;56;236;255m%}%n@%m%{\e[0;38;2;255;85;120m%})-[%{\e[1;38;2;74;255;156m%}%~%{\e[0;38;2;255;85;120m%}]\n└─%{\e[1;38;2;56;236;255m%}$%{\e[0m%} '
fi
