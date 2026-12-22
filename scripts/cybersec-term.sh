#!/usr/bin/env bash
# =============================================================================
# CyberDeckOS PROFESSIONAL — Direct Tactical Tool Launcher & Usage Cheat-Sheet
# Launches CyberSec / Network / Web / Wi-Fi / OSINT / DFIR tools DIRECTLY in
# CyberTerminal (Konsole CyberDeckOS profile) with full colorized usage & examples!
#
# Modes:
#   cybersec-term <tool-key>                     # Direct Konsole launch + usage
#   cybersec-term --print <tool-key>             # Print usage inside current shell
#   cybersec-term --list                         # Print all tool categories & usage
#   cybersec-term "TITLE" "LEGACY_CMD"           # Legacy 2-arg compatibility mode
# =============================================================================
set -u

C_CYN='\033[1;38;2;56;236;255m'
C_GRN='\033[1;38;2;92;255;148m'
C_YLW='\033[1;38;2;255;214;88m'
C_MAG='\033[1;38;2;217;70;239m'
C_RED='\033[1;38;2;255;68;88m'
C_DIM='\033[38;2;130;160;180m'
C_RST='\033[0m'

print_all_tools() {
  printf "${C_CYN}====================================================================================${C_RST}\n"
  printf "${C_GRN}  CYBERDECK OS // BUILT-IN CYBERSEC, NETWORK, WEB & WI-FI SCANNER COMMAND DECK${C_RST}\n"
  printf "${C_CYN}====================================================================================${C_RST}\n"
  printf "${C_YLW}  [NETWORK SCANNERS]${C_RST}\n"
  printf "    nmap        -> Fast port, service & OS fingerprinting      (usage nmap)\n"
  printf "    masscan     -> Ultra-fast async TCP port discovery         (usage masscan)\n"
  printf "    netdiscover -> Live LAN host & MAC address discovery       (usage netdiscover)\n"
  printf "    tshark      -> Terminal live packet capture & dissection   (usage tshark)\n"
  printf "    wireshark   -> Full GUI live packet analyzer               (wireshark &)\n\n"
  printf "${C_YLW}  [WEB VULNERABILITY SCANNERS]${C_RST}\n"
  printf "    nikto       -> Web server misconfig, headers & CVE audit   (usage nikto)\n"
  printf "    sqlmap      -> Automated SQL injection detection/audit     (usage sqlmap)\n"
  printf "    gobuster    -> Directory, DNS & vhost brute-force scanner  (usage gobuster)\n"
  printf "    ffuf        -> Ultra-fast web fuzzer (dirs/params/vhosts)  (usage ffuf)\n"
  printf "    whatweb     -> Tech stack, CMS & WAF/CDN fingerprinting    (usage whatweb)\n"
  printf "    sslscan     -> TLS/SSL cipher & certificate audit          (usage sslscan)\n"
  printf "    wapiti      -> Black-box XSS/LFI/SQLi web vuln scanner     (usage wapiti)\n"
  printf "    mitmproxy   -> Interactive HTTP/HTTPS proxy inspector      (usage mitmproxy)\n\n"
  printf "${C_YLW}  [WI-FI & RF SCANNERS]${C_RST}\n"
  printf "    aircrack    -> 802.11 monitor/capture/WPA audit suite      (usage wifi)\n"
  printf "    wavemon     -> Real-time Wi-Fi signal/SNR/spectrum HUD     (usage wavemon)\n"
  printf "    iw          -> Wireless interface & AP scan (iw dev)       (usage wifi)\n\n"
  printf "${C_YLW}  [OSINT, DFIR, CRYPTO & OS HARDENING]${C_RST}\n"
  printf "    dnsrecon    -> DNS/SRV/SPF/MX & RDAP ownership lookup      (usage dnsrecon)\n"
  printf "    exiftool    -> Image/PDF/document metadata & GPS audit     (usage exiftool)\n"
  printf "    binwalk     -> Firmware extraction & entropy analysis      (usage binwalk)\n"
  printf "    sleuthkit   -> Disk partition & deleted-file forensics     (usage sleuthkit)\n"
  printf "    john/hashcat/hydra -> Authorized password & hash audits    (usage john)\n"
  printf "    lynis       -> Full Linux hardening & rootkit audit        (usage lynis)\n"
  printf "    cyberdeck-harden   -> Kernel KSPP, Firewall & SHA-256 Seal (usage harden)\n"
  printf "    cyber-anonymous    -> Tor IPv4/IPv6 & Fingerprint Shield   (usage anon)\n"
  printf "${C_DIM}------------------------------------------------------------------------------------${C_RST}\n"
  printf "  Type ${C_GRN}usage <tool>${C_RST} (e.g. ${C_CYN}usage nmap${C_RST}, ${C_CYN}usage web${C_RST}, ${C_CYN}usage wifi${C_RST}) for exact examples!\n"
}

print_tool_card() {
  local key="${1,,}"
  local bin_check="" title="" desc="" usage=""

  case "${key}" in
    nmap|network|netscan)
      bin_check="nmap"
      title="NMAP // NETWORK, PORT & SERVICE SCANNER"
      desc="Authorized host discovery, TCP/UDP port scanning, service versions & NSE scripts."
      usage="  nmap -sn 192.168.1.0/24                 # Ping sweep active hosts on LAN
  nmap -sV -sC -T4 <target>               # Service version + default safe scripts
  nmap -p- --open -T4 <target>            # Scan all 65,535 TCP ports (open only)
  sudo nmap -sS -O -A <target>            # Stealth SYN scan + OS fingerprinting
  nmap --script vuln <target>             # Authorized vulnerability NSE check"
      ;;
    masscan)
      bin_check="masscan"
      title="MASSCAN // ULTRA-FAST ASYNC PORT SCANNER"
      desc="High-speed asynchronous TCP port discovery across large authorized CIDRs."
      usage="  sudo masscan 192.168.1.0/24 -p80,443,22 --rate=1000
  sudo masscan <target> -p1-65535 --rate=2500 --open-only"
      ;;
    netdiscover|arp|arp-scan)
      bin_check="arp-scan"
      title="NETDISCOVER & ARP-SCAN // LAN DEVICE & MAC SCANNER"
      desc="Active & passive local subnet ARP device enumeration."
      usage="  sudo arp-scan --localnet                # Instant LAN IP + MAC + Vendor table
  sudo netdiscover -r 192.168.1.0/24      # Interactive active LAN scanner
  sudo netdiscover -p                     # Silent passive ARP listener"
      ;;
    tshark|wireshark|sniff)
      bin_check="tshark"
      title="TSHARK & WIRESHARK // LIVE PACKET ANALYZER"
      desc="Live network interface capture, HTTP/DNS dissection & PCAP forensics."
      usage="  ip -br a                                # List active network interfaces
  sudo tshark -i any -f 'port 53'         # Live DNS queries on all interfaces
  sudo tshark -i any -w capture.pcap      # Capture packets to PCAP file
  tshark -r capture.pcap -Y 'http.request' # Filter HTTP requests from PCAP"
      ;;
    nikto|web|webscan)
      bin_check="nikto"
      title="NIKTO // WEB SERVER VULNERABILITY & HEADER SCANNER"
      desc="Audits web servers for dangerous files, outdated software, security headers & CVEs."
      usage="  nikto -h https://target.example.com             # Full HTTPS web server audit
  nikto -h http://127.0.0.1:8765                  # Audit local dev web server
  nikto -h https://target.example.com -Tuning 123 # Focused misconfig/header scan
  nikto -h https://target.example.com -o report.txt"
      ;;
    sqlmap|sqli)
      bin_check="sqlmap"
      title="SQLMAP // AUTOMATED SQL INJECTION AUDITOR"
      desc="Authorized SQL injection detection, DBMS fingerprinting & query audit."
      usage="  sqlmap -u 'https://target.local/item?id=1' --batch --banner
  sqlmap -u 'https://target.local/item?id=1' --dbs --batch
  sqlmap -r request.txt --level=2 --risk=1 --batch"
      ;;
    gobuster|ffuf|fuzz|dir)
      bin_check="gobuster"
      title="GOBUSTER & FFUF // WEB DIRECTORY, VHOST & DNS FUZZER"
      desc="High-speed discovery of hidden endpoints, subdomains & virtual hosts."
      usage="  gobuster dir -u https://target.local -w /usr/share/wordlists/dirb/common.txt
  gobuster dns -d target.local -w /usr/share/wordlists/dirb/common.txt
  ffuf -u https://target.local/FUZZ -w /usr/share/wordlists/dirb/common.txt -mc 200,301,302"
      ;;
    whatweb|wafw00f|recon)
      bin_check="whatweb"
      title="WHATWEB & WAFW00F // WEB STACK & WAF FINGERPRINTER"
      desc="Identifies CMS, JS frameworks, web servers, CDNs & Web Application Firewalls."
      usage="  whatweb -v https://target.example.com   # Verbose technology stack fingerprint
  wafw00f https://target.example.com      # Detect Cloudflare/AWS/Akamai/ModSec WAF"
      ;;
    sslscan|tls|ssl)
      bin_check="sslscan"
      title="SSLSCAN // TLS CIPHER & CERTIFICATE AUDITOR"
      desc="Inspects TLS 1.2/1.3 cipher suites, weak protocols, HSTS & X.509 certificates."
      usage="  sslscan target.example.com:443          # Full TLS protocol & cipher audit
  sslscan --show-certificate target.example.com"
      ;;
    wapiti)
      bin_check="wapiti"
      title="WAPITI // BLACK-BOX WEB VULNERABILITY SCANNER"
      desc="Crawls authorized web apps for XSS, SQLi, LFI, SSRF & security header flaws."
      usage="  wapiti -u https://target.local/ -m xss,sql,exec,file
  wapiti -u https://target.local/ --flush-session -f txt -o wapiti-report.txt"
      ;;
    mitmproxy)
      bin_check="mitmproxy"
      title="MITMPROXY // INTERACTIVE HTTP/HTTPS TRAFFIC INSPECTOR"
      desc="Interactive terminal & web TLS/HTTP request inspection and replay proxy."
      usage="  mitmproxy -p 8080                       # Interactive TUI proxy on :8080
  mitmweb --listen-host 127.0.0.1 -p 8080 # Browser UI proxy (loopback-only)"
      ;;
    aircrack|aircrack-ng|wifi|wireless)
      bin_check="aircrack-ng"
      title="AIRCRACK-NG & IW // WI-FI & 802.11 SECURITY SCANNER SUITE"
      desc="Wireless interface discovery, AP/channel scanning, monitor mode & authorized WPA audit."
      usage="  iw dev                                  # List wireless adapters (USB Wi-Fi / PCIe)
  sudo iw dev wlan0 scan | grep -E 'SSID|signal|freq'  # Quick nearby Wi-Fi AP scan
  sudo airmon-ng check kill && sudo airmon-ng start wlan0  # Enable monitor mode
  sudo airodump-ng wlan0mon               # Live 2.4/5GHz Wi-Fi AP & client scanner
  aircrack-ng -w /usr/share/wordlists/rockyou.txt capture-01.cap"
      ;;
    wavemon|rf)
      bin_check="wavemon"
      title="WAVEMON // LIVE WI-FI RF & SPECTRUM SIGNAL MONITOR"
      desc="Real-time ncurses Wi-Fi signal/noise ratio, bitrate, link quality & AP scanner."
      usage="  wavemon                                 # Launch live interactive RF HUD (F3 = Scan)
  nmcli dev wifi list                     # Quick table of nearby SSIDs, channels & security"
      ;;
    dnsrecon|dns|osint)
      bin_check="dnsrecon"
      title="DNSRECON & WHOIS // DNS & DOMAIN OSINT ENGINE"
      desc="Enumerates A/AAAA/MX/NS/TXT/SPF/DMARC/SRV records, zone transfers & RDAP."
      usage="  dnsrecon -d target.example.com          # Standard A/MX/NS/SOA/TXT enumeration
  dnsrecon -d target.example.com -t axfr  # Authorized zone transfer test
  whois target.example.com                # Registrar & RDAP ownership details
  dig +short ANY target.example.com"
      ;;
    exiftool|metadata)
      bin_check="exiftool"
      title="EXIFTOOL // IMAGE, PDF & DOCUMENT METADATA FORENSICS"
      desc="Extracts or strips GPS coordinates, camera serials, software & author metadata."
      usage="  exiftool photo.jpg                      # Inspect all EXIF/GPS/XMP tags
  exiftool -all= photo.jpg                # Strip all identifying metadata cleanly"
      ;;
    binwalk|firmware)
      bin_check="binwalk"
      title="BINWALK // FIRMWARE & EMBEDDED BINARY FORENSICS"
      desc="Analyzes firmware images, SquashFS/LZMA offsets, signatures & entropy."
      usage="  binwalk firmware.bin                    # Scan embedded signatures & filesystems
  binwalk -e firmware.bin                 # Extract embedded filesystem contents"
      ;;
    sleuthkit|dfir|foremost)
      bin_check="fls"
      title="SLEUTHKIT & FOREMOST // DISK & DELETED-FILE FORENSICS"
      desc="Disk image partition mapping, deleted inode recovery & file carving."
      usage="  mmls disk.img                           # List disk image partitions
  fls -r -p disk.img                      # List active & deleted files
  foremost -i disk.img -o ./recovered/    # Carve deleted images/PDFs/archives"
      ;;
    yara|radare2|r2)
      bin_check="yara"
      title="YARA & RADARE2 // MALWARE RULES & BINARY ANALYSIS"
      desc="YARA threat-hunting rules & Radare2 disassembly/reverse-engineering."
      usage="  yara -r rules.yar ./samples/            # Scan directory against YARA rules
  r2 -A ./binary                          # Analyze binary (afl = functions, pdf = disasm)"
      ;;
    john|hashcat|hydra|crypto)
      bin_check="john"
      title="JOHN, HASHCAT & HYDRA // AUTHORIZED PASSWORD & HASH AUDIT"
      desc="Offline hash strength auditing & authorized authentication resilience testing."
      usage="  john --wordlist=/usr/share/wordlists/rockyou.txt hashes.txt
  hashcat -m 0 -a 0 md5.txt wordlist.txt  # Benchmark: hashcat -b
  hydra -l admin -P passwords.txt ssh://127.0.0.1"
      ;;
    lynis|audit)
      bin_check="lynis"
      title="LYNIS & CHKROOTKIT // ENTERPRISE LINUX SECURITY AUDIT"
      desc="Comprehensive CIS/Linux compliance hardening & rootkit check."
      usage="  sudo lynis audit system                 # Full system compliance & hardening score
  sudo chkrootkit                         # Check for known rootkit signatures
  sudo cyberdeck-harden --audit           # CyberDeckOS KSPP Kernel & Anti-Tamper Score"
      ;;
    harden|security)
      bin_check="cyberdeck-harden"
      title="CYBERDECK-HARDEN // KERNEL KSPP, FIREWALL & ANTI-TAMPER SEAL"
      desc="Applies & verifies KSPP kernel locks, anti-debug ptrace=2, UFW, AppArmor & SHA-256 seal."
      usage="  sudo cyberdeck-harden --audit           # Show full 12-point OS security score
  sudo cyberdeck-harden --verify          # Verify SHA-256 anti-tamper manifest
  sudo cyberdeck-harden --apply           # Re-apply kernel hardening & re-seal"
      ;;
    anon|anonsurf|tor)
      bin_check="cyber-anonymous"
      title="CYBER // ANONYMOUS MODE — FULL SYSTEM TOR & FINGERPRINT SHIELD"
      desc="Routes all IPv4 TCP + DNS through Tor, kills IPv6/WebRTC leaks & rotates identity."
      usage="  sudo cyber-anonymous start              # Engage full Tor + IPv6 kill-switch
  sudo cyber-anonymous changeid           # Rotate Tor exit IP + digital fingerprint
  cyber-anonymous status                  # Show live exit IP & shield status
  sudo cyber-anonymous stop               # Restore direct network cleanly"
      ;;
    *)
      print_all_tools
      return 0
      ;;
  esac

  printf "${C_CYN}====================================================================================${C_RST}\n"
  printf "${C_GRN}  CYBERDECK OS // %s${C_RST}\n" "${title}"
  printf "${C_DIM}  %s${C_RST}\n" "${desc}"
  printf "${C_CYN}====================================================================================${C_RST}\n"
  if [[ -n "${bin_check}" ]]; then
    if command -v "${bin_check}" >/dev/null 2>&1; then
      printf "  ${C_GRN}[STATUS] READY${C_RST} -> $(command -v "${bin_check}")\n\n"
    else
      printf "  ${C_YLW}[STATUS] NOT INSTALLED YET${C_RST} -> Install quickly: ${C_CYN}sudo apt update && sudo apt install -y %s${C_RST}\n\n" "${bin_check}"
    fi
  fi
  printf "${C_YLW}  QUICK USAGE & AUTHORIZED COMMANDS:${C_RST}\n"
  printf "${C_CYN}%s${C_RST}\n" "${usage}"
  printf "${C_DIM}------------------------------------------------------------------------------------${C_RST}\n"
  printf "  Tip: Type ${C_GRN}tools${C_RST} for ALL built-in scanners, or ${C_GRN}usage <tool>${C_RST} anytime!\n"
}

case "${1:-}" in
  --list|-l|list|all|"")
    print_all_tools
    exit 0
    ;;
  --print|-p)
    print_tool_card "${2:-all}"
    exit 0
    ;;
  --run-inner)
    TOOL_KEY="${2:-all}"
    EXTRA_CMD="${3:-}"
    export CYBERDECK_BANNER_SHOWN=1
    print_tool_card "${TOOL_KEY}"
    if [[ -n "${EXTRA_CMD}" ]]; then
      echo ""
      eval "${EXTRA_CMD}" || true
    fi
    echo ""
    exec bash -i
    ;;
esac

# Direct GUI launch into Konsole (CyberDeckOS WHITEHATDEV Profile!)
TOOL_ARG="$1"
LEGACY_CMD="${2:-}"

# Auto-map legacy 2-arg calls (e.g. cybersec-term "NMAP NETWORK MAPPER" "nmap --version...") to rich tool cards!
MAPPED_KEY="${TOOL_ARG,,}"
case "${MAPPED_KEY}" in
  *nmap*)        MAPPED_KEY="nmap" ;;
  *masscan*)     MAPPED_KEY="masscan" ;;
  *dnsrecon*)    MAPPED_KEY="dnsrecon" ;;
  *exiftool*)    MAPPED_KEY="exiftool" ;;
  *whatweb*)     MAPPED_KEY="whatweb" ;;
  *tshark*)      MAPPED_KEY="tshark" ;;
  *mitmproxy*)   MAPPED_KEY="mitmproxy" ;;
  *netdiscover*) MAPPED_KEY="netdiscover" ;;
  *sqlmap*)      MAPPED_KEY="sqlmap" ;;
  *nikto*)       MAPPED_KEY="nikto" ;;
  *gobuster*|*ffuf*) MAPPED_KEY="gobuster" ;;
  *sslscan*)     MAPPED_KEY="sslscan" ;;
  *wapiti*)      MAPPED_KEY="wapiti" ;;
  *sleuthkit*)   MAPPED_KEY="sleuthkit" ;;
  *binwalk*)     MAPPED_KEY="binwalk" ;;
  *yara*)        MAPPED_KEY="yara" ;;
  *radare2*)     MAPPED_KEY="radare2" ;;
  *foremost*)    MAPPED_KEY="foremost" ;;
  *lynis*)       MAPPED_KEY="lynis" ;;
  *john*)        MAPPED_KEY="john" ;;
  *hashcat*)     MAPPED_KEY="hashcat" ;;
  *hydra*)       MAPPED_KEY="hydra" ;;
  *aircrack*|*wifi*) MAPPED_KEY="aircrack" ;;
  *wavemon*)     MAPPED_KEY="wavemon" ;;
  *harden*)      MAPPED_KEY="harden" ;;
  *anon*)        MAPPED_KEY="anon" ;;
esac

if [[ -t 0 && -t 1 && -z "${CYBERSEC_FORCE_KONSOLE:-}" ]]; then
  print_tool_card "${MAPPED_KEY}"
  exit 0
fi

if command -v konsole >/dev/null 2>&1; then
  exec konsole --profile CyberDeckOS.profile -p "tabtitle=${TOOL_ARG^^}" -e /usr/local/bin/cybersec-term --run-inner "${MAPPED_KEY}" "${LEGACY_CMD}"
else
  exec x-terminal-emulator -e /usr/local/bin/cybersec-term --run-inner "${MAPPED_KEY}" "${LEGACY_CMD}"
fi
