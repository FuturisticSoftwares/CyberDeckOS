# CyberDeckOS PROFESSIONAL — Hardened Browser Sandbox Profile (Firejail)
include globals.local
blacklist ${HOME}/.ssh
blacklist ${HOME}/.gnupg
blacklist ${HOME}/.aws
blacklist /etc/cyberdeck
caps.drop all
nonewprivs
noroot
private-tmp
seccomp
protocol unix,inet,inet6,netlink
netfilter
