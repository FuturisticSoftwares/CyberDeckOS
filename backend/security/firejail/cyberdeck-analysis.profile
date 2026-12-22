# CyberDeckOS PROFESSIONAL — Air-Gapped Malware & Forensic Analysis Sandbox
include globals.local
net none
private
private-dev
private-tmp
caps.drop all
nonewprivs
noroot
seccomp
nogroups
shell none
memory-deny-write-execute
