#!/usr/bin/env python3
"""
CyberDeckOS v3.6.0 — 36 Live Cyber Attacks & Incidents (Global & SEA Gov Cyber Warfare SOC)
WhiteHatDev | FuturisticSoftwares

100% REAL-TIME, ZERO FAKE DATA, ZERO SIMULATIONS, 100% LAWFUL & ETHICAL:
  Live Multi-Feed Threat-Intelligence Engine (UTC Timestamped):
    • CIRCL RansomLook Disclosed Ransomware Victims & Group Dossiers (ransomlook.io)
    • OpenPhish Real-Time Phishing / Scam / Fraudster Websites + Live IP/ISP Resolution
    • Abuse.ch Feodo Tracker & SSLBL Active Botnet C2 Servers
    • EmergingThreats Compromised Botnet/Proxy Nodes & CINS Army Active Attackers
    • Blocklist.de Real-Time Web/Apache Exploits, DDoS Bots, Strong Repeat IPs & SSH Brute-Force
    • CISA Known Exploited Vulnerabilities (KEV) & CISA Official Government Advisories
    • DeFiLlama Disclosed Crypto/Web3 Heists
    • Cleanly Parsed Real-Time Cyber Warfare & Gov News (The Hacker News, BleepingComputer,
      DarkReading, CISA Advisories — all HTML entities cleanly decoded)
  UI & Visual Intelligence Upgrades (v3.6.0):
    • Crisp Vector-Drawn Full-Color Country Flag Icons (QPainter) for 60+ Nations (All 11 ASEAN + Global)
    • Comfortable, Separated Category Chip Bar + Interactive Sorting + Non-Truncated 10-Column Table
    • Collapsible News Drawer + Bottom Instant-Preview Intel Bar + Minimal Compact Action Buttons
  Tab 2 — SE Asia (All 11 ASEAN Nations + PH Priority) & Global Gov Cyber Attacks & Portal Monitor:
    • Top Table: Live Real-Time Government Cyber Attacks Across ALL Attack Types (Ransomware,
      Defacement, DDoS/Outage, Gov Phishing, CVE/DB/Server Exploits, APT/Gov Advisories)
    • Bottom Table: Live Passive Read-Only Portal Monitor (HTTP, Latency, WAF/CDN, TLS Cert,
      Security Headers Audit, Outage/DDoS & Defacement Signature Checks) + Minimal Compact SCAN Button
  Pop-Out GOD'S EYE 4-Tab Deep Forensic & Attribution Drawer:
    • Tab 1: Attacker Identity, Geo/GPS, Reverse PTR & Anti-Evasion Correlation (VPN / Proxy /
      Residential Proxy / Datacenter / Tor Onionoo / Cloudflare Passive Origin IP Hunter via
      DNS A/AAAA/MX/SPF/DMARC + 12 Unproxied Subdomains + crt.sh SANs + Shodan + RDAP + Motive/TTP)
    • Tab 2: Target & Vulnerability Surface Audit (Websites, Databases, Servers, Edge Appliances,
      TLS Certificate, Missing Security Headers, Shodan Exposed Ports & CVEs)
    • Tab 3: Full Combined Forensic Dossier (SHA-256 Sealed Export)
    • Tab 4: 1-Click Police / CERT Legal Preservation & Subpoena Report (PNP-ACG / NBI-CCD /
      DICT-CERT / ASEAN CERTs / Cloudflare & Upstream Abuse Desks)
"""
import concurrent.futures
import datetime
import hashlib
import html as html_lib
import ipaddress
import json
import os
import re
import socket
import ssl
import subprocess
import sys
import time
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path

APP_VERSION = "3.6.0"
UA = (
    "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 "
    "(KHTML, like Gecko) CyberDeckOS-LiveAttacks/3.6.0 (WhiteHatDev)"
)

COUNTRY_COORDS = {
    # All 11 Southeast Asia (ASEAN + Timor-Leste)
    "PH": (14.60, 120.98, "Philippines"),
    "SG": (1.35, 103.82, "Singapore"),
    "MY": (3.14, 101.69, "Malaysia"),
    "ID": (-6.20, 106.85, "Indonesia"),
    "TH": (13.75, 100.50, "Thailand"),
    "VN": (21.03, 105.85, "Vietnam"),
    "BN": (4.90, 114.94, "Brunei"),
    "KH": (11.56, 104.92, "Cambodia"),
    "LA": (17.97, 102.63, "Laos"),
    "MM": (19.76, 96.08, "Myanmar"),
    "TL": (-8.56, 125.57, "Timor-Leste"),
    # Global Nations
    "US": (39.83, -98.58, "United States"),
    "GB": (54.00, -2.00, "United Kingdom"),
    "DE": (51.17, 10.45, "Germany"),
    "FR": (46.23, 2.21, "France"),
    "NL": (52.13, 5.29, "Netherlands"),
    "RU": (61.52, 105.32, "Russia"),
    "CN": (35.86, 104.20, "China"),
    "JP": (36.20, 138.25, "Japan"),
    "KR": (35.91, 127.77, "South Korea"),
    "AU": (-25.27, 133.78, "Australia"),
    "CA": (56.13, -106.35, "Canada"),
    "BR": (-14.24, -51.93, "Brazil"),
    "IN": (20.59, 78.96, "India"),
    "UA": (48.38, 31.17, "Ukraine"),
    "PL": (51.92, 19.15, "Poland"),
    "IT": (41.87, 12.57, "Italy"),
    "ES": (40.46, -3.75, "Spain"),
    "SE": (60.13, 18.64, "Sweden"),
    "CH": (46.82, 8.23, "Switzerland"),
    "HK": (22.32, 114.17, "Hong Kong"),
    "TW": (23.70, 120.96, "Taiwan"),
    "MX": (23.63, -102.55, "Mexico"),
    "ZA": (-30.56, 22.94, "South Africa"),
    "IL": (31.05, 34.85, "Israel"),
    "TR": (38.96, 35.24, "Turkey"),
    "RO": (45.94, 24.97, "Romania"),
    "BG": (42.73, 25.49, "Bulgaria"),
    "CZ": (49.82, 15.47, "Czechia"),
    "AE": (23.42, 53.85, "UAE"),
    "SA": (23.89, 45.08, "Saudi Arabia"),
    "CO": (4.57, -74.30, "Colombia"),
    "EC": (-1.83, -78.18, "Ecuador"),
    "PK": (30.38, 69.35, "Pakistan"),
    "AR": (-38.42, -63.62, "Argentina"),
    "NO": (60.47, 8.47, "Norway"),
    "FI": (61.92, 25.75, "Finland"),
    "DK": (56.26, 9.50, "Denmark"),
    "BE": (50.50, 4.47, "Belgium"),
    "AT": (47.52, 14.55, "Austria"),
    "IE": (53.14, -7.69, "Ireland"),
    "NZ": (-40.90, 174.89, "New Zealand"),
    "IR": (32.43, 53.69, "Iran"),
    "KP": (40.34, 127.51, "North Korea"),
    "PS": (31.95, 35.23, "Palestine"),
    "PT": (39.40, -8.22, "Portugal"),
    "GR": (39.07, 21.82, "Greece"),
    "HU": (47.16, 19.50, "Hungary"),
    "SK": (48.67, 19.70, "Slovakia"),
    "CL": (-35.68, -71.54, "Chile"),
    "PE": (-9.19, -75.02, "Peru"),
    "NG": (9.08, 8.68, "Nigeria"),
    "EG": (26.82, 30.80, "Egypt"),
    "KE": (-0.02, 37.91, "Kenya"),
    "EU": (50.85, 4.35, "European Union"),
    "GLOBAL": (0.0, 0.0, "Global"),
}

SEA_CODES = {"PH", "SG", "MY", "ID", "TH", "VN", "BN", "KH", "LA", "MM", "TL"}

# Official Southeast Asian (ALL ASEAN Nations + Philippines Priority) + Global Government Portals
GOV_WATCHLIST = [
    # Philippines (.gov.ph — Priority National, Security, Financial & Civic Agencies)
    ("PH", "Philippines · Official Gazette / GovPH", "https://www.gov.ph/"),
    ("PH", "Philippines · DICT (Info & Comm Tech / CERT-PH)", "https://dict.gov.ph/"),
    ("PH", "Philippines · PNP (Philippine National Police)", "https://pnp.gov.ph/"),
    ("PH", "Philippines · NBI (National Bureau of Investigation)", "https://www.nbi.gov.ph/"),
    ("PH", "Philippines · BSP (Bangko Sentral ng Pilipinas)", "https://www.bsp.gov.ph/"),
    ("PH", "Philippines · BIR (Bureau of Internal Revenue)", "https://www.bir.gov.ph/"),
    ("PH", "Philippines · COMELEC (Commission on Elections)", "https://comelec.gov.ph/"),
    ("PH", "Philippines · DOH (Department of Health)", "https://www.doh.gov.ph/"),
    ("PH", "Philippines · DFA (Department of Foreign Affairs)", "https://www.dfa.gov.ph/"),
    ("PH", "Philippines · DOST (Dept. of Science & Tech)", "https://www.dost.gov.ph/"),
    ("PH", "Philippines · Senate of the Philippines", "https://web.senate.gov.ph/"),
    ("PH", "Philippines · Supreme Court of the Philippines", "https://sc.judiciary.gov.ph/"),
    ("PH", "Philippines · PhilHealth National Insurance", "https://www.philhealth.gov.ph/"),
    ("PH", "Philippines · SSS (Social Security System)", "https://www.sss.gov.ph/"),
    ("PH", "Philippines · LTO (Land Transportation Office)", "https://lto.gov.ph/"),
    # All Other Southeast Asian (ASEAN) Nations
    ("SG", "Singapore · Gov.sg National Portal", "https://www.gov.sg/"),
    ("SG", "Singapore · CSA / SingCERT Cyber Security Agency", "https://www.csa.gov.sg/"),
    ("MY", "Malaysia · MyGovernment Portal", "https://www.malaysia.gov.my/"),
    ("MY", "Malaysia · NACSA National Cyber Security Agency", "https://www.nacsa.gov.my/"),
    ("ID", "Indonesia · Portal Nasional Indonesia.go.id", "https://indonesia.go.id/"),
    ("ID", "Indonesia · BSSN National Cyber & Crypto Agency", "https://www.bssn.go.id/"),
    ("TH", "Thailand · Royal Thai Government Portal", "https://www.thaigov.go.th/"),
    ("VN", "Vietnam · Government News Portal (Chinhphu)", "https://chinhphu.vn/"),
    ("BN", "Brunei Darussalam · Gov.bn Portal", "https://www.gov.bn/"),
    ("KH", "Cambodia · Ministry of Foreign Affairs (Gov.kh)", "https://www.mfaic.gov.kh/"),
    ("LA", "Laos · Ministry of Foreign Affairs (Gov.la)", "https://www.mofa.gov.la/"),
    ("MM", "Myanmar · Ministry of Information (Gov.mm)", "https://www.moi.gov.mm/"),
    # Global Allied Government Cyber & National Portals
    ("US", "USA · CISA (Cybersecurity & Infra Security Agency)", "https://www.cisa.gov/"),
    ("GB", "UK · GOV.UK National Portal", "https://www.gov.uk/"),
    ("JP", "Japan · Prime Minister / Gov.jp Portal", "https://www.japan.go.jp/"),
    ("AU", "Australia · Australian Government Portal", "https://www.australia.gov.au/"),
    ("IN", "India · MyGov National Portal", "https://www.mygov.in/"),
    ("KR", "South Korea · Korea.kr Government Portal", "https://www.korea.kr/"),
    ("EU", "European Union · Official Europa Portal", "https://european-union.europa.eu/"),
]

DEFACEMENT_MARKERS = (
    "hacked by", "defaced by", "pwned by", "owned by", "rooted by",
    "greetz to", "we are anonymous", "cyber army was here", "system compromised by",
    "touched by", "security breached by",
)

GOV_KEYWORDS_RE = re.compile(
    r"\.gov(?:\.[a-z]{2})?\b|\.go\.[a-z]{2}\b|\.gob\.[a-z]{2}\b|\.gouv\.[a-z]{2}\b|\.mil\b"
    r"|\b(?:ministry|government|municipality|police|senate|parliament|embassy|judiciary|"
    r"republic of|city of|county of|dept\.?\s+of|department of|philippines|barangay|"
    r"dict|nbi|pnp|bssn|singcert|mycert|thaicert|vncert|cisa|federal|national agency|"
    r"defense ministry|armed forces|customs|immigration|supreme court|treasury)\b",
    re.I,
)

# Cloudflare IPv4 CIDRs (Official Public Ranges for Passive Behind-Cloudflare Verification)
CF_CIDRS = [
    ipaddress.ip_network(c) for c in (
        "173.245.48.0/20", "103.21.244.0/22", "103.22.200.0/22", "103.31.4.0/22",
        "141.101.64.0/18", "108.162.192.0/18", "190.93.240.0/20", "188.114.96.0/20",
        "197.234.240.0/22", "198.41.128.0/17", "162.158.0.0/15", "104.16.0.0/13",
        "104.24.0.0/14", "172.64.0.0/13", "131.0.72.0/22",
    )
]

VPN_DC_KEYWORDS = (
    "mullvad", "nordvpn", "proton", "expressvpn", "surfshark", "private internet access",
    "cyberghost", "ivpn", "windscribe", "m247", "datacamp", "tzulo", "choopa", "vultr",
    "digitalocean", "hetzner", "ovh", "linode", "akamai", "amazon", "aws", "google cloud",
    "microsoft azure", "oracle cloud", "alibaba", "tencent", "contabo", "leaseweb",
    "frantech", "buyvm", "stark industries", "pfcloud", "aeza", "hostinger", "ionos",
    "scaleway", "kamatera", "packet", "equinix", "cloudflare", "fastly", "ddos-guard",
    "sucuri", "imperva", "incapsula", "psychz", "cogent", "server", "hosting", "vps",
    "cloud", "datacenter", "data center", "colocation", "proxy", "vpn", "anonymous",
)

PORT_SERVICE_MAP = {
    21: ("FTP", "Server/File Transfer (Cleartext Credentials / Bounce Risk)"),
    22: ("SSH", "Linux/Server Remote Shell (Brute-Force / Key Compromise Target)"),
    23: ("Telnet", "Legacy Unencrypted Admin Shell (CRITICAL Botnet Target)"),
    25: ("SMTP", "Mail Server (Relay / Phishing / Origin IP Leak Vector)"),
    53: ("DNS", "DNS Server (Zone Transfer / Amplification Risk)"),
    80: ("HTTP", "Web Server / Website CMS (SQLi / XSS / Defacement / Webshell Target)"),
    110: ("POP3", "Mail Retrieval Service"),
    139: ("NetBIOS", "Windows File Sharing Surface"),
    143: ("IMAP", "Mail Server Surface"),
    443: ("HTTPS", "TLS Web Application / API / Admin Login Surface"),
    445: ("SMB", "Windows SMB Share (Ransomware Lateral Movement / EternalBlue Surface)"),
    587: ("SMTP-Sub", "Authenticated Mail Submission Server"),
    1433: ("MSSQL", "Microsoft SQL Database Server (Direct DB Intrusion Target)"),
    1521: ("OracleDB", "Oracle Database Server (Direct DB Intrusion Target)"),
    2082: ("cPanel", "Web Hosting Control Panel (Website Takeover Target)"),
    2083: ("cPanel-SSL", "Web Hosting Control Panel (Website Takeover Target)"),
    3306: ("MySQL/MariaDB", "SQL Database Server (Data Exfiltration / Dump Target)"),
    3389: ("RDP", "Windows Remote Desktop (Top Ransomware Initial Access Vector)"),
    5432: ("PostgreSQL", "PostgreSQL Database Server (Direct DB Intrusion Target)"),
    5900: ("VNC", "Remote GUI Desktop (Weak Auth Intrusion Target)"),
    6379: ("Redis", "In-Memory Database/Cache (Unauth RCE / Data Dump Target)"),
    8080: ("HTTP-Alt", "Web Proxy / Tomcat / Admin Panel / API Gateway"),
    8443: ("HTTPS-Alt", "SSL Admin Panel / Firewall / VPN Appliance Management"),
    9200: ("Elasticsearch", "Search/Log Database (Exposed Data Breach Target)"),
    27017: ("MongoDB", "NoSQL Database Server (Ransomware Wipe / Breach Target)"),
}

SEV_ORDER = {"CRITICAL": 0, "HIGH": 1, "MEDIUM": 2, "LOW": 3, "INFO": 4, "OK": 5}

CATEGORY_COLORS = {
    "GOV / CRITICAL INFRA": "#ff55a3",
    "RANSOMWARE GROUPS": "#ff4d5a",
    "PHISHING / SCAM SITES": "#ffb347",
    "BOTNET C2 (FEODO/SSLBL)": "#ff7849",
    "DDOS / COMPROMISED": "#ff6b81",
    "WEB / APACHE EXPLOITS": "#38d9ff",
    "SSH / BRUTE-FORCE": "#6ec1ff",
    "CISA EXPLOITED CVEs": "#c084fc",
    "CISA GOV ADVISORIES": "#a78bfa",
    "CRYPTO / DEFI HEISTS": "#facc15",
}


def _clean_html_text(raw: str, max_len: int = 320) -> str:
    """Decode nested HTML entities (&lt;div...&gt;) and strip tags cleanly for readable SOC feeds."""
    if not raw:
        return ""
    s = html_lib.unescape(html_lib.unescape(str(raw)))
    s = re.sub(r"<script[^>]*>.*?</script>", " ", s, flags=re.I | re.S)
    s = re.sub(r"<style[^>]*>.*?</style>", " ", s, flags=re.I | re.S)
    s = re.sub(r"<[^>]+>", " ", s)
    s = html_lib.unescape(s)
    s = re.sub(r"\s+", " ", s).strip()
    return s[:max_len]


def _is_cloudflare_ip(ip: str) -> bool:
    try:
        addr = ipaddress.ip_address(ip.strip())
        return any(addr in net for net in CF_CIDRS)
    except Exception:
        return False


def _is_ipv4(val: str) -> bool:
    return bool(re.match(r"^\d{1,3}(?:\.\d{1,3}){3}$", str(val or "").strip()))


def _http_get(url: str, timeout: float = 8.0, headers: dict | None = None) -> bytes:
    hdrs = {"User-Agent": UA, "Accept": "application/json, application/xml, text/plain, */*"}
    if headers:
        hdrs.update(headers)
    req = urllib.request.Request(url, headers=hdrs)
    ctx = ssl.create_default_context()
    with urllib.request.urlopen(req, timeout=timeout, context=ctx) as resp:
        return resp.read(2_600_000)


def _fetch_json(url: str, timeout: float = 8.0, retries: int = 1):
    for attempt in range(retries + 1):
        try:
            return json.loads(_http_get(url, timeout=timeout + attempt * 2.5).decode("utf-8", "ignore"))
        except Exception:
            if attempt >= retries:
                return None
    return None


def _fetch_text(url: str, timeout: float = 8.0, retries: int = 0) -> str:
    for attempt in range(retries + 1):
        try:
            return _http_get(url, timeout=timeout + attempt * 2.0).decode("utf-8", "ignore")
        except Exception:
            if attempt >= retries:
                return ""
    return ""


def _infer_cc(text: str, domain: str = "") -> str:
    low = f"{text} {domain}".lower()
    if re.search(r"\.gov\.ph\b|\.ph\b|philippines|manila|quezon|cebu|davao|taguig|makati|philhealth|comelec|dict\.gov", low):
        return "PH"
    if re.search(r"\.gov\.sg\b|\.sg\b|singapore|singcert", low):
        return "SG"
    if re.search(r"\.gov\.my\b|\.my\b|malaysia|kuala lumpur|mycert|nacsa", low):
        return "MY"
    if re.search(r"\.go\.id\b|\.id\b|indonesia|jakarta|bssn", low):
        return "ID"
    if re.search(r"\.go\.th\b|\.th\b|thailand|bangkok|thaicert", low):
        return "TH"
    if re.search(r"\.gov\.vn\b|\.vn\b|vietnam|hanoi|ho chi minh|vncert|chinhphu", low):
        return "VN"
    if re.search(r"\.gov\.bn\b|\.bn\b|brunei", low):
        return "BN"
    if re.search(r"\.gov\.kh\b|\.kh\b|cambodia|phnom penh", low):
        return "KH"
    if re.search(r"\.gov\.la\b|\.la\b|\blaos\b|vientiane", low):
        return "LA"
    if re.search(r"\.gov\.mm\b|\.mm\b|myanmar|yangon", low):
        return "MM"
    if re.search(r"\.gov\.tl\b|timor-leste|east timor", low):
        return "TL"
    for cc, (_, _, name) in COUNTRY_COORDS.items():
        if cc in ("GLOBAL", "EU"):
            continue
        if len(name) >= 4 and re.search(rf"\b{re.escape(name.lower())}\b", low):
            return cc
    if re.search(r"\busa\b|united states|california|texas|new york|florida|\.gov\b|cisa", low):
        return "US"
    if re.search(r"\buk\b|britain|london|england|\.gov\.uk\b", low):
        return "GB"
    if re.search(r"europa\.eu|european union", low):
        return "EU"
    m = re.search(r"\.([a-z]{2})$", domain.lower().strip())
    if m and m.group(1).upper() in COUNTRY_COORDS:
        return m.group(1).upper()
    return "GLOBAL"


def _classify_motive_and_surface(category: str, group: str, method: str, details: str) -> tuple[str, str, str]:
    """Returns (purpose_motive, target_surface, mitre_tactic)."""
    low = f"{category} {group} {method} {details}".lower()
    if "ransom" in low or "extort" in low or "lockbit" in low or "qilin" in low or "akira" in low or "play" in low or "cl0p" in low or "dragonforce" in low:
        return (
            "Financial Extortion & Stolen Data Leak (Double-Extortion Ransomware)",
            "Servers, Databases, Domain Controllers & File Shares (SMB/RDP/VPN)",
            "TA0040 Impact / T1486 Data Encrypted + TA0010 Exfiltration",
        )
    if "defac" in low or "hacktiv" in low or "cyber army" in low:
        return (
            "Hacktivist Propaganda / Political Disruption / Website Defacement",
            "Public Websites, CMS Panels, Web Servers & DNS Records",
            "TA0040 Impact / T1491 Defacement + T1190 Exploit Public App",
        )
    if "ddos" in low or "outage" in low or "origin error" in low or "degraded" in low:
        return (
            "Service Denial / Infrastructure Disruption (DDoS / Overload)",
            "Edge Firewalls, Web Servers, DNS & Public Government Portals",
            "TA0040 Impact / T1498 Network Denial of Service",
        )
    if "phish" in low or "scam" in low or "fraud" in low or "credential" in low:
        return (
            "Financial Fraud / Banking & Gov Account Credential Theft",
            "Citizen/Employee Logins, OAuth Sessions, Payment Cards & Identity",
            "TA0001 Initial Access / T1566 Phishing + TA0006 Credential Access",
        )
    if "defi" in low or "crypto" in low or "heist" in low:
        return (
            "Direct Financial Theft / Liquidity Drain (Web3 / Smart Contract)",
            "Smart Contracts, Private Keys, Bridges & DeFi Protocol Vaults",
            "TA0040 Impact / T1657 Financial Theft",
        )
    if "botnet" in low or "feodo" in low or "sslbl" in low or "c2" in low or "compromised" in low:
        return (
            "Botnet Command & Control / Initial Access Broker / Proxy Laundering",
            "Compromised Routers, Servers, Endpoints & Enterprise Networks",
            "TA0011 Command & Control / T1090 Proxy + T1071 App Layer C2",
        )
    if "cve" in low or "kev" in low or "advisory" in low or "zero-day" in low:
        return (
            "Active Zero-Day / N-Day Exploitation & Espionage / Ransomware Entry",
            "Edge VPN/Firewalls, Web Servers, Databases & Unpatched OS Services",
            "TA0001 Initial Access / T1190 Exploit Public-Facing Application",
        )
    if "apache" in low or "web" in low or "sqli" in low or "rfi" in low:
        return (
            "Web Server Takeover / SQL Database Extraction / Webshell Planting",
            "Websites, PHP/Apache/Nginx Servers, APIs & Back-End SQL Databases",
            "TA0001 Initial Access / T1190 + T1505.003 Web Shell",
        )
    return (
        "Automated Credential Stuffing / Server Takeover / Botnet Recruitment",
        "Linux SSH Servers, Database Admin Portals & Cloud VPS Hosts",
        "TA0006 Credential Access / T1110 Brute Force",
    )


def _classify_infra_badge(ip: str, isp: str, org: str, proxy_flag: bool, hosting_flag: bool, mobile_flag: bool = False, tor_flag: bool = False) -> str:
    low = f"{isp} {org}".lower()
    tags = []
    if tor_flag:
        tags.append("TOR-EXIT")
    if _is_cloudflare_ip(ip) or "cloudflare" in low:
        tags.append("CLOUDFLARE")
    elif any(k in low for k in ("akamai", "fastly", "cloudfront", "sucuri", "imperva", "ddos-guard")):
        tags.append("CDN/WAF")
    if proxy_flag:
        tags.append("VPN/PROXY")
    if hosting_flag or any(k in low for k in VPN_DC_KEYWORDS):
        if "CLOUDFLARE" not in tags:
            tags.append("DATACENTER/VPS")
    if mobile_flag:
        tags.append("MOBILE-CARRIER/RES-PROXY")
    if not tags and ip:
        tags.append("RESIDENTIAL/ISP")
    badge = "[" + "+".join(tags[:2]) + "] " if tags else ""
    provider = (isp or org or "Unresolved").strip()
    return f"{badge}{provider}"[:62]


def _batch_geoip(ips: list[str]) -> dict[str, dict]:
    uniq = [ip for ip in dict.fromkeys(ips) if _is_ipv4(ip)][:95]
    if not uniq:
        return {}
    out: dict[str, dict] = {}
    try:
        payload = json.dumps([
            {"query": ip, "fields": "status,query,country,countryCode,regionName,city,lat,lon,isp,org,as,mobile,proxy,hosting"}
            for ip in uniq
        ]).encode()
        req = urllib.request.Request(
            "http://ip-api.com/batch",
            data=payload,
            headers={"Content-Type": "application/json", "User-Agent": UA},
            method="POST",
        )
        with urllib.request.urlopen(req, timeout=8.0) as resp:
            arr = json.loads(resp.read().decode("utf-8", "ignore"))
            if isinstance(arr, list):
                for row in arr:
                    if isinstance(row, dict) and row.get("status") == "success" and row.get("query"):
                        out[row["query"]] = row
    except Exception:
        pass
    return out


def _resolve_hosts_parallel(hosts: list[str], limit: int = 24) -> dict[str, str]:
    uniq = [h for h in dict.fromkeys(hosts) if h and not _is_ipv4(h)][:limit]
    res: dict[str, str] = {}
    if not uniq:
        return res

    def _one(h: str):
        try:
            old_t = socket.getdefaulttimeout()
            socket.setdefaulttimeout(2.2)
            try:
                return h, socket.gethostbyname(h)
            finally:
                socket.setdefaulttimeout(old_t)
        except Exception:
            return h, ""

    with concurrent.futures.ThreadPoolExecutor(max_workers=12) as ex:
        for h, ip in ex.map(_one, uniq):
            if ip:
                res[h] = ip
    return res


def _inspect_tls_cert(host: str, port: int = 443, timeout: float = 4.5) -> dict:
    """Strictly passive TLS handshake certificate metadata inspection."""
    if not host or _is_ipv4(host):
        return {}
    try:
        ctx = ssl.create_default_context()
        with socket.create_connection((host, port), timeout=timeout) as sock:
            with ctx.wrap_socket(sock, server_hostname=host) as ssock:
                cert = ssock.getpeercert() or {}
                subj = dict(x[0] for x in cert.get("subject", ()))
                iss = dict(x[0] for x in cert.get("issuer", ()))
                sans = [v for k, v in cert.get("subjectAltName", ()) if k == "DNS"]
                not_after = cert.get("notAfter", "")
                days_left = None
                if not_after:
                    try:
                        exp = datetime.datetime.strptime(not_after, "%b %d %H:%M:%S %Y %Z").replace(tzinfo=datetime.timezone.utc)
                        days_left = (exp - datetime.datetime.now(datetime.timezone.utc)).days
                    except Exception:
                        pass
                return {
                    "verified": True,
                    "tls_version": ssock.version() or "TLS",
                    "common_name": subj.get("commonName", host),
                    "issuer": iss.get("organizationName") or iss.get("commonName") or "Unknown CA",
                    "expires": not_after,
                    "days_left": days_left,
                    "san_count": len(sans),
                    "sans_sample": sans[:10],
                }
    except ssl.SSLCertVerificationError as e:
        return {"verified": False, "error": f"SSL Verification Warning: {str(e)[:90]}"}
    except Exception:
        return {}


def check_gov_portal_health(cc: str, name: str, url: str) -> dict:
    """Strictly passive, single read-only HTTP GET health, security-header & defacement-anomaly probe."""
    parsed = urllib.parse.urlparse(url)
    host = parsed.hostname or ""
    ip = ""
    try:
        ip = socket.gethostbyname(host)
    except Exception:
        ip = ""

    now_utc = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC")
    t0 = time.monotonic()
    ctx = ssl.create_default_context()
    req = urllib.request.Request(
        url,
        headers={
            "User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36",
            "Accept": "text/html,application/xhtml+xml,*/*;q=0.8",
        },
    )
    http_code = 0
    server_hdr = ""
    cf_ray = ""
    title = ""
    status_label = "UNREACHABLE"
    severity = "HIGH"
    attack_signal = "Availability / Timeout"
    defacement_flag = ""
    err_msg = ""
    missing_hdrs: list[str] = []

    def _audit_hdrs(hmap: dict):
        low_h = {k.lower(): v for k, v in hmap.items()}
        checks = [
            ("strict-transport-security", "HSTS"),
            ("content-security-policy", "CSP"),
            ("x-frame-options", "XFO"),
            ("x-content-type-options", "NOSNIFF"),
        ]
        return [lbl for key, lbl in checks if key not in low_h]

    def _inspect_html(body_bytes: bytes):
        nonlocal title, defacement_flag
        txt = body_bytes[:14336].decode("utf-8", "ignore")
        tm = re.search(r"<title[^>]*>(.*?)</title>", txt, re.I | re.S)
        if tm:
            title = _clean_html_text(tm.group(1), 90)
        low = txt.lower()
        for mk in DEFACEMENT_MARKERS:
            if mk in low:
                defacement_flag = mk
                break

    try:
        with urllib.request.urlopen(req, timeout=7.0, context=ctx) as resp:
            http_code = int(resp.status)
            hdr_dict = dict(resp.headers.items())
            server_hdr = str(resp.headers.get("Server") or "")
            cf_ray = str(resp.headers.get("CF-Ray") or "")
            missing_hdrs = _audit_hdrs(hdr_dict)
            _inspect_html(resp.read(16384))
            if defacement_flag:
                status_label = f"ALERT: DEFACEMENT SIGNATURE ('{defacement_flag}')"
                severity = "CRITICAL"
                attack_signal = "DEFACEMENT ALERT"
            elif 200 <= http_code < 400:
                status_label = "ONLINE (HEALTHY)"
                severity = "OK"
                attack_signal = "HEALTHY"
            else:
                status_label = f"HTTP {http_code}"
                severity = "MEDIUM"
                attack_signal = f"ANOMALY HTTP {http_code}"
    except urllib.error.HTTPError as e:
        http_code = int(e.code)
        hdr_dict = dict((e.headers or {}).items())
        server_hdr = str(hdr_dict.get("Server") or hdr_dict.get("server") or "")
        cf_ray = str(hdr_dict.get("CF-Ray") or hdr_dict.get("cf-ray") or "")
        missing_hdrs = _audit_hdrs(hdr_dict)
        waf_hint = any(k in server_hdr.lower() for k in ("cloudflare", "akamai", "imperva", "cloudfront", "sucuri", "fastly")) or bool(cf_ray)
        if http_code in (401, 403, 406, 429):
            status_label = f"ONLINE (WAF PROTECTED · {server_hdr or 'Edge WAF'})" if waf_hint else f"ONLINE (RESTRICTED HTTP {http_code})"
            severity = "OK"
            attack_signal = "WAF PROTECTED"
        elif http_code in (500, 502, 503, 504, 520, 521, 522, 523, 524, 525, 526):
            status_label = f"DEGRADED / ORIGIN ERROR (HTTP {http_code} — POSSIBLE DDOS OR SERVER OUTAGE)"
            severity = "CRITICAL"
            attack_signal = f"DDOS / OUTAGE (HTTP {http_code})"
        else:
            status_label = f"HTTP {http_code}"
            severity = "MEDIUM"
            attack_signal = f"HTTP {http_code}"
    except Exception as e:
        err_msg = str(e)[:95]
        if "CERTIFICATE_VERIFY_FAILED" in err_msg or "SSL" in err_msg.upper():
            status_label = f"TLS / SSL CERT WARNING ({err_msg[:44]})"
            severity = "MEDIUM"
            attack_signal = "TLS CERT MISCONFIG"
        else:
            status_label = f"UNREACHABLE / TIMEOUT ({err_msg[:42]})"
            severity = "HIGH"
            attack_signal = "UNREACHABLE / POSSIBLE DDOS"

    latency_ms = int((time.monotonic() - t0) * 1000)
    sec_posture = "ALL 4 CORE HDRS OK" if (http_code and not missing_hdrs) else (
        f"MISSING: {', '.join(missing_hdrs)}" if missing_hdrs else "NO HTTP HDRS"
    )
    return {
        "cc": cc,
        "country_name": COUNTRY_COORDS.get(cc, (0, 0, cc))[2],
        "is_sea": cc in SEA_CODES,
        "name": name,
        "url": url,
        "domain": host,
        "ip": ip or "DNS Fail",
        "http_code": http_code,
        "latency_ms": latency_ms,
        "server": server_hdr or ("Cloudflare" if cf_ray else ("Cloudflare IP" if _is_cloudflare_ip(ip) else "Direct Origin")),
        "cf_ray": cf_ray,
        "title": title or (err_msg if err_msg else "Protected / Headless"),
        "status": status_label,
        "attack_signal": attack_signal,
        "sec_posture": sec_posture,
        "missing_hdrs": missing_hdrs,
        "severity": severity,
        "defacement_flag": defacement_flag,
        "checked_utc": now_utc,
    }


def fetch_gov_watchlist_status(extra_urls: list[tuple[str, str, str]] | None = None) -> list[dict]:
    targets = list(GOV_WATCHLIST) + list(extra_urls or [])
    results: list[dict] = []
    with concurrent.futures.ThreadPoolExecutor(max_workers=14) as ex:
        futs = [ex.submit(check_gov_portal_health, cc, nm, u) for cc, nm, u in targets]
        for f in futs:
            try:
                results.append(f.result())
            except Exception:
                pass
    return results


def fetch_real_time_incidents() -> dict:
    """Fetch 100% real, live, non-simulated global & SEA cyber warfare & government attack feeds in parallel."""
    now_utc = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC")
    with concurrent.futures.ThreadPoolExecutor(max_workers=16) as ex:
        f_rl = ex.submit(_fetch_json, "https://www.ransomlook.io/api/recent/65", 9.0, 1)
        f_feodo = ex.submit(_fetch_json, "https://feodotracker.abuse.ch/downloads/ipblocklist.json", 7.5, 0)
        f_sslbl = ex.submit(_fetch_text, "https://sslbl.abuse.ch/blacklist/sslipblacklist.txt", 7.0, 0)
        f_kev = ex.submit(_fetch_json, "https://www.cisa.gov/sites/default/files/feeds/known_exploited_vulnerabilities.json", 9.0, 0)
        f_hacks = ex.submit(_fetch_json, "https://api.llama.fi/hacks", 8.0, 0)
        f_phish = ex.submit(_fetch_text, "https://raw.githubusercontent.com/openphish/public_feed/refs/heads/main/feed.txt", 7.5, 0)
        f_et = ex.submit(_fetch_text, "https://rules.emergingthreats.net/blockrules/compromised-ips.txt", 7.5, 0)
        f_cins = ex.submit(_fetch_text, "https://cinsscore.com/list/ci-badguys.txt", 7.5, 0)
        f_apache = ex.submit(_fetch_text, "https://lists.blocklist.de/lists/apache.txt", 7.0, 0)
        f_ssh = ex.submit(_fetch_text, "https://lists.blocklist.de/lists/ssh.txt", 7.0, 0)
        f_bots = ex.submit(_fetch_text, "https://lists.blocklist.de/lists/bots.txt", 7.0, 0)
        f_strong = ex.submit(_fetch_text, "https://lists.blocklist.de/lists/strongips.txt", 7.0, 0)
        f_thn = ex.submit(_fetch_text, "https://feeds.feedburner.com/TheHackersNews", 8.0, 0)
        f_bc = ex.submit(_fetch_text, "https://www.bleepingcomputer.com/feed/", 8.0, 0)
        f_dr = ex.submit(_fetch_text, "https://www.darkreading.com/rss.xml", 8.0, 0)
        f_cisa_adv = ex.submit(_fetch_text, "https://www.cisa.gov/cybersecurity-advisories/all.xml", 8.0, 0)

        rl_raw = f_rl.result()
        feodo_raw = f_feodo.result()
        sslbl_txt = f_sslbl.result()
        kev_raw = f_kev.result()
        hacks_raw = f_hacks.result()
        phish_txt = f_phish.result()
        et_txt = f_et.result()
        cins_txt = f_cins.result()
        apache_txt = f_apache.result()
        ssh_txt = f_ssh.result()
        bots_txt = f_bots.result()
        strong_txt = f_strong.result()
        thn_xml = f_thn.result()
        bc_xml = f_bc.result()
        dr_xml = f_dr.result()
        cisa_adv_xml = f_cisa_adv.result()

    def _pick_ips(txt: str, limit: int) -> list[str]:
        lines = [ln.strip() for ln in txt.splitlines() if _is_ipv4(ln.strip())]
        if not lines:
            return []
        step = max(1, len(lines) // limit)
        return lines[::step][:limit]

    sslbl_ips = _pick_ips(sslbl_txt, 10)
    et_ips = _pick_ips(et_txt, 12)
    cins_ips = _pick_ips(cins_txt, 10)
    apache_ips = _pick_ips(apache_txt, 12)
    ssh_ips = _pick_ips(ssh_txt, 10)
    bots_ips = _pick_ips(bots_txt, 10)
    strong_ips = _pick_ips(strong_txt, 8)
    feodo_list = [x for x in (feodo_raw or []) if isinstance(x, dict) and x.get("ip_address")][:15]

    # Parse OpenPhish hosts early so we can live-resolve their Attacker IPs + GeoIP + Proxy/Cloudflare badges!
    phish_entries: list[tuple[str, str]] = []
    if phish_txt:
        seen_hosts = set()
        for ln in phish_txt.splitlines():
            u = ln.strip()
            if not u.startswith(("http://", "https://")):
                continue
            try:
                host = (urllib.parse.urlparse(u).hostname or "").lower()
            except Exception:
                continue
            if not host or host in seen_hosts:
                continue
            seen_hosts.add(host)
            phish_entries.append((u, host))
            if len(phish_entries) >= 28:
                break

    phish_ip_map = _resolve_hosts_parallel([h for _, h in phish_entries], limit=24)

    all_ips_for_geo = (
        [x["ip_address"] for x in feodo_list]
        + sslbl_ips + et_ips + cins_ips + apache_ips + ssh_ips + bots_ips + strong_ips
        + list(phish_ip_map.values())
    )
    geo_map = _batch_geoip(all_ips_for_geo)

    incidents: list[dict] = []
    feed_status: dict[str, int] = {}
    gov_hits = 0

    def _add_inc(item: dict):
        nonlocal gov_hits
        purpose, surface, tactic = _classify_motive_and_surface(
            item.get("category", ""), item.get("group", ""), item.get("method", ""), item.get("details", "")
        )
        item.setdefault("motive", purpose)
        item.setdefault("target_surface", surface)
        item.setdefault("mitre", tactic)
        if item.get("is_gov") or item.get("category") in ("GOV / CRITICAL INFRA", "CISA GOV ADVISORIES"):
            item["is_gov"] = True
            gov_hits += 1
        else:
            item["is_gov"] = False
        incidents.append(item)

    # 1. CIRCL RansomLook Live Disclosed Ransomware Attacks (+ Gov/Critical Infra Tagging)
    rl_count = 0
    if isinstance(rl_raw, list):
        for r in rl_raw[:60]:
            if not isinstance(r, dict):
                continue
            victim = str(r.get("post_title") or "").strip()
            group = str(r.get("group_name") or "").strip()
            if not victim or not group:
                continue
            desc = _clean_html_text(str(r.get("description") or ""), 300)
            dom_m = re.search(
                r"\b([a-z0-9][a-z0-9-]{1,48}\.(?:gov\.[a-z]{2}|go\.[a-z]{2}|com|org|net|gov|edu|io|co|ai|ph|sg|my|id|th|vn|uk|de|fr|jp|br|au|ca|in|nl|es|it|kr))\b",
                f"{victim} {desc}", re.I,
            )
            dom = dom_m.group(1) if dom_m else ""
            cc = _infer_cc(f"{victim} {desc}", dom)
            is_gov = bool(GOV_KEYWORDS_RE.search(f"{victim} {desc} {dom}"))
            cat = "GOV / CRITICAL INFRA" if is_gov else "RANSOMWARE GROUPS"
            lat, lon, cname = COUNTRY_COORDS.get(cc, (0.0, 0.0, cc))
            _add_inc({
                "timestamp": str(r.get("discovered") or now_utc)[:19],
                "severity": "CRITICAL",
                "category": cat,
                "attack_type": "RANSOMWARE",
                "is_gov": is_gov,
                "attacker": f"Group: {group.upper()}",
                "attacker_ip": "",
                "group": group,
                "country": cc,
                "country_name": cname,
                "target": victim[:96],
                "target_domain": dom,
                "method": "Double-Extortion Ransomware / Data Leak",
                "isp": "Tor Leak Site / Darknet Syndicate",
                "infra_badge": "[TOR/DARKNET] Ransomware Syndicate",
                "asn": "Ransomware Group",
                "lat": lat, "lon": lon,
                "details": desc or f"Live disclosed ransomware claim by {group.upper()} targeting {victim}.",
                "source": "CIRCL RansomLook (LIVE)",
            })
            rl_count += 1
    feed_status["RansomLook"] = rl_count

    # 2. OpenPhish Real-Time Active Phishing / Scammer / Fraudster Websites (with Live IP/ISP/Proxy!)
    ph_count = 0
    for u, host in phish_entries:
        ip = phish_ip_map.get(host, "")
        g = geo_map.get(ip, {}) if ip else {}
        cc_inferred = _infer_cc(u, host)
        cc = cc_inferred if cc_inferred != "GLOBAL" else str(g.get("countryCode") or "GLOBAL").upper()
        if cc not in COUNTRY_COORDS:
            cc = "GLOBAL"
        is_gov_phish = bool(GOV_KEYWORDS_RE.search(u))
        cat = "GOV / CRITICAL INFRA" if is_gov_phish else "PHISHING / SCAM SITES"
        lat = float(g.get("lat") or COUNTRY_COORDS.get(cc, (0.0, 0.0))[0])
        lon = float(g.get("lon") or COUNTRY_COORDS.get(cc, (0.0, 0.0))[1])
        cname = str(g.get("country") or COUNTRY_COORDS.get(cc, (0, 0, cc))[2])
        isp_s = str(g.get("isp") or "Active Phishing Host")
        org_s = str(g.get("org") or "")
        badge = _classify_infra_badge(ip, isp_s, org_s, bool(g.get("proxy")), bool(g.get("hosting")), bool(g.get("mobile")))
        attacker_lbl = f"{host} ({ip})" if ip else host
        _add_inc({
            "timestamp": now_utc[:19],
            "severity": "CRITICAL" if is_gov_phish else "HIGH",
            "category": cat,
            "attack_type": "PHISHING / SCAM",
            "is_gov": is_gov_phish,
            "attacker": attacker_lbl,
            "attacker_ip": ip,
            "group": "Phishing / Fraud Syndicate",
            "country": cc,
            "country_name": cname,
            "target": u[:96],
            "target_domain": host,
            "method": "Live Phishing / Credential & Banking Scam Portal",
            "isp": isp_s,
            "infra_badge": badge,
            "asn": str(g.get("as") or "Phishing Infrastructure"),
            "lat": lat, "lon": lon,
            "city": str(g.get("city") or ""),
            "proxy_hosting": f"Proxy/VPN={g.get('proxy', False)} | Hosting/DC={g.get('hosting', False)} | Mobile={g.get('mobile', False)}",
            "details": f"Verified active phishing/scam URL from OpenPhish real-time feed: {u} | Resolved IP: {ip or 'Pending'} | ISP: {isp_s}",
            "source": "OpenPhish Live Feed (LIVE)",
        })
        ph_count += 1
    feed_status["OpenPhish"] = ph_count

    # 3. Abuse.ch Feodo Tracker + SSLBL Live Botnet C2 Infrastructure
    c2_count = 0
    for f in feodo_list:
        ip = str(f.get("ip_address"))
        g = geo_map.get(ip, {})
        cc = str(g.get("countryCode") or f.get("country") or "GLOBAL").upper()
        isp_s = str(g.get("isp") or f.get("as_name") or "Unknown ISP")
        org_s = str(g.get("org") or "")
        badge = _classify_infra_badge(ip, isp_s, org_s, bool(g.get("proxy")), bool(g.get("hosting")), bool(g.get("mobile")))
        _add_inc({
            "timestamp": str(f.get("last_online") or f.get("first_seen") or now_utc)[:19],
            "severity": "CRITICAL",
            "category": "BOTNET C2 (FEODO/SSLBL)",
            "attack_type": "BOTNET C2",
            "is_gov": False,
            "attacker": ip,
            "attacker_ip": ip,
            "group": str(f.get("malware") or "Botnet C2"),
            "country": cc,
            "country_name": str(g.get("country") or COUNTRY_COORDS.get(cc, (0, 0, cc))[2]),
            "target": f"Port {f.get('port', 443)} / Global Infected Hosts & Banks",
            "target_domain": str(f.get("hostname") or ""),
            "method": f"Active Botnet C2 ({f.get('malware', 'Malware')} :{f.get('port', '?')})",
            "isp": isp_s,
            "infra_badge": badge,
            "asn": str(g.get("as") or f.get("as_number") or "N/A"),
            "lat": float(g.get("lat") or 0.0), "lon": float(g.get("lon") or 0.0),
            "city": str(g.get("city") or ""),
            "proxy_hosting": f"Proxy/VPN={g.get('proxy', False)} | Hosting/DC={g.get('hosting', False)} | Mobile={g.get('mobile', False)}",
            "details": f"Active Feodo Tracker Botnet C2 | Malware: {f.get('malware')} | Status: {f.get('status')} | Hostname: {f.get('hostname') or 'None'} | First Seen: {f.get('first_seen')}",
            "source": "Abuse.ch Feodo Tracker (LIVE)",
        })
        c2_count += 1
    for ip in sslbl_ips:
        g = geo_map.get(ip, {})
        cc = str(g.get("countryCode") or "GLOBAL").upper()
        isp_s = str(g.get("isp") or "Unknown ISP")
        badge = _classify_infra_badge(ip, isp_s, str(g.get("org") or ""), bool(g.get("proxy")), bool(g.get("hosting")), bool(g.get("mobile")))
        _add_inc({
            "timestamp": now_utc[:19],
            "severity": "CRITICAL",
            "category": "BOTNET C2 (FEODO/SSLBL)",
            "attack_type": "BOTNET C2",
            "is_gov": False,
            "attacker": ip,
            "attacker_ip": ip,
            "group": "Malicious SSL Botnet C2",
            "country": cc,
            "country_name": str(g.get("country") or COUNTRY_COORDS.get(cc, (0, 0, cc))[2]),
            "target": "Encrypted Botnet Command & Exfiltration Channels",
            "target_domain": "",
            "method": "Malicious TLS Certificate Botnet C2 Server",
            "isp": isp_s,
            "infra_badge": badge,
            "asn": str(g.get("as") or "N/A"),
            "lat": float(g.get("lat") or 0.0), "lon": float(g.get("lon") or 0.0),
            "city": str(g.get("city") or ""),
            "proxy_hosting": f"Proxy/VPN={g.get('proxy', False)} | Hosting/DC={g.get('hosting', False)} | Mobile={g.get('mobile', False)}",
            "details": f"Verified active SSLBL malicious botnet C2 IP. City: {g.get('city', 'N/A')} | Org: {g.get('org', 'N/A')}",
            "source": "Abuse.ch SSLBL C2 (LIVE)",
        })
        c2_count += 1
    feed_status["Botnet C2"] = c2_count

    # 4. EmergingThreats Compromised Nodes, CINS Army, & Blocklist.de (Web, DDoS Bots, Strong Repeat, SSH)
    net_count = 0
    for cat_name, atk_type, method_lbl, sev, src_lbl, ip_arr in [
        ("DDOS / COMPROMISED", "DDOS / BOTNET", "High-Volume Repeat Attacker / DDoS & Exploit Flood", "CRITICAL", "Blocklist.de StrongIPs (LIVE)", strong_ips),
        ("DDOS / COMPROMISED", "DDOS / BOTNET", "Active Botnet / Compromised Proxy / DDoS Node", "HIGH", "Blocklist.de Bots (LIVE)", bots_ips),
        ("DDOS / COMPROMISED", "COMPROMISED NODE", "Compromised Host / Botnet Relay / Attack Proxy", "HIGH", "EmergingThreats Compromised (LIVE)", et_ips),
        ("DDOS / COMPROMISED", "INTRUSION / SCAN", "CINS Army Active Network Intrusion & Exploit Host", "HIGH", "CINS Army BadGuys (LIVE)", cins_ips),
        ("WEB / APACHE EXPLOITS", "WEB EXPLOIT", "Web Server Exploit (SQLi / RFI / Defacement / Webshell Probe)", "HIGH", "Blocklist.de Apache (LIVE)", apache_ips),
        ("SSH / BRUTE-FORCE", "BRUTE-FORCE", "SSH Credential Stuffing & Linux Server Takeover", "MEDIUM", "Blocklist.de SSH (LIVE)", ssh_ips),
    ]:
        for ip in ip_arr:
            g = geo_map.get(ip, {})
            cc = str(g.get("countryCode") or "GLOBAL").upper()
            isp_s = str(g.get("isp") or "Unknown ISP")
            org_s = str(g.get("org") or "Active Attacker Host")
            badge = _classify_infra_badge(ip, isp_s, org_s, bool(g.get("proxy")), bool(g.get("hosting")), bool(g.get("mobile")))
            _add_inc({
                "timestamp": now_utc[:19],
                "severity": sev,
                "category": cat_name,
                "attack_type": atk_type,
                "is_gov": False,
                "attacker": ip,
                "attacker_ip": ip,
                "group": org_s[:48],
                "country": cc,
                "country_name": str(g.get("country") or COUNTRY_COORDS.get(cc, (0, 0, cc))[2]),
                "target": "Global Websites, Databases, Servers & Data Centers",
                "target_domain": "",
                "method": method_lbl,
                "isp": isp_s,
                "infra_badge": badge,
                "asn": str(g.get("as") or "N/A"),
                "lat": float(g.get("lat") or 0.0), "lon": float(g.get("lon") or 0.0),
                "city": str(g.get("city") or ""),
                "proxy_hosting": f"Proxy/VPN={g.get('proxy', False)} | Hosting/DC={g.get('hosting', False)} | Mobile={g.get('mobile', False)}",
                "details": f"Live sensor telemetry from {src_lbl}. City: {g.get('city', 'N/A')} | Region: {g.get('regionName', 'N/A')} | ISP: {isp_s} | Org: {org_s} | Proxy={g.get('proxy', False)} Hosting={g.get('hosting', False)}",
                "source": src_lbl,
            })
            net_count += 1
    feed_status["Net Sensors"] = net_count

    # 5. CISA Known Exploited Vulnerabilities (Actively Exploited in the Wild — Gov & Enterprise)
    kev_count = 0
    if isinstance(kev_raw, dict) and isinstance(kev_raw.get("vulnerabilities"), list):
        vulns = sorted(kev_raw["vulnerabilities"], key=lambda v: str(v.get("dateAdded") or ""), reverse=True)[:22]
        for v in vulns:
            cve = str(v.get("cveID") or "")
            rw = str(v.get("knownRansomwareCampaignUse") or "Unknown")
            prod = f"{v.get('vendorProject', '')} {v.get('product', '')}".strip()
            _add_inc({
                "timestamp": str(v.get("dateAdded") or now_utc)[:19],
                "severity": "CRITICAL" if rw == "Known" else "HIGH",
                "category": "CISA EXPLOITED CVEs",
                "attack_type": "EXPLOIT / CVE",
                "is_gov": True,
                "attacker": f"Active Exploitation ({cve})",
                "attacker_ip": "",
                "group": f"Ransomware Use: {rw}",
                "country": "US",
                "country_name": "United States / Global Gov",
                "target": prod,
                "target_domain": "",
                "method": f"{cve} — {str(v.get('vulnerabilityName') or '')[:64]}",
                "isp": "CISA Federal KEV Catalog",
                "infra_badge": f"[CVE-EXPLOIT] {cve}",
                "asn": cve,
                "cve_id": cve,
                "lat": 38.9, "lon": -77.0,
                "details": f"{v.get('shortDescription', '')}\nRequired Action: {v.get('requiredAction', '')}\nFederal Due Date: {v.get('dueDate', '')}",
                "source": "CISA KEV Catalog (LIVE)",
            })
            kev_count += 1
    feed_status["CISA KEV"] = kev_count

    # 6. DeFiLlama Real Disclosed Crypto / Web3 Heists
    hack_count = 0
    if isinstance(hacks_raw, list):
        sorted_h = sorted(hacks_raw, key=lambda h: int(h.get("date") or 0), reverse=True)[:12]
        for h in sorted_h:
            ts_int = int(h.get("date") or 0)
            ts_str = datetime.datetime.fromtimestamp(ts_int, tz=datetime.timezone.utc).strftime("%Y-%m-%d UTC") if ts_int > 0 else now_utc[:19]
            amt = float(h.get("amount") or 0)
            chains = ", ".join(h.get("chain") or []) or "Multi-Chain"
            _add_inc({
                "timestamp": ts_str,
                "severity": "CRITICAL" if amt >= 5_000_000 else "HIGH",
                "category": "CRYPTO / DEFI HEISTS",
                "attack_type": "CRYPTO HEIST",
                "is_gov": False,
                "attacker": str(h.get("classification") or "Threat Actor"),
                "attacker_ip": "",
                "group": str(h.get("technique") or "Exploit"),
                "country": "GLOBAL",
                "country_name": "Global Web3",
                "target": str(h.get("name") or "Protocol"),
                "target_domain": "",
                "method": f"{h.get('technique', 'Exploit')} (${amt:,.0f} USD)",
                "isp": chains,
                "infra_badge": f"[WEB3] {chains}",
                "asn": "Blockchain",
                "lat": 0.0, "lon": 0.0,
                "details": f"Target: {h.get('name')} | Stolen: ${amt:,.0f} | Technique: {h.get('technique')} | Classification: {h.get('classification')} | Ref: {h.get('source', '')}",
                "source": "DeFiLlama Hacks DB (LIVE)",
            })
            hack_count += 1
    feed_status["DeFi Heists"] = hack_count

    # 7. Real-Time Cyber Warfare, Government Advisories & Threat News RSS (CLEANLY DECODED!)
    news_items: list[dict] = []
    cisa_adv_count = 0
    for src_lbl, xml_txt, max_n in [
        ("CISA Gov Advisory", cisa_adv_xml, 10),
        ("The Hacker News", thn_xml, 12),
        ("BleepingComputer", bc_xml, 12),
        ("DarkReading", dr_xml, 10),
    ]:
        if not xml_txt:
            continue
        try:
            items_parsed = []
            try:
                root = ET.fromstring(xml_txt.encode("utf-8", "ignore"))
                for item in root.findall(".//item")[:max_n]:
                    items_parsed.append((
                        _clean_html_text(item.findtext("title") or "", 140),
                        (item.findtext("link") or "").strip(),
                        (item.findtext("pubDate") or "").strip()[:26],
                        _clean_html_text(item.findtext("description") or "", 280),
                    ))
            except Exception:
                for m in re.finditer(r"<item\b[^>]*>(.*?)</item>", xml_txt[:220000], re.S | re.I):
                    blk = m.group(1)
                    t_m = re.search(r"<title[^>]*>(?:<!\[CDATA\[)?(.*?)(?:\]\]>)?</title>", blk, re.S | re.I)
                    l_m = re.search(r"<link[^>]*>(.*?)</link>", blk, re.S | re.I)
                    p_m = re.search(r"<pubDate[^>]*>(.*?)</pubDate>", blk, re.S | re.I)
                    d_m = re.search(r"<description[^>]*>(?:<!\[CDATA\[)?(.*?)(?:\]\]>)?</description>", blk, re.S | re.I)
                    t_s = _clean_html_text(t_m.group(1), 140) if t_m else ""
                    if t_s:
                        items_parsed.append((
                            t_s,
                            (l_m.group(1).strip() if l_m else ""),
                            (p_m.group(1).strip()[:26] if p_m else ""),
                            _clean_html_text(d_m.group(1) if d_m else "", 280),
                        ))
                    if len(items_parsed) >= max_n:
                        break
            for title, link, pub, desc in items_parsed[:max_n]:
                if not title:
                    continue
                news_items.append({"source": src_lbl, "title": title, "link": link, "pubDate": pub, "summary": desc})
                # Promote Government / National Cyber Warfare reports from ALL trusted news/CERT feeds into Gov Incidents!
                is_gov_news = (src_lbl == "CISA Gov Advisory") or bool(GOV_KEYWORDS_RE.search(f"{title} {desc}"))
                if is_gov_news:
                    cc_n = _infer_cc(f"{title} {desc}", "")
                    if src_lbl == "CISA Gov Advisory" and cc_n == "GLOBAL":
                        cc_n = "US"
                    lat_n, lon_n, cname_n = COUNTRY_COORDS.get(cc_n, (0.0, 0.0, cc_n))
                    low_nd = f"{title} {desc}".lower()
                    atk_t = (
                        "RANSOMWARE" if "ransom" in low_nd else
                        "DEFACEMENT / HACKTIVISM" if ("defac" in low_nd or "hacktiv" in low_nd) else
                        "DDOS / OUTAGE" if "ddos" in low_nd else
                        "PHISHING / SCAM" if "phish" in low_nd else
                        "EXPLOIT / CVE" if ("cve-" in low_nd or "zero-day" in low_nd or "vulnerab" in low_nd) else
                        "APT / GOV ADVISORY"
                    )
                    _add_inc({
                        "timestamp": pub[:19] if pub else now_utc[:19],
                        "severity": "CRITICAL" if any(k in low_nd for k in ("zero-day", "ransomware", "breach", "defac", "ddos", "critical", "actively exploited")) else "HIGH",
                        "category": "CISA GOV ADVISORIES" if src_lbl == "CISA Gov Advisory" else "GOV / CRITICAL INFRA",
                        "attack_type": atk_t,
                        "is_gov": True,
                        "attacker": "APT / Cyber Warfare Actor" if src_lbl != "CISA Gov Advisory" else "CISA Threat Advisory",
                        "attacker_ip": "",
                        "group": src_lbl,
                        "country": cc_n,
                        "country_name": cname_n,
                        "target": title[:96],
                        "target_domain": "cisa.gov" if src_lbl == "CISA Gov Advisory" else "",
                        "method": f"{atk_t} — {src_lbl}",
                        "isp": src_lbl,
                        "infra_badge": f"[GOV-INTEL] {src_lbl}",
                        "asn": atk_t,
                        "lat": lat_n, "lon": lon_n,
                        "details": f"{title}\n{desc}\nSource URL: {link}",
                        "source": f"{src_lbl} (LIVE)",
                    })
                    if src_lbl == "CISA Gov Advisory":
                        cisa_adv_count += 1
        except Exception:
            pass
    feed_status["CISA Gov"] = cisa_adv_count
    feed_status["News"] = len(news_items)

    return {
        "updated_utc": now_utc,
        "incidents": incidents,
        "news": news_items,
        "feed_status": feed_status,
        "gov_hits": gov_hits,
    }


def _extract_rdap_abuse(rdap_dict: dict) -> str:
    emails: list[str] = []

    def _walk(obj):
        if isinstance(obj, dict):
            for v in obj.values():
                _walk(v)
        elif isinstance(obj, list):
            for v in obj:
                _walk(v)
        elif isinstance(obj, str) and "@" in obj and "." in obj and len(obj) < 100:
            m = re.search(r"[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}", obj)
            if m and m.group(0).lower() not in emails:
                emails.append(m.group(0).lower())

    _walk(rdap_dict)
    prioritized = [e for e in emails if any(k in e for k in ("abuse", "security", "cert", "noc", "legal", "lawenforcement"))]
    return ", ".join((prioritized or emails)[:5]) or "Query RIR WHOIS / APNIC / ARIN / RIPE"


def run_deep_passive_investigation(inc: dict) -> dict:
    """
    100% REAL, ZERO-CONTACT LAWFUL PASSIVE OSINT, ANTI-EVASION & TARGET/VULN ENGINE:
      - Dual GeoIP / ISP / ASN / Proxy / VPN / Hosting / Mobile Residential Classification (ipwho.is + ip-api)
      - Reverse PTR DNS Lookup & Forensic Attribution Meaning
      - Tor Exit / Guard Relay Check (onionoo.torproject.org)
      - Shodan InternetDB Open Ports, Exposed Services (Web/DB/SSH/RDP/SMB), CPEs & Exact CVEs
      - RIR RDAP IP & Domain Registrar + Abuse Contact Email Extraction (rdap.org)
      - CIRCL RansomLook Live Threat-Group Profile
      - Behind-Cloudflare / CDN Passive Origin IP Hunter:
          • DNS A, AAAA, MX, TXT (extracts SPF ip4:... origin blocks!), NS, DMARC
          • 12 Common Unproxied Subdomains DNS Check (direct, origin, mail, webmail, cpanel, ftp, vpn, dev, staging, api, admin, db)
          • crt.sh Certificate Transparency SAN Discovery
      - Target Infrastructure, TLS Certificate & HTTP Security Header Vulnerability Audit
    """
    ip = str(inc.get("attacker_ip") or "").strip()
    dom = str(inc.get("target_domain") or "").strip().lower()
    grp = str(inc.get("group") or "").strip()
    if not dom and inc.get("target"):
        m_d = re.search(r"\b([a-z0-9][a-z0-9-]{1,50}\.(?:gov\.[a-z]{2}|go\.[a-z]{2}|com|org|net|gov|edu|io|co|ph|sg|my|id|th|vn|uk|de|fr|jp|au|in|kr))\b", str(inc.get("target")), re.I)
        if m_d:
            dom = m_d.group(1).lower()
    if not ip and dom:
        try:
            ip = socket.gethostbyname(dom)
        except Exception:
            ip = ""

    purpose, surface, mitre = _classify_motive_and_surface(
        inc.get("category", ""), grp, inc.get("method", ""), inc.get("details", "")
    )

    report: dict = {
        "investigated_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC"),
        "incident": inc,
        "resolved_ip": ip,
        "target_domain": dom,
        "geo": {},
        "ipapi": {},
        "ptr": "No Reverse PTR Record (Disposable VPS / Botnet / Proxy / Unassigned rDNS)",
        "shodan": {},
        "tor_exit": False,
        "rdap_summary": "",
        "domain_rdap": "",
        "abuse_contacts": "Query RIR WHOIS / APNIC / ARIN / RIPE",
        "group_intel": {},
        "dns_records": {},
        "spf_origin_ips": [],
        "unproxied_subdomains": [],
        "crt_subdomains": [],
        "http_headers": {},
        "missing_sec_headers": [],
        "tls_cert": {},
        "cdn_waf_detected": "None / Direct Origin Exposed",
        "evasion_profile": "",
        "exposed_services": [],
        "motive": inc.get("motive") or purpose,
        "target_surface": inc.get("target_surface") or surface,
        "mitre": inc.get("mitre") or mitre,
    }

    def _job_geo():
        return _fetch_json(f"https://ipwho.is/{urllib.parse.quote(ip)}", 6.5, 0) if ip else {}

    def _job_ipapi():
        if not ip:
            return {}
        return _fetch_json(
            f"http://ip-api.com/json/{urllib.parse.quote(ip)}?fields=status,country,countryCode,regionName,city,zip,lat,lon,timezone,isp,org,as,asname,reverse,mobile,proxy,hosting",
            6.0, 0,
        ) or {}

    def _job_ptr():
        if not ip:
            return ""
        try:
            return socket.gethostbyaddr(ip)[0]
        except Exception:
            return ""

    def _job_shodan():
        return _fetch_json(f"https://internetdb.shodan.io/{urllib.parse.quote(ip)}", 6.0, 0) if ip else {}

    def _job_tor():
        if not ip:
            return False
        d = _fetch_json(f"https://onionoo.torproject.org/summary?search={urllib.parse.quote(ip)}", 6.0, 0)
        return bool(d and (d.get("relays") or d.get("bridges")))

    def _job_rdap():
        if not ip:
            return "", "N/A"
        d = _fetch_json(f"https://rdap.org/ip/{urllib.parse.quote(ip)}", 6.5, 0)
        if not isinstance(d, dict):
            return "", "Query RIR WHOIS"
        summ = f"Handle: {d.get('handle', 'N/A')} | Name: {d.get('name', 'N/A')} | Range: {d.get('startAddress', '')} - {d.get('endAddress', '')} | Country: {d.get('country', 'N/A')}"
        return summ, _extract_rdap_abuse(d)

    def _job_dom_rdap():
        if not dom:
            return "", ""
        parts = dom.split(".")
        base = ".".join(parts[-3:]) if (len(parts) >= 3 and parts[-2] in ("gov", "go", "co", "com", "org", "edu", "ac")) else ".".join(parts[-2:])
        d = _fetch_json(f"https://rdap.org/domain/{urllib.parse.quote(base)}", 6.0, 0)
        if not isinstance(d, dict):
            return "", ""
        ev_str = ", ".join(f"{e.get('eventAction')}={str(e.get('eventDate',''))[:10]}" for e in (d.get("events") or [])[:4] if isinstance(e, dict))
        return f"Domain: {d.get('ldhName', base)} | Status: {', '.join((d.get('status') or [])[:3])} | Events: {ev_str}", _extract_rdap_abuse(d)

    def _job_group():
        if not grp or any(x in grp.lower() for x in ("unknown", "active", "botnet", "ransomware use", "phishing", "cisa", "monitor", "hacker news", "bleeping", "darkreading")):
            return {}
        slug = re.sub(r"[^a-z0-9._-]", "", grp.lower())
        if not slug:
            return {}
        d = _fetch_json(f"https://www.ransomlook.io/api/group/{urllib.parse.quote(slug)}", 6.5, 0)
        return d if isinstance(d, dict) else {}

    def _job_dns_and_origin_hunt():
        if not dom:
            return {}, [], []
        rec: dict[str, list[str]] = {}
        spf_ips: list[str] = []
        for rtype in ("A", "AAAA", "MX", "TXT", "NS"):
            d = _fetch_json(f"https://dns.google/resolve?name={urllib.parse.quote(dom)}&type={rtype}", 5.0, 0)
            ans = [str(a.get("data", "")) for a in (d or {}).get("Answer", []) if isinstance(a, dict)]
            if ans:
                rec[rtype] = ans[:8]
                if rtype == "TXT":
                    for line in ans:
                        for m in re.findall(r"ip4:([0-9./]+)", line, re.I):
                            if m not in spf_ips:
                                spf_ips.append(m)
        # DMARC check
        dm = _fetch_json(f"https://dns.google/resolve?name={urllib.parse.quote('_dmarc.' + dom)}&type=TXT", 4.0, 0)
        dm_ans = [str(a.get("data", "")) for a in (dm or {}).get("Answer", []) if isinstance(a, dict)]
        if dm_ans:
            rec["DMARC"] = dm_ans[:3]

        # Passive DNS check of 12 common unproxied subdomains to spot behind-Cloudflare direct origin IPs!
        base_dom = re.sub(r"^www\.", "", dom)
        prefixes = ("direct", "origin", "mail", "webmail", "cpanel", "ftp", "vpn", "dev", "staging", "api", "admin", "db")
        unproxied: list[str] = []

        def _chk_sub(pfx: str):
            sub = f"{pfx}.{base_dom}"
            d = _fetch_json(f"https://dns.google/resolve?name={urllib.parse.quote(sub)}&type=A", 3.5, 0)
            for a in (d or {}).get("Answer", []):
                val = str(a.get("data", "")).strip()
                if _is_ipv4(val):
                    tag = "CF-PROXIED" if _is_cloudflare_ip(val) else "DIRECT ORIGIN CANDIDATE"
                    return f"{sub} -> {val} [{tag}]"
            return ""

        with concurrent.futures.ThreadPoolExecutor(max_workers=8) as sub_ex:
            for hit in sub_ex.map(_chk_sub, prefixes):
                if hit:
                    unproxied.append(hit)
        return rec, spf_ips, unproxied

    def _job_crt():
        if not dom:
            return []
        base = re.sub(r"^www\.", "", dom)
        d = _fetch_json(f"https://crt.sh/?q=%25.{urllib.parse.quote(base)}&output=json", 7.0, 0)
        if not isinstance(d, list):
            return []
        subs = set()
        for row in d[:70]:
            for nm in str(row.get("name_value") or "").splitlines():
                nm = nm.strip().lower().lstrip("*.")
                if nm and base in nm:
                    subs.add(nm)
        return sorted(subs)[:24]

    def _job_http():
        if not dom:
            return {}
        try:
            req = urllib.request.Request(f"https://{dom}", method="HEAD", headers={"User-Agent": UA})
            ctx = ssl.create_default_context()
            with urllib.request.urlopen(req, timeout=5.5, context=ctx) as resp:
                return {k.lower(): v for k, v in resp.headers.items()}
        except urllib.error.HTTPError as e:
            return {k.lower(): v for k, v in (e.headers or {}).items()}
        except Exception:
            return {}

    def _job_tls():
        return _inspect_tls_cert(dom) if dom else {}

    with concurrent.futures.ThreadPoolExecutor(max_workers=12) as ex:
        fg = ex.submit(_job_geo)
        fia = ex.submit(_job_ipapi)
        fp = ex.submit(_job_ptr)
        fs = ex.submit(_job_shodan)
        ft = ex.submit(_job_tor)
        fr = ex.submit(_job_rdap)
        fdr = ex.submit(_job_dom_rdap)
        fgrp = ex.submit(_job_group)
        fd = ex.submit(_job_dns_and_origin_hunt)
        fc = ex.submit(_job_crt)
        fh = ex.submit(_job_http)
        ftls = ex.submit(_job_tls)

        report["geo"] = fg.result() or {}
        report["ipapi"] = fia.result() or {}
        ptr = fp.result() or str(report["ipapi"].get("reverse") or "")
        if ptr:
            report["ptr"] = ptr
        report["shodan"] = fs.result() or {}
        report["tor_exit"] = bool(ft.result())
        rdap_s, abuse_e = fr.result()
        dom_rdap_s, dom_abuse_e = fdr.result()
        report["rdap_summary"] = rdap_s or "RIR IP RDAP unavailable"
        report["domain_rdap"] = dom_rdap_s or "Domain RDAP unavailable"
        combined_abuse = ", ".join(dict.fromkeys([x.strip() for x in f"{abuse_e}, {dom_abuse_e}".split(",") if "@" in x]))
        report["abuse_contacts"] = combined_abuse or abuse_e
        report["group_intel"] = fgrp.result() or {}
        dns_r, spf_ips, unproxied = fd.result()
        report["dns_records"] = dns_r
        report["spf_origin_ips"] = spf_ips
        report["unproxied_subdomains"] = unproxied
        report["crt_subdomains"] = fc.result() or []
        hdrs = fh.result() or {}
        report["http_headers"] = {
            k: hdrs[k]
            for k in (
                "server", "cf-ray", "x-powered-by", "x-generator", "via",
                "strict-transport-security", "content-security-policy",
                "x-frame-options", "x-content-type-options", "referrer-policy", "permissions-policy",
            )
            if k in hdrs
        }
        if hdrs:
            for k, lbl in (
                ("strict-transport-security", "HSTS (Downgrade / MITM Risk)"),
                ("content-security-policy", "CSP (XSS / Script Injection Risk)"),
                ("x-frame-options", "X-Frame-Options (Clickjacking Risk)"),
                ("x-content-type-options", "X-Content-Type-Options (MIME Sniffing)"),
                ("referrer-policy", "Referrer-Policy"),
                ("permissions-policy", "Permissions-Policy"),
            ):
                if k not in hdrs:
                    report["missing_sec_headers"].append(lbl)
        report["tls_cert"] = ftls.result() or {}

    # Evasion / Cloaking / Proxy / VPN / Cloudflare / Residential Proxy Classification
    srv = str(report["http_headers"].get("server") or "").lower()
    conn = report["geo"].get("connection") or {}
    ia = report["ipapi"] or {}
    org_isp = f"{conn.get('org', '')} {conn.get('isp', '')} {ia.get('isp', '')} {ia.get('org', '')}".lower()
    is_cf = _is_cloudflare_ip(ip) or "cloudflare" in srv or "cf-ray" in report["http_headers"] or "cloudflare" in org_isp
    is_proxy = bool(ia.get("proxy"))
    is_hosting = bool(ia.get("hosting")) or any(k in org_isp for k in VPN_DC_KEYWORDS)
    is_mobile = bool(ia.get("mobile"))

    if is_cf:
        report["cdn_waf_detected"] = "CLOUDFLARE EDGE PROXY / WAF DETECTED — Inspect Passive SPF IP4 & Direct Subdomain Origin Leads Below + Submit Law Enforcement Preservation to lawenforcement@cloudflare.com"
    elif "akamai" in srv or "akamai" in org_isp:
        report["cdn_waf_detected"] = "Akamai Edge CDN / WAF Proxy"
    elif "fastly" in srv or "fastly" in org_isp:
        report["cdn_waf_detected"] = "Fastly CDN Proxy"
    elif "cloudfront" in srv or "amazon" in org_isp:
        report["cdn_waf_detected"] = "AWS CloudFront / Amazon Data Center"
    elif any(k in srv or k in org_isp for k in ("imperva", "incapsula", "sucuri", "ddos-guard")):
        report["cdn_waf_detected"] = "Commercial Anti-DDoS / Reverse Proxy WAF"

    evasion_flags = []
    if report["tor_exit"]:
        evasion_flags.append("ACTIVE TOR EXIT/GUARD RELAY (Onionoo Confirmed)")
    if is_cf:
        evasion_flags.append("CLOUDFLARE REVERSE PROXY / CDN MASKING")
    if is_proxy:
        evasion_flags.append("VPN / ANONYMIZING PROXY / EXIT NODE FLAGGED")
    if is_hosting and not is_cf:
        evasion_flags.append("DATACENTER / BULLETPROOF VPS / CLOUD TUNNEL INFRASTRUCTURE")
    if is_mobile:
        evasion_flags.append("MOBILE CARRIER IP (Possible Residential / 4G-5G Proxy Exit or Compromised Device)")
    if not evasion_flags and ip:
        evasion_flags.append("DIRECT RESIDENTIAL / COMMERCIAL ISP ALLOCATION (Possible Direct Attacker or Compromised Router/Residential Proxy)")
    if "No Reverse PTR" in report["ptr"] and ip:
        evasion_flags.append("NO REVERSE PTR RECORD (Typical of Unmanaged VPS / Disposable Attack Host / Botnet)")
    report["evasion_profile"] = "  |  ".join(evasion_flags) or "Domain / CVE Advisory (No Single Source IP)"

    # Map Shodan open ports into readable Website / Database / Server / Edge vulnerability surfaces
    ports = (report["shodan"] or {}).get("ports") or []
    for p in ports:
        if p in PORT_SERVICE_MAP:
            svc, desc = PORT_SERVICE_MAP[p]
            report["exposed_services"].append(f"Port {p} ({svc}) -> {desc}")
        else:
            report["exposed_services"].append(f"Port {p} (Custom / Unclassified Service)")

    return report


def format_attacker_tab_text(rep: dict) -> str:
    inc = rep.get("incident") or {}
    geo = rep.get("geo") or {}
    conn = geo.get("connection") or {}
    ia = rep.get("ipapi") or {}
    sh = rep.get("shodan") or {}
    gi = rep.get("group_intel") or {}
    lat = geo.get("latitude", ia.get("lat", inc.get("lat", 0.0)))
    lon = geo.get("longitude", ia.get("lon", inc.get("lon", 0.0)))
    isp_v = conn.get("isp") or ia.get("isp") or inc.get("isp") or "N/A"
    org_v = conn.get("org") or ia.get("org") or "N/A"
    asn_v = f"AS{conn['asn']}" if conn.get("asn") else (ia.get("as") or inc.get("asn") or "N/A")
    city_v = geo.get("city") or ia.get("city") or inc.get("city") or "N/A"
    reg_v = geo.get("region") or ia.get("regionName") or ""
    ctry_v = geo.get("country") or ia.get("country") or inc.get("country_name") or "N/A"
    cc_v = geo.get("country_code") or ia.get("countryCode") or inc.get("country") or "N/A"
    tz_v = (geo.get("timezone") or {}).get("id") or ia.get("timezone") or "N/A"

    lines = [
        "========================================================================",
        f"  GOD'S EYE // ATTACKER IDENTITY, EVASION & BEHIND-PROXY UNMASKING",
        f"  CyberDeckOS v{APP_VERSION}  •  WhiteHatDev | FuturisticSoftwares  •  {rep.get('investigated_utc')}",
        "========================================================================",
        "[1] ATTACKER / THREAT ACTOR IDENTIFICATION & PURPOSE",
        f"  Attacker / Actor : {inc.get('attacker', 'N/A')}  |  Group: {inc.get('group', 'N/A')}",
        f"  Threat Category  : {inc.get('category', 'N/A')}  ({inc.get('severity', 'HIGH')})",
        f"  Attack Purpose   : {rep.get('motive')}",
        f"  MITRE ATT&CK TTP : {rep.get('mitre')}",
        f"  Attack Vector    : {inc.get('method', 'N/A')}",
        f"  Source Telemetry : {inc.get('source', 'Live CTI')}  @  {inc.get('timestamp', 'N/A')}",
        "",
        "[2] NETWORK ORIGIN, ISP, GEO-LOCATION & GPS TELEMETRY",
        f"  Resolved IPv4    : {rep.get('resolved_ip') or 'No single attacker IP disclosed in advisory'}",
        f"  Reverse PTR rDNS : {rep.get('ptr')}",
        f"  Geo Location     : {city_v}{', ' + reg_v if reg_v else ''}, {ctry_v} ({cc_v})",
        f"  GPS / Timezone   : LAT {lat}  |  LON {lon}  |  TZ: {tz_v}",
        f"  ISP / Carrier    : {isp_v}",
        f"  Organization     : {org_v}",
        f"  ASN Allocation   : {asn_v}",
        f"  RIR IP RDAP      : {rep.get('rdap_summary')}",
        f"  Domain RDAP      : {rep.get('domain_rdap')}",
        f"  Abuse / NOC Desk : {rep.get('abuse_contacts')}",
        "",
        "[3] ANTI-EVASION CLASSIFICATION (VPN / PROXY / RESIDENTIAL / CLOUDFLARE / TOR)",
        f"  Evasion Verdict  : {rep.get('evasion_profile')}",
        f"  Tor Relay Check  : {'YES — CONFIRMED TOR EXIT/GUARD NODE' if rep.get('tor_exit') else 'NO (Not a Tor Relay)'}",
        f"  VPN / Proxy Flag : {ia.get('proxy', 'Unknown')}  |  Datacenter/VPS: {ia.get('hosting', 'Unknown')}  |  Mobile/Res: {ia.get('mobile', 'Unknown')}",
        f"  CDN / WAF Layer  : {rep.get('cdn_waf_detected')}",
        "",
        "[4] BEHIND-CLOUDFLARE / BEHIND-CDN PASSIVE ORIGIN IP LEADS (ZERO-CONTACT DNS + CT LOGS)",
        f"  SPF Leaked IP4s  : {', '.join(rep.get('spf_origin_ips') or []) or 'None found in TXT/SPF records'}",
        "  Unproxied Subdomains Checked (direct/origin/mail/cpanel/ftp/vpn/dev/api/db):",
    ]
    unp = rep.get("unproxied_subdomains") or []
    if unp:
        for row in unp:
            lines.append(f"    • {row}")
    else:
        lines.append("    • No unproxied origin A-records exposed on common subdomains")
    subs = rep.get("crt_subdomains") or []
    lines.append(f"  crt.sh CT SANs   : {', '.join(subs[:14]) if subs else 'None discovered'}")

    if gi:
        lines += [
            "",
            "[5] CIRCL RANSOMLOOK LIVE THREAT-ACTOR SYNDICATE DOSSIER",
            f"  Group Profile    : {str(gi.get('meta') or 'Active Ransomware/Extortion Group')[:360]}",
            f"  Tracked Nodes    : {len(gi.get('locations') or [])} tracked darknet leak/negotiation endpoints",
        ]

    lines += [
        "",
        "[6] ATTACKER INFRASTRUCTURE SHODAN PASSIVE PROFILE",
        f"  Hostnames        : {', '.join(sh.get('hostnames') or []) or 'None'}",
        f"  Shodan Tags      : {', '.join(sh.get('tags') or []) or 'None'}",
        f"  Exposed Ports    : {', '.join(str(p) for p in (sh.get('ports') or [])) or 'None indexed'}",
        f"  Host CVEs        : {', '.join((sh.get('vulns') or [])[:12]) or 'None indexed'}",
        "",
        "[7] LAWFUL UNMASKING TRUTH & NEXT STEP FOR AUTHORIZED POLICE / CERT",
        "  • Passive origin leads above (SPF ip4, unproxied subdomains, MX, crt.sh, RDAP) expose",
        "    leaked backend servers legally with ZERO unauthorized access.",
        "  • Where an attacker uses encrypted commercial VPNs, residential proxies, or properly",
        "    isolated Cloudflare edges, subscriber KYC / real source IP logs MUST be obtained",
        "    lawfully via the Tab 4 'POLICE / CERT REPORT' preservation & subpoena packet sent to:",
        f"    -> Provider Abuse Desk: {rep.get('abuse_contacts')}",
        "    -> Philippine Law Enforcement: PNP-ACG (acg@pnp.gov.ph) | NBI-CCD (ccd@nbi.gov.ph) | DICT-CERT (cert-ph@dict.gov.ph)",
        "========================================================================",
    ]
    return "\n".join(lines)


def format_target_vuln_tab_text(rep: dict) -> str:
    inc = rep.get("incident") or {}
    sh = rep.get("shodan") or {}
    hdrs = rep.get("http_headers") or {}
    tls = rep.get("tls_cert") or {}
    dns = rep.get("dns_records") or {}
    missing = rep.get("missing_sec_headers") or []
    svcs = rep.get("exposed_services") or []
    vulns = sh.get("vulns") or []
    cpes = sh.get("cpes") or []
    cve_inc = inc.get("cve_id") or ""

    lines = [
        "========================================================================",
        f"  GOD'S EYE // TARGET INFRASTRUCTURE & VULNERABILITY SURFACE AUDIT",
        f"  CyberDeckOS v{APP_VERSION}  •  Strictly Passive Read-Only Forensic Inspection",
        "========================================================================",
        "[1] TARGET IDENTIFICATION & TARGETED ASSET LAYER",
        f"  Target / Victim  : {inc.get('target', 'N/A')}",
        f"  Target Domain    : {rep.get('target_domain') or 'N/A'}",
        f"  Resolved TargetIP: {rep.get('resolved_ip') or 'N/A'}",
        f"  Country / Sector : {inc.get('country_name', 'N/A')} ({inc.get('country', 'N/A')})  |  Gov/Critical: {'YES' if inc.get('is_gov') else 'NO'}",
        f"  Targeted Surface : {rep.get('target_surface')}",
        f"  Attack Focus     : {inc.get('method', 'N/A')}",
        "",
        "[2] VULNERABILITIES BEING TARGETED / EXPOSED (WEBSITES • DATABASES • SERVERS)",
    ]
    if cve_inc:
        lines.append(f"  Primary Active CVE : {cve_inc} (CISA Confirmed Actively Exploited in the Wild!)")
    if vulns:
        lines.append(f"  Passive Shodan CVEs ({len(vulns)} indexed on {rep.get('resolved_ip')}):")
        lines.append("    " + ", ".join(vulns[:24]))
    else:
        lines.append("  Passive Shodan CVEs : None indexed on resolved IP (or behind CDN/WAF edge)")
    if cpes:
        lines.append(f"  Detected Stack CPEs : {', '.join(cpes[:10])}")
    lines.append("")
    lines.append("  Exposed Ports & Target Layer Breakdown (Web / Database / Server / Admin):")
    if svcs:
        for s in svcs[:18]:
            lines.append(f"    • {s}")
    else:
        lines.append("    • No open service ports indexed in passive Shodan InternetDB")

    lines += [
        "",
        "[3] WEB SERVER, WAF/CDN & HTTP SECURITY HEADER POSTURE",
        f"  WAF / CDN Shield : {rep.get('cdn_waf_detected')}",
        f"  Web Server Stack : Server={hdrs.get('server', 'Hidden/None')}  |  X-Powered-By={hdrs.get('x-powered-by', 'Hidden/None')}  |  CF-Ray={hdrs.get('cf-ray', 'None')}",
        f"  Missing Hardening: {', '.join(missing) if missing else ('All 6 core security headers present!' if hdrs else 'No HTTP HEAD headers returned')}",
        "",
        "[4] TLS / SSL CERTIFICATE INTEGRITY",
    ]
    if tls.get("verified"):
        lines += [
            f"  TLS Status       : VALID ({tls.get('tls_version')})  |  Days Until Expiry: {tls.get('days_left')}",
            f"  Subject CN       : {tls.get('common_name')}  |  Issuer CA: {tls.get('issuer')}",
            f"  Expires UTC      : {tls.get('expires')}  |  SAN Domains: {tls.get('san_count')}",
        ]
    elif tls.get("error"):
        lines.append(f"  TLS Status       : WARNING — {tls.get('error')}")
    else:
        lines.append("  TLS Status       : No HTTPS certificate inspected (IP-only or unreachable port 443)")

    lines += [
        "",
        "[5] DNS / EMAIL AUTHENTICATION & ANTI-SPOOFING POSTURE (A / MX / TXT / DMARC)",
        f"  DNS Records      : {json.dumps(dns) if dns else 'None queried'}",
        "",
        "[6] FULL INCIDENT TELEMETRY & RECOMMENDED DEFENSIVE MITIGATION",
        f"  Raw Incident Note: {inc.get('details', '')}",
        "  Immediate Defense: Block verified malicious C2/scanner IP on perimeter firewall, patch",
        "                     any listed CVEs, restrict DB/RDP/SSH ports (3306/5432/1433/3389/22)",
        "                     off public internet, enforce HSTS + CSP + WAF rate-limiting.",
        "========================================================================",
    ]
    return "\n".join(lines)


def format_investigation_text(rep: dict) -> str:
    return format_attacker_tab_text(rep) + "\n\n" + format_target_vuln_tab_text(rep)


def format_police_preservation_letter(rep: dict) -> str:
    inc = rep.get("incident") or {}
    geo = rep.get("geo") or {}
    conn = geo.get("connection") or {}
    ia = rep.get("ipapi") or {}
    hdrs = rep.get("http_headers") or {}
    sh = rep.get("shodan") or {}
    ts_now = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC")
    body = f"""========================================================================
  FORMAL CYBER INCIDENT, ATTRIBUTION & EVIDENCE PRESERVATION REFERRAL
  Generated by CyberDeckOS v{APP_VERSION} — WhiteHatDev | FuturisticSoftwares
  Report UTC Timestamp : {ts_now}
========================================================================

TO:
  • Philippine National Police — Anti-Cybercrime Group (PNP-ACG) : acg@pnp.gov.ph
  • National Bureau of Investigation — Cybercrime Division (NBI-CCD) : ccd@nbi.gov.ph
  • DICT Cybersecurity Bureau / NCERT-PH (CERT-PH) : cert-ph@dict.gov.ph
  • ASEAN Regional CERT Coordination : SingCERT / MyCERT / BSSN-ID / ThaiCERT / VNCERT
  • Upstream Hosting / VPN / Proxy / ISP Abuse Desk : {rep.get('abuse_contacts')}
  • Cloudflare Law Enforcement (if CF-proxied) : lawenforcement@cloudflare.com

SUBJECT:
  URGENT DATA PRESERVATION & SUBSCRIBER ATTRIBUTION — {inc.get('category', 'CYBER INCIDENT')}
  Indicator: {rep.get('resolved_ip') or rep.get('target_domain') or inc.get('attacker')}

1. INCIDENT SUMMARY, ATTACKER MOTIVE & TARGETED VULNERABILITIES
   - Incident Timestamp   : {inc.get('timestamp', ts_now)}
   - Feed / Evidence Src  : {inc.get('source', 'Real-Time Public CTI / Gov Monitor')}
   - Severity / Category  : {inc.get('severity', 'HIGH')}  //  {inc.get('category', 'N/A')}
   - Target / Victim      : {inc.get('target', 'N/A')} {('(' + rep['target_domain'] + ')') if rep.get('target_domain') else ''}
   - Targeted Surface     : {rep.get('target_surface')}
   - Attack Vector / TTP  : {inc.get('method', 'N/A')}  ({rep.get('mitre')})
   - Suspected Attacker   : {inc.get('attacker', 'N/A')} ({inc.get('group', 'N/A')})
   - Assessed Purpose     : {rep.get('motive', 'N/A')}

2. OBSERVED ATTACKER / INFRASTRUCTURE INDICATORS & EVASION ANALYSIS
   - Observed Public IP   : {rep.get('resolved_ip') or 'N/A'}
   - Reverse PTR (rDNS)   : {rep.get('ptr')}
   - ASN / ISP / Org      : AS{conn.get('asn', '')} | {conn.get('isp', ia.get('isp', inc.get('isp', 'N/A')))} | {conn.get('org', ia.get('org', 'N/A'))}
   - Geo / GPS Estimate   : {geo.get('city', ia.get('city', 'N/A'))}, {geo.get('country', ia.get('country', inc.get('country_name', 'N/A')))} (LAT {geo.get('latitude', ia.get('lat', inc.get('lat', 0.0)))}, LON {geo.get('longitude', ia.get('lon', inc.get('lon', 0.0)))})
   - Evasion / Cloaking   : {rep.get('evasion_profile')}
   - Tor Exit Node        : {'YES' if rep.get('tor_exit') else 'NO'}
   - CDN / WAF Layer      : {rep.get('cdn_waf_detected')}
   - CF-Ray / Server Hdr  : {hdrs.get('cf-ray', 'N/A')} / {hdrs.get('server', 'N/A')}
   - RIR IP RDAP          : {rep.get('rdap_summary')}
   - Domain RDAP          : {rep.get('domain_rdap')}

3. PASSIVE BEHIND-CLOUDFLARE ORIGIN LEADS & TARGET VULNERABILITY EVIDENCE
   - SPF Leaked IPv4s     : {', '.join(rep.get('spf_origin_ips') or []) or 'None'}
   - Subdomain IP Leads   : {', '.join((rep.get('unproxied_subdomains') or [])[:8]) or 'None'}
   - crt.sh SAN Domains   : {', '.join((rep.get('crt_subdomains') or [])[:10]) or 'None'}
   - Shodan Ports / CVEs  : Ports={sh.get('ports', [])} | CVEs={sh.get('vulns', [])[:10]}
   - Missing Sec Headers  : {', '.join(rep.get('missing_sec_headers') or []) or 'None / N/A'}

4. REQUESTED LAWFUL PRESERVATION & REAL IDENTITY SUBPOENA
   Pursuant to Republic Act No. 10175 (Philippine Cybercrime Prevention Act of 2012)
   and international MLAT / Budapest Convention channels, we request immediate
   preservation of subscriber KYC, billing details, real origin server IPs, proxy
   forwarding logs, and connection timestamps (+/- 24h around UTC timestamp above)
   pending formal court warrant / subpoena issued by authorized law enforcement.

5. RAW INCIDENT NOTES
   {inc.get('details', '')}
========================================================================
"""
    digest = hashlib.sha256(body.encode("utf-8")).hexdigest()
    return body + f"SHA-256 CHAIN-OF-CUSTODY SEAL: {digest}\n"


def launch_gui():
    from PyQt6.QtCore import QPointF, QRectF, QSize, Qt, QThread, QTimer, pyqtSignal
    from PyQt6.QtGui import QColor, QFont, QIcon, QPainter, QPen, QPixmap, QPolygonF
    from PyQt6.QtWidgets import (
        QApplication, QComboBox, QDialog, QHBoxLayout, QHeaderView, QLabel,
        QLineEdit, QListWidget, QListWidgetItem, QMainWindow, QMessageBox,
        QPushButton, QScrollArea, QSplitter, QTabWidget, QTableWidget,
        QTableWidgetItem, QTextEdit, QVBoxLayout, QWidget,
    )

    # =========================================================================
    # CRISP BUILT-IN VECTOR FLAG ICON RENDERER (60+ COUNTRIES — ZERO BROKEN EMOJI!)
    # =========================================================================
    _flag_cache: dict[str, QIcon] = {}

    def get_flag_icon(cc: str) -> QIcon:
        code = str(cc or "GLOBAL").upper().strip()
        if code in _flag_cache:
            return _flag_cache[code]
        w, h = 24, 16
        pm = QPixmap(w, h)
        pm.fill(QColor("#0a1926"))
        p = QPainter(pm)
        p.setRenderHint(QPainter.RenderHint.Antialiasing)

        def hstripes(colors):
            sh = h / len(colors)
            for i, c in enumerate(colors):
                p.fillRect(QRectF(0, i * sh, w, sh + 0.5), QColor(c))

        def vstripes(colors):
            sw = w / len(colors)
            for i, c in enumerate(colors):
                p.fillRect(QRectF(i * sw, 0, sw + 0.5, h), QColor(c))

        def cross(bg, fg, offset_x=0.5, border=None):
            p.fillRect(0, 0, w, h, QColor(bg))
            cx = w * offset_x
            cy = h * 0.5
            if border:
                p.fillRect(QRectF(cx - 3.0, 0, 6.0, h), QColor(border))
                p.fillRect(QRectF(0, cy - 3.0, w, 6.0), QColor(border))
            p.fillRect(QRectF(cx - 1.8, 0, 3.6, h), QColor(fg))
            p.fillRect(QRectF(0, cy - 1.8, w, 3.6), QColor(fg))

        if code == "PH":
            p.fillRect(0, 0, w, h // 2, QColor("#0038A8"))
            p.fillRect(0, h // 2, w, h - h // 2, QColor("#CE1126"))
            tri = QPolygonF([QPointF(0, 0), QPointF(w * 0.46, h * 0.5), QPointF(0, h)])
            p.setBrush(QColor("#FFFFFF"))
            p.setPen(Qt.PenStyle.NoPen)
            p.drawPolygon(tri)
            p.setBrush(QColor("#FCD116"))
            p.drawEllipse(QRectF(2.5, h * 0.5 - 2.3, 4.6, 4.6))
        elif code == "SG":
            hstripes(["#EF3340", "#FFFFFF"])
            p.setBrush(QColor("#FFFFFF"))
            p.setPen(Qt.PenStyle.NoPen)
            p.drawEllipse(QRectF(2.5, 1.5, 4.8, 4.8))
            p.setBrush(QColor("#EF3340"))
            p.drawEllipse(QRectF(4.0, 1.5, 4.5, 4.8))
        elif code == "MY":
            hstripes(["#CC0001", "#FFFFFF", "#CC0001", "#FFFFFF", "#CC0001", "#FFFFFF", "#CC0001"])
            p.fillRect(0, 0, int(w * 0.5), int(h * 0.56), QColor("#010066"))
            p.setBrush(QColor("#FFCC00"))
            p.setPen(Qt.PenStyle.NoPen)
            p.drawEllipse(QRectF(2.5, 1.8, 5.2, 5.2))
            p.setBrush(QColor("#010066"))
            p.drawEllipse(QRectF(4.1, 1.8, 4.6, 5.2))
        elif code == "ID":
            hstripes(["#CE1126", "#FFFFFF"])
        elif code == "TH":
            p.fillRect(0, 0, w, h, QColor("#A51931"))
            p.fillRect(QRectF(0, h * 0.17, w, h * 0.66), QColor("#F4F5F8"))
            p.fillRect(QRectF(0, h * 0.33, w, h * 0.34), QColor("#2D2A4A"))
        elif code == "VN":
            p.fillRect(0, 0, w, h, QColor("#DA251D"))
            p.setBrush(QColor("#FFFF00"))
            p.setPen(Qt.PenStyle.NoPen)
            p.drawEllipse(QRectF(w * 0.5 - 3.2, h * 0.5 - 3.2, 6.4, 6.4))
        elif code == "BN":
            p.fillRect(0, 0, w, h, QColor("#F7E017"))
            p.setPen(QPen(QColor("#FFFFFF"), 3.2))
            p.drawLine(0, 2, w, h - 4)
            p.setPen(QPen(QColor("#111111"), 2.4))
            p.drawLine(0, 5, w, h - 1)
            p.setBrush(QColor("#CF1126"))
            p.setPen(Qt.PenStyle.NoPen)
            p.drawEllipse(QRectF(w * 0.5 - 2.4, h * 0.5 - 2.4, 4.8, 4.8))
        elif code == "KH":
            p.fillRect(0, 0, w, h, QColor("#032EA1"))
            p.fillRect(QRectF(0, h * 0.25, w, h * 0.50), QColor("#E00025"))
            p.fillRect(QRectF(w * 0.36, h * 0.34, w * 0.28, h * 0.32), QColor("#FFFFFF"))
        elif code == "LA":
            p.fillRect(0, 0, w, h, QColor("#CE1126"))
            p.fillRect(QRectF(0, h * 0.25, w, h * 0.50), QColor("#002868"))
            p.setBrush(QColor("#FFFFFF"))
            p.setPen(Qt.PenStyle.NoPen)
            p.drawEllipse(QRectF(w * 0.5 - 2.8, h * 0.5 - 2.8, 5.6, 5.6))
        elif code == "MM":
            hstripes(["#FECB00", "#34B233", "#EA2839"])
            p.setBrush(QColor("#FFFFFF"))
            p.setPen(Qt.PenStyle.NoPen)
            p.drawEllipse(QRectF(w * 0.5 - 2.5, h * 0.5 - 2.5, 5.0, 5.0))
        elif code == "TL":
            p.fillRect(0, 0, w, h, QColor("#DC241F"))
            p.setPen(Qt.PenStyle.NoPen)
            p.setBrush(QColor("#FFC726"))
            p.drawPolygon(QPolygonF([QPointF(0, 0), QPointF(w * 0.52, h * 0.5), QPointF(0, h)]))
            p.setBrush(QColor("#000000"))
            p.drawPolygon(QPolygonF([QPointF(0, 0), QPointF(w * 0.35, h * 0.5), QPointF(0, h)]))
            p.setBrush(QColor("#FFFFFF"))
            p.drawEllipse(QRectF(2.0, h * 0.5 - 1.8, 3.6, 3.6))
        elif code == "US":
            hstripes(["#B22234", "#FFFFFF", "#B22234", "#FFFFFF", "#B22234", "#FFFFFF", "#B22234"])
            p.fillRect(0, 0, int(w * 0.45), int(h * 0.56), QColor("#3C3B6E"))
        elif code == "GB":
            p.fillRect(0, 0, w, h, QColor("#012169"))
            p.setPen(QPen(QColor("#FFFFFF"), 2.8))
            p.drawLine(0, 0, w, h)
            p.drawLine(w, 0, 0, h)
            p.setPen(QPen(QColor("#C8102E"), 1.3))
            p.drawLine(0, 0, w, h)
            p.drawLine(w, 0, 0, h)
            p.fillRect(QRectF(w * 0.5 - 2.4, 0, 4.8, h), QColor("#FFFFFF"))
            p.fillRect(QRectF(0, h * 0.5 - 2.4, w, 4.8), QColor("#FFFFFF"))
            p.fillRect(QRectF(w * 0.5 - 1.4, 0, 2.8, h), QColor("#C8102E"))
            p.fillRect(QRectF(0, h * 0.5 - 1.4, w, 2.8), QColor("#C8102E"))
        elif code == "DE":
            hstripes(["#111111", "#DD0000", "#FFCE00"])
        elif code == "FR":
            vstripes(["#0055A4", "#FFFFFF", "#EF4135"])
        elif code == "NL":
            hstripes(["#AE1C28", "#FFFFFF", "#21468B"])
        elif code == "RU":
            hstripes(["#FFFFFF", "#0039A6", "#D52B1E"])
        elif code == "CN":
            p.fillRect(0, 0, w, h, QColor("#DE2910"))
            p.setBrush(QColor("#FFDE00"))
            p.setPen(Qt.PenStyle.NoPen)
            p.drawEllipse(QRectF(3.0, 2.5, 4.6, 4.6))
        elif code == "JP":
            p.fillRect(0, 0, w, h, QColor("#FFFFFF"))
            p.setBrush(QColor("#BC002D"))
            p.setPen(Qt.PenStyle.NoPen)
            p.drawEllipse(QRectF(w * 0.5 - 4.0, h * 0.5 - 4.0, 8.0, 8.0))
        elif code == "KR":
            p.fillRect(0, 0, w, h, QColor("#FFFFFF"))
            p.setPen(Qt.PenStyle.NoPen)
            p.setBrush(QColor("#CD2E3A"))
            p.drawPie(QRectF(w * 0.5 - 3.8, h * 0.5 - 3.8, 7.6, 7.6), 0, 180 * 16)
            p.setBrush(QColor("#0047A0"))
            p.drawPie(QRectF(w * 0.5 - 3.8, h * 0.5 - 3.8, 7.6, 7.6), 180 * 16, 180 * 16)
        elif code == "AU" or code == "NZ":
            p.fillRect(0, 0, w, h, QColor("#00008B"))
            p.fillRect(0, 0, int(w * 0.48), int(h * 0.52), QColor("#012169"))
            p.fillRect(QRectF(w * 0.20, 0, 2.0, h * 0.52), QColor("#C8102E"))
            p.fillRect(QRectF(0, h * 0.22, w * 0.48, 2.0), QColor("#C8102E"))
            p.setBrush(QColor("#FFFFFF" if code == "AU" else "#EF3340"))
            p.setPen(Qt.PenStyle.NoPen)
            for sx, sy in ((17, 4), (19, 8), (16, 12), (14, 7)):
                p.drawEllipse(QRectF(sx, sy, 2.0, 2.0))
        elif code == "CA":
            p.fillRect(0, 0, w, h, QColor("#FFFFFF"))
            p.fillRect(0, 0, 6, h, QColor("#FF0000"))
            p.fillRect(w - 6, 0, 6, h, QColor("#FF0000"))
            p.setBrush(QColor("#FF0000"))
            p.setPen(Qt.PenStyle.NoPen)
            p.drawEllipse(QRectF(w * 0.5 - 2.6, h * 0.5 - 2.6, 5.2, 5.2))
        elif code == "BR":
            p.fillRect(0, 0, w, h, QColor("#009B3A"))
            p.setPen(Qt.PenStyle.NoPen)
            p.setBrush(QColor("#FEDF00"))
            p.drawPolygon(QPolygonF([QPointF(w * 0.5, 2), QPointF(w - 2, h * 0.5), QPointF(w * 0.5, h - 2), QPointF(2, h * 0.5)]))
            p.setBrush(QColor("#002776"))
            p.drawEllipse(QRectF(w * 0.5 - 3.0, h * 0.5 - 3.0, 6.0, 6.0))
        elif code == "IN":
            hstripes(["#FF9933", "#FFFFFF", "#138808"])
            p.setBrush(QColor("#000080"))
            p.setPen(Qt.PenStyle.NoPen)
            p.drawEllipse(QRectF(w * 0.5 - 2.0, h * 0.5 - 2.0, 4.0, 4.0))
        elif code == "UA":
            hstripes(["#0057B7", "#FFD700"])
        elif code == "PL":
            hstripes(["#FFFFFF", "#DC143C"])
        elif code == "IT":
            vstripes(["#009246", "#FFFFFF", "#CE2B37"])
        elif code == "ES":
            p.fillRect(0, 0, w, h, QColor("#AA151B"))
            p.fillRect(QRectF(0, h * 0.25, w, h * 0.50), QColor("#F1BF00"))
        elif code == "SE":
            cross("#006AA7", "#FECC00", 0.35)
        elif code == "NO":
            cross("#BA0C2F", "#00205B", 0.35, "#FFFFFF")
        elif code == "FI":
            cross("#FFFFFF", "#003580", 0.35)
        elif code == "DK":
            cross("#C8102E", "#FFFFFF", 0.35)
        elif code == "CH":
            p.fillRect(0, 0, w, h, QColor("#D52B1E"))
            p.fillRect(QRectF(w * 0.5 - 1.5, 3, 3.0, h - 6), QColor("#FFFFFF"))
            p.fillRect(QRectF(w * 0.5 - 4.5, h * 0.5 - 1.5, 9.0, 3.0), QColor("#FFFFFF"))
        elif code == "HK":
            p.fillRect(0, 0, w, h, QColor("#DE2910"))
            p.setBrush(QColor("#FFFFFF"))
            p.setPen(Qt.PenStyle.NoPen)
            p.drawEllipse(QRectF(w * 0.5 - 3.2, h * 0.5 - 3.2, 6.4, 6.4))
        elif code == "TW":
            p.fillRect(0, 0, w, h, QColor("#FE0000"))
            p.fillRect(0, 0, int(w * 0.5), int(h * 0.52), QColor("#000095"))
            p.setBrush(QColor("#FFFFFF"))
            p.setPen(Qt.PenStyle.NoPen)
            p.drawEllipse(QRectF(3.5, 1.8, 4.4, 4.4))
        elif code == "MX":
            vstripes(["#006847", "#FFFFFF", "#CE1126"])
        elif code == "ZA":
            hstripes(["#E03C31", "#007749", "#001489"])
            p.setPen(Qt.PenStyle.NoPen)
            p.setBrush(QColor("#000000"))
            p.drawPolygon(QPolygonF([QPointF(0, 2), QPointF(w * 0.38, h * 0.5), QPointF(0, h - 2)]))
        elif code == "IL":
            p.fillRect(0, 0, w, h, QColor("#FFFFFF"))
            p.fillRect(0, 2, w, 2, QColor("#0038B8"))
            p.fillRect(0, h - 4, w, 2, QColor("#0038B8"))
            p.setPen(QPen(QColor("#0038B8"), 1.2))
            p.drawEllipse(QRectF(w * 0.5 - 2.3, h * 0.5 - 2.3, 4.6, 4.6))
        elif code == "TR":
            p.fillRect(0, 0, w, h, QColor("#E30A17"))
            p.setBrush(QColor("#FFFFFF"))
            p.setPen(Qt.PenStyle.NoPen)
            p.drawEllipse(QRectF(5, 4, 7.5, 7.5))
            p.setBrush(QColor("#E30A17"))
            p.drawEllipse(QRectF(7.2, 4.5, 6.5, 6.5))
        elif code == "RO":
            vstripes(["#002B7F", "#FCD116", "#CE1126"])
        elif code == "BG":
            hstripes(["#FFFFFF", "#00966E", "#D62612"])
        elif code == "CZ":
            hstripes(["#FFFFFF", "#D7141A"])
            p.setPen(Qt.PenStyle.NoPen)
            p.setBrush(QColor("#11457E"))
            p.drawPolygon(QPolygonF([QPointF(0, 0), QPointF(w * 0.45, h * 0.5), QPointF(0, h)]))
        elif code == "AE":
            hstripes(["#00732F", "#FFFFFF", "#000000"])
            p.fillRect(0, 0, 6, h, QColor("#FF0000"))
        elif code == "SA":
            p.fillRect(0, 0, w, h, QColor("#006C35"))
            p.fillRect(QRectF(4, h * 0.62, w - 8, 1.8), QColor("#FFFFFF"))
        elif code == "CO" or code == "EC":
            p.fillRect(QRectF(0, 0, w, h * 0.5), QColor("#FCD116"))
            p.fillRect(QRectF(0, h * 0.5, w, h * 0.25), QColor("#003893"))
            p.fillRect(QRectF(0, h * 0.75, w, h * 0.25), QColor("#CE1126"))
        elif code == "PK":
            p.fillRect(0, 0, w, h, QColor("#01411C"))
            p.fillRect(0, 0, 6, h, QColor("#FFFFFF"))
            p.setBrush(QColor("#FFFFFF"))
            p.setPen(Qt.PenStyle.NoPen)
            p.drawEllipse(QRectF(11, 4, 6.5, 6.5))
            p.setBrush(QColor("#01411C"))
            p.drawEllipse(QRectF(12.8, 3.6, 5.8, 5.8))
        elif code == "AR":
            hstripes(["#75AADB", "#FFFFFF", "#75AADB"])
            p.setBrush(QColor("#F6B40E"))
            p.setPen(Qt.PenStyle.NoPen)
            p.drawEllipse(QRectF(w * 0.5 - 1.8, h * 0.5 - 1.8, 3.6, 3.6))
        elif code == "BE":
            vstripes(["#111111", "#FDDA24", "#EF3340"])
        elif code == "AT":
            hstripes(["#ED2939", "#FFFFFF", "#ED2939"])
        elif code == "IE":
            vstripes(["#169B62", "#FFFFFF", "#FF883E"])
        elif code == "IR":
            hstripes(["#239F40", "#FFFFFF", "#DA0000"])
        elif code == "KP":
            p.fillRect(0, 0, w, h, QColor("#024FA2"))
            p.fillRect(QRectF(0, h * 0.22, w, h * 0.56), QColor("#ED1C27"))
            p.setBrush(QColor("#FFFFFF"))
            p.setPen(Qt.PenStyle.NoPen)
            p.drawEllipse(QRectF(4.5, h * 0.5 - 2.6, 5.2, 5.2))
        elif code == "PS":
            hstripes(["#000000", "#FFFFFF", "#007A3D"])
            p.setPen(Qt.PenStyle.NoPen)
            p.setBrush(QColor("#CE1126"))
            p.drawPolygon(QPolygonF([QPointF(0, 0), QPointF(w * 0.42, h * 0.5), QPointF(0, h)]))
        elif code == "PT":
            p.fillRect(0, 0, int(w * 0.4), h, QColor("#006600"))
            p.fillRect(int(w * 0.4), 0, w, h, QColor("#FF0000"))
        elif code == "GR":
            hstripes(["#0D5EAF", "#FFFFFF", "#0D5EAF", "#FFFFFF", "#0D5EAF"])
            p.fillRect(0, 0, 9, 9, QColor("#0D5EAF"))
            p.fillRect(QRectF(4, 0, 1.8, 9), QColor("#FFFFFF"))
            p.fillRect(QRectF(0, 3.6, 9, 1.8), QColor("#FFFFFF"))
        elif code == "HU":
            hstripes(["#CD2A3E", "#FFFFFF", "#436F4D"])
        elif code == "SK":
            hstripes(["#FFFFFF", "#0B4EA2", "#EE1C25"])
        elif code == "CL":
            hstripes(["#FFFFFF", "#D52B1E"])
            p.fillRect(0, 0, 8, h // 2, QColor("#0039A6"))
        elif code == "PE":
            vstripes(["#D91023", "#FFFFFF", "#D91023"])
        elif code == "NG":
            vstripes(["#008751", "#FFFFFF", "#008751"])
        elif code == "EG":
            hstripes(["#CE1126", "#FFFFFF", "#000000"])
        elif code == "KE":
            hstripes(["#000000", "#BB0000", "#006600"])
        elif code == "EU":
            p.fillRect(0, 0, w, h, QColor("#003399"))
            p.setPen(QPen(QColor("#FFCC00"), 1.3, Qt.PenStyle.DotLine))
            p.drawEllipse(QRectF(6, 2.5, 12, 11))
        elif code in ("GLOBAL", "ALL"):
            p.fillRect(0, 0, w, h, QColor("#072235"))
            p.setPen(QPen(QColor("#4ec2da"), 1.2))
            p.drawEllipse(QRectF(4.5, 1.5, 15, 13))
            p.drawLine(5, 8, 19, 8)
            p.drawEllipse(QRectF(9, 1.5, 6, 13))
        else:
            # Clean deterministic 2-tone mini badge for any other ISO-2 country code
            hv = int(hashlib.md5(code.encode()).hexdigest()[:6], 16)
            c1 = QColor.fromHsv((hv % 360), 175, 175)
            c2 = QColor.fromHsv(((hv // 7 + 140) % 360), 185, 120)
            p.fillRect(0, 0, w, h // 2, c1)
            p.fillRect(0, h // 2, w, h - h // 2, c2)
            p.setPen(QColor("#ffffff"))
            p.setFont(QFont("JetBrains Mono", 6, QFont.Weight.Bold))
            p.drawText(QRectF(0, 0, w, h), Qt.AlignmentFlag.AlignCenter, code[:2])

        p.setPen(QPen(QColor("#3c6e82"), 1))
        p.setBrush(Qt.BrushStyle.NoBrush)
        p.drawRect(0, 0, w - 1, h - 1)
        p.end()
        ico = QIcon(pm)
        _flag_cache[code] = ico
        return ico

    class FeedWorker(QThread):
        done = pyqtSignal(dict)
        def run(self):
            self.done.emit(fetch_real_time_incidents())

    class GovWorker(QThread):
        done = pyqtSignal(list)
        def __init__(self, extra: list | None = None):
            super().__init__()
            self.extra = extra or []
        def run(self):
            self.done.emit(fetch_gov_watchlist_status(self.extra))

    class InvWorker(QThread):
        done = pyqtSignal(dict)
        def __init__(self, inc: dict):
            super().__init__()
            self.inc = inc
        def run(self):
            self.done.emit(run_deep_passive_investigation(self.inc))

    class IncidentInvestigatorDialog(QDialog):
        def __init__(self, parent, inc: dict):
            super().__init__(parent)
            self.inc = inc
            self.report: dict | None = None
            cc = inc.get("country", "GLOBAL")
            self.setWindowIcon(get_flag_icon(cc))
            self.setWindowTitle(f"GOD'S EYE DEEP INVESTIGATOR // [{cc}] {inc.get('attacker', '')} -> {inc.get('target', '')}")
            self.resize(980, 680)
            self.setStyleSheet("""
                QDialog, QWidget { background: #030911; color: #dcf2f8; font-family: 'JetBrains Mono', monospace; font-size: 11px; }
                QTabWidget::pane { border: 1px solid #2b687e; background: #030b14; }
                QTabBar::tab { background: #071825; color: #9ecbd8; padding: 7px 14px; border: 1px solid #1e4d5e; margin-right: 3px; font-weight: bold; }
                QTabBar::tab:selected { background: #0d3247; color: #76e0c6; border-color: #4ec2da; }
                QTextEdit { background: #030b14; border: 1px solid #23576b; color: #dcf2f8; padding: 10px; line-height: 1.4; }
                QPushButton { background: #082030; border: 1px solid #4ec2da; color: #e2f6fb; padding: 6px 12px; font-weight: bold; border-radius: 3px; }
                QPushButton:hover { background: #124059; color: #ffffff; }
            """)
            lay = QVBoxLayout(self)
            lay.setSpacing(8)

            hdr_row = QHBoxLayout()
            flag_lbl = QLabel()
            flag_lbl.setPixmap(get_flag_icon(cc).pixmap(QSize(28, 19)))
            flag_lbl.setFixedWidth(34)
            self.hdr = QLabel(
                f"⚡ DEEP PASSIVE OSINT & ANTI-EVASION SCAN RUNNING :: [{cc} · {inc.get('country_name', cc)}]  "
                f"{inc.get('attacker')}  -->  {inc.get('target')}"
            )
            self.hdr.setWordWrap(True)
            self.hdr.setStyleSheet("padding: 8px 10px; background: #082130; border: 1px solid #4ec2da; color: #76e0c6; font-weight: bold;")
            hdr_row.addWidget(flag_lbl)
            hdr_row.addWidget(self.hdr, 1)
            lay.addLayout(hdr_row)

            self.inv_tabs = QTabWidget()
            self.txt_attacker = QTextEdit(); self.txt_attacker.setReadOnly(True)
            self.txt_target = QTextEdit(); self.txt_target.setReadOnly(True)
            self.txt_full = QTextEdit(); self.txt_full.setReadOnly(True)
            self.txt_police = QTextEdit(); self.txt_police.setReadOnly(True)
            loading_msg = (
                "Running 12-module live passive attribution & target vulnerability engine...\n"
                "  • Dual GeoIP / ISP / ASN / VPN / Proxy / Mobile-Residential classifier (ipwho.is + ip-api)\n"
                "  • Reverse PTR DNS + Tor Onionoo Exit Node verification\n"
                "  • Behind-Cloudflare Origin IP Hunter (DNS A/AAAA/MX/SPF ip4 + 12 unproxied subdomains + crt.sh SANs)\n"
                "  • Shodan InternetDB passive open ports, Web/DB/Server surfaces & exact CVEs\n"
                "  • Target TLS certificate + HTTP Security Headers audit + RIR IP & Domain RDAP Abuse Desks\n"
                "  • CIRCL RansomLook live threat-group dossier..."
            )
            for w in (self.txt_attacker, self.txt_target, self.txt_full, self.txt_police):
                w.setPlainText(loading_msg)
            self.inv_tabs.addTab(self.txt_attacker, "🕵 ATTACKER & UNMASK")
            self.inv_tabs.addTab(self.txt_target, "🎯 TARGET & VULNS")
            self.inv_tabs.addTab(self.txt_full, "📋 FULL DOSSIER")
            self.inv_tabs.addTab(self.txt_police, "⚖ POLICE / CERT REPORT")
            lay.addWidget(self.inv_tabs, 1)

            btns = QHBoxLayout()
            b_map = QPushButton("🗺 CYBERWORLD 3D MAP")
            b_map.clicked.connect(self.open_in_3d_map)
            b_exp = QPushButton("📄 EXPORT SHA-256 DOSSIER")
            b_exp.clicked.connect(self.export_dossier)
            b_le = QPushButton("⚖️ SAVE POLICE / CERT PRESERVATION REPORT")
            b_le.setStyleSheet("background:#112e23; border:1px solid #76e0c6; color:#76e0c6;")
            b_le.clicked.connect(self.export_police_report)
            b_cls = QPushButton("CLOSE")
            b_cls.clicked.connect(self.close)
            btns.addWidget(b_map)
            btns.addWidget(b_exp)
            btns.addWidget(b_le)
            btns.addStretch(1)
            btns.addWidget(b_cls)
            lay.addLayout(btns)

            self.worker = InvWorker(inc)
            self.worker.done.connect(self.on_done)
            self.worker.start()

        def on_done(self, rep: dict):
            self.report = rep
            self.hdr.setText(
                f"✓ SCAN COMPLETE :: IP={rep.get('resolved_ip') or 'N/A'}  |  "
                f"Evasion: {str(rep.get('evasion_profile', ''))[:78]}  |  Abuse: {rep.get('abuse_contacts')}"
            )
            self.txt_attacker.setPlainText(format_attacker_tab_text(rep))
            self.txt_target.setPlainText(format_target_vuln_tab_text(rep))
            self.txt_full.setPlainText(format_investigation_text(rep))
            self.txt_police.setPlainText(format_police_preservation_letter(rep))

        def open_in_3d_map(self):
            geo = (self.report or {}).get("geo") or {}
            ia = (self.report or {}).get("ipapi") or {}
            lat = geo.get("latitude", ia.get("lat", self.inc.get("lat", 0.0)))
            lon = geo.get("longitude", ia.get("lon", self.inc.get("lon", 0.0)))
            ip = (self.report or {}).get("resolved_ip") or self.inc.get("attacker_ip") or ""
            for cmd in (
                ["/usr/local/bin/cyberworld-3d", f"--lat={lat}", f"--lon={lon}", f"--ip={ip}"],
                ["/usr/local/bin/cyberbrowser", f"https://futuristicsoftwares.github.io/?world=1&lat={lat}&lon={lon}"],
            ):
                if os.path.exists(cmd[0]):
                    subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
                    return
            QMessageBox.information(self, "Coordinates Locked", f"Traced Coordinates: LAT {lat}, LON {lon}\nIP: {ip}\nOpen 03 CyberWorld 3D to fly directly to this location.")

        def export_dossier(self):
            if not self.report:
                return
            out_dir = Path.home() / "CyberDeck-Incidents"
            out_dir.mkdir(parents=True, exist_ok=True)
            txt = format_investigation_text(self.report)
            digest = hashlib.sha256(txt.encode("utf-8")).hexdigest()
            self.report["sha256_seal"] = digest
            ts_slug = datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%d_%H%M%S")
            md_p = out_dir / f"INCIDENT_{ts_slug}.txt"
            js_p = out_dir / f"INCIDENT_{ts_slug}.json"
            md_p.write_text(txt + f"\nSHA-256 SEAL: {digest}\n", encoding="utf-8")
            js_p.write_text(json.dumps(self.report, indent=2), encoding="utf-8")
            QMessageBox.information(self, "SHA-256 Dossier Exported", f"Saved tamper-proof forensic dossier:\n{md_p}\n{js_p}\nSHA-256: {digest[:24]}...")

        def export_police_report(self):
            if not self.report:
                return
            out_dir = Path.home() / "CyberDeck-Incidents"
            out_dir.mkdir(parents=True, exist_ok=True)
            letter = format_police_preservation_letter(self.report)
            ts_slug = datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%d_%H%M%S")
            p = out_dir / f"POLICE_CERT_PRESERVATION_{ts_slug}.txt"
            p.write_text(letter, encoding="utf-8")
            self.inv_tabs.setCurrentIndex(3)
            QMessageBox.information(self, "Police / CERT Report Saved", f"Saved formal Law-Enforcement Preservation Report:\n{p}\n\nReady for PNP-ACG, NBI-CCD, DICT-CERT, ASEAN CERTs & Provider Abuse Desks.")

    app = QApplication(sys.argv)
    app.setDesktopFileName("cyberdeck-live-attacks")
    for ic in ("/usr/share/pixmaps/cyberdeckos-logo.png", "/usr/share/icons/hicolor/scalable/apps/cyberdeckos-logo.svg"):
        if os.path.isfile(ic):
            app.setWindowIcon(QIcon(ic))
            break

    win = QMainWindow()
    win.setWindowIcon(app.windowIcon())
    win.setWindowTitle(f"36 Live Cyber Attacks & Incidents v{APP_VERSION} // Global & SEA Gov Cyber Warfare SOC — WhiteHatDev")
    win.resize(1340, 760)
    win.setMinimumSize(940, 560)
    win.setStyleSheet("""
        QMainWindow, QWidget { background: #02070d; color: #dcf2f8; font-family: 'JetBrains Mono', 'DejaVu Sans Mono', 'Consolas', monospace; font-size: 11px; }
        QTabWidget::pane { border: 1px solid #245c72; background: #020810; }
        QTabBar::tab { background: #061522; color: #9ecbd8; padding: 8px 15px; border: 1px solid #1d4e61; margin-right: 4px; font-weight: bold; }
        QTabBar::tab:selected { background: #0c2e42; color: #76e0c6; border-color: #4ec2da; }
        QListWidget, QTableWidget, QTextEdit { background: #030c15; alternate-background-color: #061422; border: 1px solid #22566b; color: #dcf2f8; gridline-color: #102e3d; }
        QListWidget::item { padding: 5px 6px; border-bottom: 1px solid #0b2230; }
        QListWidget::item:selected { background: #10405a; color: #ffffff; border-left: 3px solid #76e0c6; }
        QTableWidget::item { padding: 4px 6px; }
        QTableWidget::item:selected { background: #0f3b52; color: #ffffff; }
        QHeaderView::section { background: #082030; color: #5ce1f6; border: 1px solid #1c4e61; padding: 6px 6px; font-weight: bold; }
        QPushButton { background: #082030; border: 1px solid #3c9fb5; color: #dcf2f8; padding: 5px 10px; font-weight: bold; border-radius: 3px; }
        QPushButton:hover { background: #113e57; color: #ffffff; border-color: #76e0c6; }
        QPushButton[active="true"] { background: #10465c; border: 1px solid #76e0c6; color: #76e0c6; }
        QLineEdit, QComboBox { background: #04121d; border: 1px solid #296b82; color: #e2f6fb; padding: 5px 8px; border-radius: 3px; }
        QComboBox QAbstractItemView { background: #04121d; color: #e2f6fb; selection-background-color: #10405a; }
        QSplitter::handle { background: #163d4d; width: 4px; height: 4px; }
        QScrollArea { border: none; background: transparent; }
    """)

    tabs = QTabWidget()

    # =========================================================================
    # TAB 1: GLOBAL & SEA LIVE CYBER ATTACKS (COMFORTABLE SEPARATED SOC)
    # =========================================================================
    tab_soc = QWidget()
    soc_lay = QVBoxLayout(tab_soc)
    soc_lay.setContentsMargins(8, 8, 8, 8)
    soc_lay.setSpacing(6)

    # Row 1: Dedicated Slim Full-Width Live Status Banner
    status_lbl = QLabel("● SYNCING LIVE REAL-TIME GLOBAL & SEA CYBER WARFARE FEEDS...")
    status_lbl.setStyleSheet("padding: 5px 10px; background: #071e2b; border: 1px solid #3ea8bf; color: #76e0c6; font-weight: bold;")
    soc_lay.addWidget(status_lbl)

    # Row 2: Generous Search + Sort + Region & View Controls (Zero Cramping!)
    top_bar = QHBoxLayout()
    top_bar.setSpacing(6)
    search_in = QLineEdit()
    search_in.setPlaceholderText("Search live attacks by IP, ransomware group, country, .gov.ph, CVE, ISP, Cloudflare, VPN...")
    sort_box = QComboBox()
    sort_box.addItems([
        "Sort: Severity (Critical First)",
        "Sort: Category (Grouped)",
        "Sort: Country (SEA Priority)",
        "Sort: Latest UTC Time",
        "Sort: Attacker / IP",
    ])
    btn_ph = QPushButton(" PH")
    btn_ph.setIcon(get_flag_icon("PH"))
    btn_sea = QPushButton(" SE ASIA")
    btn_sea.setIcon(get_flag_icon("GLOBAL"))
    btn_gov = QPushButton("GOV")
    btn_all = QPushButton("ALL")
    btn_news_tog = QPushButton("◂ NEWS")
    btn_news_tog.setToolTip("Show or hide the Live Cyber Warfare & Gov News drawer on the right")
    btn_ref = QPushButton("↻ LIVE")
    top_bar.addWidget(search_in, 3)
    top_bar.addWidget(sort_box, 1)
    for b in (btn_ph, btn_sea, btn_gov, btn_all, btn_news_tog, btn_ref):
        top_bar.addWidget(b)
    soc_lay.addLayout(top_bar)

    # Row 2: Separated Category Filter Chip Ribbon (Easy 1-Click Visual Separation!)
    chip_scroll = QScrollArea()
    chip_scroll.setWidgetResizable(True)
    chip_scroll.setFixedHeight(36)
    chip_scroll.setVerticalScrollBarPolicy(Qt.ScrollBarPolicy.ScrollBarAlwaysOff)
    chip_scroll.setHorizontalScrollBarPolicy(Qt.ScrollBarPolicy.ScrollBarAsNeeded)
    chip_host = QWidget()
    chip_lay = QHBoxLayout(chip_host)
    chip_lay.setContentsMargins(0, 2, 0, 2)
    chip_lay.setSpacing(5)
    chip_scroll.setWidget(chip_host)
    soc_lay.addWidget(chip_scroll)

    # Main 3-Pane Horizontal Splitter (Countries w/ Flags | Separated Live Attacks Table + Preview | Collapsible News)
    split = QSplitter(Qt.Orientation.Horizontal)
    soc_lay.addWidget(split, 1)

    # Left Column: Countries with Crisp Drawn Flags + Categories Summary
    left_split = QSplitter(Qt.Orientation.Vertical)
    col_cc = QWidget()
    cc_lay = QVBoxLayout(col_cc)
    cc_lay.setContentsMargins(0, 0, 0, 0)
    cc_lay.setSpacing(3)
    lbl_cc = QLabel("COUNTRIES (LIVE FLAGS)")
    lbl_cc.setStyleSheet("color:#5ce1f6; font-weight:bold; padding:3px 4px; background:#071b27; border:1px solid #1b4b5e;")
    cc_lay.addWidget(lbl_cc)
    list_cc = QListWidget()
    list_cc.setIconSize(QSize(22, 15))
    cc_lay.addWidget(list_cc)
    left_split.addWidget(col_cc)

    col_cat = QWidget()
    cat_lay = QVBoxLayout(col_cat)
    cat_lay.setContentsMargins(0, 0, 0, 0)
    cat_lay.setSpacing(3)
    lbl_cat = QLabel("ATTACK CATEGORIES")
    lbl_cat.setStyleSheet("color:#5ce1f6; font-weight:bold; padding:3px 4px; background:#071b27; border:1px solid #1b4b5e;")
    cat_lay.addWidget(lbl_cat)
    list_cat = QListWidget()
    cat_lay.addWidget(list_cat)
    left_split.addWidget(col_cat)
    left_split.setSizes([380, 230])
    split.addWidget(left_split)

    # Center Column: Comfortable 10-Column Table + Instant Bottom Selection Detail Strip
    col_tbl = QWidget()
    tbl_lay = QVBoxLayout(col_tbl)
    tbl_lay.setContentsMargins(0, 0, 0, 0)
    tbl_lay.setSpacing(6)

    tbl = QTableWidget(0, 10)
    tbl.setHorizontalHeaderLabels([
        "UTC TIME", "SEV", "CATEGORY", "COUNTRY", "ATTACKER / IP / GROUP",
        "TARGET / DOMAIN", "ATTACK PURPOSE",
        "METHOD / VULN", "INFRA / VPN / PROXY", "SCAN",
    ])
    tbl.setAlternatingRowColors(True)
    tbl.verticalHeader().setDefaultSectionSize(30)
    tbl.verticalHeader().setVisible(False)
    tbl.setIconSize(QSize(22, 15))
    tbl.setWordWrap(False)
    tbl.setHorizontalScrollBarPolicy(Qt.ScrollBarPolicy.ScrollBarAsNeeded)
    tbl.horizontalHeader().setSectionResizeMode(QHeaderView.ResizeMode.Interactive)
    tbl.horizontalHeader().setStretchLastSection(False)
    col_widths = [104, 62, 134, 118, 144, 146, 140, 134, 134, 64]
    for ci, cw in enumerate(col_widths):
        tbl.setColumnWidth(ci, cw)
    tbl.setSelectionBehavior(QTableWidget.SelectionBehavior.SelectRows)
    tbl.setEditTriggers(QTableWidget.EditTrigger.NoEditTriggers)
    tbl_lay.addWidget(tbl, 1)

    # Instant Full-Detail Preview Strip at Bottom of Table (Zero Truncation!)
    preview_box = QWidget()
    preview_box.setStyleSheet("background: #061724; border: 1px solid #2b6e87; border-radius: 3px;")
    prev_lay = QHBoxLayout(preview_box)
    prev_lay.setContentsMargins(10, 6, 10, 6)
    prev_lay.setSpacing(10)
    prev_lbl = QLabel("Click any live cyber attack row above for instant full untruncated Attacker, Target, Purpose, Proxy/Cloudflare & Vulnerability intel — or click SCAN to launch GOD'S EYE.")
    prev_lbl.setWordWrap(True)
    prev_lbl.setStyleSheet("border: none; color: #bfe7f2;")
    btn_prev_scan = QPushButton("⚡ DEEP SCAN")
    btn_prev_scan.setFixedWidth(112)
    btn_prev_scan.setStyleSheet("background:#0d3448; border:1px solid #76e0c6; color:#76e0c6; padding:6px 8px;")
    prev_lay.addWidget(prev_lbl, 1)
    prev_lay.addWidget(btn_prev_scan)
    tbl_lay.addWidget(preview_box)
    split.addWidget(col_tbl)

    # Right Column: Cleanly Unescaped Cyber Warfare News Panel (Collapsible!)
    col_news = QWidget()
    news_lay = QVBoxLayout(col_news)
    news_lay.setContentsMargins(0, 0, 0, 0)
    news_lay.setSpacing(3)
    lbl_news = QLabel("LIVE CYBER WARFARE & GOV NEWS (CLEAN)")
    lbl_news.setStyleSheet("color:#5ce1f6; font-weight:bold; padding:3px 6px; background:#071b27; border:1px solid #1b4b5e;")
    news_lay.addWidget(lbl_news)
    news_view = QTextEdit()
    news_view.setReadOnly(True)
    news_lay.addWidget(news_view)
    col_news.setVisible(False)
    split.addWidget(col_news)
    split.setSizes([168, 1180, 250])

    tabs.addTab(tab_soc, "🌐 LIVE GLOBAL CYBER ATTACKS (SOC)")

    # =========================================================================
    # TAB 2: SE ASIA (ALL 11 ASEAN) & GLOBAL GOV CYBER ATTACKS + PORTAL MONITOR
    # =========================================================================
    tab_gov = QWidget()
    gov_lay = QVBoxLayout(tab_gov)
    gov_lay.setContentsMargins(8, 8, 8, 8)
    gov_lay.setSpacing(6)

    gov_status_lbl = QLabel("● SE ASIA (ALL 11 ASEAN + PH) & GLOBAL GOVERNMENT CYBER ATTACKS & PORTAL MONITOR")
    gov_status_lbl.setStyleSheet("padding: 5px 10px; background: #071e2b; border: 1px solid #3ea8bf; color: #76e0c6; font-weight: bold;")
    gov_lay.addWidget(gov_status_lbl)

    gov_bar = QHBoxLayout()
    gov_bar.setSpacing(6)
    gov_region_box = QComboBox()
    gov_region_box.addItems(["Region: ALL GOV", "Region: Philippines (PH)", "Region: SE Asia (ASEAN)", "Region: Global Allied"])
    gov_type_box = QComboBox()
    gov_type_box.addItems(["Attack Type: ALL", "RANSOMWARE", "DEFACEMENT / OUTAGE", "PHISHING / SCAM", "EXPLOIT / CVE", "APT / ADVISORY"])
    custom_gov_in = QLineEdit()
    custom_gov_in.setPlaceholderText("Add custom .gov.ph / ASEAN / gov URL to monitor (e.g. https://bir.gov.ph)")
    btn_add_gov = QPushButton("+ WATCH")
    btn_gov_ref = QPushButton("↻ SCAN GOV")
    gov_bar.addWidget(gov_region_box)
    gov_bar.addWidget(gov_type_box)
    gov_bar.addWidget(custom_gov_in, 2)
    gov_bar.addWidget(btn_add_gov)
    gov_bar.addWidget(btn_gov_ref)
    gov_lay.addLayout(gov_bar)

    gov_split = QSplitter(Qt.Orientation.Vertical)
    gov_lay.addWidget(gov_split, 1)

    # Top Half of Tab 2: ALL Real-Time Cyber Attacks Against Government Portals (ALL Attack Types!)
    gov_atk_wrap = QWidget()
    gov_atk_lay = QVBoxLayout(gov_atk_wrap)
    gov_atk_lay.setContentsMargins(0, 0, 0, 0)
    gov_atk_lay.setSpacing(3)
    gov_atk_hdr = QLabel("REAL-TIME GOVERNMENT CYBER ATTACKS (RANSOMWARE • DEFACEMENT • DDOS • PHISHING • EXPLOITS • APT)")
    gov_atk_hdr.setStyleSheet("color:#ff6ba9; font-weight:bold; padding:4px 8px; background:#190c18; border:1px solid #6b2948;")
    gov_atk_lay.addWidget(gov_atk_hdr)

    gov_atk_tbl = QTableWidget(0, 9)
    gov_atk_tbl.setHorizontalHeaderLabels([
        "UTC TIME", "SEV", "COUNTRY", "ATTACK TYPE", "ATTACKER / GROUP / IP",
        "GOVERNMENT TARGET", "PURPOSE & TARGETED VULN", "INFRA / PROXY / SOURCE", "SCAN",
    ])
    gov_atk_tbl.setAlternatingRowColors(True)
    gov_atk_tbl.verticalHeader().setDefaultSectionSize(29)
    gov_atk_tbl.verticalHeader().setVisible(False)
    gov_atk_tbl.setIconSize(QSize(22, 15))
    gov_atk_tbl.horizontalHeader().setSectionResizeMode(QHeaderView.ResizeMode.Interactive)
    gov_atk_tbl.horizontalHeader().setStretchLastSection(False)
    for ci, cw in enumerate([130, 72, 138, 140, 175, 220, 220, 170, 68]):
        gov_atk_tbl.setColumnWidth(ci, cw)
    gov_atk_tbl.setSelectionBehavior(QTableWidget.SelectionBehavior.SelectRows)
    gov_atk_tbl.setEditTriggers(QTableWidget.EditTrigger.NoEditTriggers)
    gov_atk_lay.addWidget(gov_atk_tbl, 1)
    gov_split.addWidget(gov_atk_wrap)

    # Bottom Half of Tab 2: Live Passive SEA (All 11 ASEAN) & Global Gov Portal Health, Headers & Defacement Monitor
    gov_mon_wrap = QWidget()
    gov_mon_lay = QVBoxLayout(gov_mon_wrap)
    gov_mon_lay.setContentsMargins(0, 0, 0, 0)
    gov_mon_lay.setSpacing(3)
    gov_mon_hdr = QLabel("LIVE PASSIVE SEA (ALL 11 ASEAN NATIONS) & GLOBAL GOV PORTAL MONITOR (STATUS • DDOS/OUTAGE • DEFACEMENT • SECURITY HEADERS)")
    gov_mon_hdr.setStyleSheet("color:#76e0c6; font-weight:bold; padding:4px 8px; background:#071e2b; border:1px solid #245c72;")
    gov_mon_lay.addWidget(gov_mon_hdr)

    gov_tbl = QTableWidget(0, 10)
    gov_tbl.setHorizontalHeaderLabels([
        "COUNTRY", "AGENCY / PORTAL", "DOMAIN", "IPv4", "HTTP", "PING",
        "WAF / SERVER", "SECURITY HEADERS", "LIVE STATUS / ATTACK SIGNAL", "SCAN",
    ])
    gov_tbl.setAlternatingRowColors(True)
    gov_tbl.verticalHeader().setDefaultSectionSize(29)
    gov_tbl.verticalHeader().setVisible(False)
    gov_tbl.setIconSize(QSize(22, 15))
    gov_tbl.horizontalHeader().setSectionResizeMode(QHeaderView.ResizeMode.Interactive)
    gov_tbl.horizontalHeader().setStretchLastSection(False)
    for ci, cw in enumerate([134, 235, 165, 120, 52, 66, 130, 155, 225, 68]):
        gov_tbl.setColumnWidth(ci, cw)
    gov_tbl.setSelectionBehavior(QTableWidget.SelectionBehavior.SelectRows)
    gov_tbl.setEditTriggers(QTableWidget.EditTrigger.NoEditTriggers)
    gov_mon_lay.addWidget(gov_tbl, 1)
    gov_split.addWidget(gov_mon_wrap)
    gov_split.setSizes([310, 350])

    tabs.addTab(tab_gov, "🏛 SE ASIA & GLOBAL GOV ATTACKS & MONITOR")

    # =========================================================================
    # TAB 3: LAWFUL ATTRIBUTION & POLICE / CERT REPORTING PLAYBOOK
    # =========================================================================
    tab_law = QWidget()
    law_lay = QVBoxLayout(tab_law)
    law_txt = QTextEdit()
    law_txt.setReadOnly(True)
    law_txt.setPlainText(f"""========================================================================
  CYBERDECK OS v{APP_VERSION} // LAWFUL ATTRIBUTION & POLICE / CERT PLAYBOOK
  WhiteHatDev | FuturisticSoftwares — Protect the People. Protect the Grid.
========================================================================

1. HOW LAWFUL ATTRIBUTION WORKS BEHIND VPNs, PROXIES, RESIDENTIAL PROXIES & CLOUDFLARE
   No lawful tool can decrypt commercial VPN tunnels, residential proxy providers,
   or isolated Cloudflare edges without upstream logs. Authorized investigators and
   CERT teams unmask cyber-criminals reliably using TWO coordinated stages:

   STAGE A — 12-MODULE AUTOMATED PASSIVE OSINT (BUILT INTO EVERY 'SCAN' BUTTON)
   • Dual GeoIP & Cloaking Classifier (ipwho.is + ip-api): Flags Commercial VPNs,
     Datacenter VPS, Cloud Proxies, Mobile/Residential Proxy exits, & direct ISPs.
   • Behind-Cloudflare Origin IP Hunter: Queries DNS A/AAAA/MX/TXT/SPF (extracting
     leaked 'ip4:' backend origin servers), passively checks 12 common unproxied
     subdomains (direct, origin, mail, webmail, cpanel, ftp, vpn, dev, staging,
     api, admin, db), and scans crt.sh Certificate Transparency logs.
   • Target & Attacker Vulnerability Surface (Shodan InternetDB + TLS + Headers):
     Identifies exposed Websites (80/443), SQL/NoSQL Databases (3306/5432/1433/27017/
     6379), Remote Servers (SSH 22/RDP 3389/SMB 445), exact CVEs, and missing HSTS/CSP.
   • Tor Onionoo + CIRCL RansomLook + RIR IP/Domain RDAP: Confirms Tor exits, pulls
     ransomware syndicate dossiers, and extracts upstream Abuse/NOC emails.

   STAGE B — FORMAL LAW ENFORCEMENT SUBPOENA & PRESERVATION (1-CLICK EXPORT)
   • Open Tab 4 ('POLICE / CERT REPORT') inside any GOD'S EYE drawer and click
     'SAVE POLICE / CERT PRESERVATION REPORT'.
   • Generates a SHA-256 chain-of-custody referral under RA 10175 (PH Cybercrime
     Prevention Act) & Budapest Convention channels with exact UTC timestamps, IP,
     ASN, CF-Ray, passive origin leaks, CVEs, and upstream Abuse Desk emails so
     police/CERT agencies can lawfully compel real subscriber KYC & connection logs.

2. OFFICIAL PHILIPPINE, ASEAN & INTERNATIONAL CYBERCRIME REPORTING CONTACTS
   • PNP Anti-Cybercrime Group (PNP-ACG)     : acg@pnp.gov.ph      | https://acg.pnp.gov.ph
   • NBI Cybercrime Division (NBI-CCD)       : ccd@nbi.gov.ph      | https://www.nbi.gov.ph
   • DICT Cybersecurity Bureau / CERT-PH     : cert-ph@dict.gov.ph | https://dict.gov.ph
   • Singapore CSA / SingCERT                : https://www.csa.gov.sg/singcert
   • Malaysia NACSA / MyCERT                 : cyber999@cybersecurity.my
   • Indonesia BSSN / ID-SIRTII              : https://www.bssn.go.id
   • Cloudflare Law Enforcement Portal       : lawenforcement@cloudflare.com
   • CISA / US-CERT / INTERPOL Cybercrime    : https://www.cisa.gov/report
========================================================================
""")
    law_lay.addWidget(law_txt)
    tabs.addTab(tab_law, "⚖ LAWFUL UNMASKING & POLICE / CERT")

    state = {
        "all": [],
        "gov_portals": [],
        "visible_rows": [],
        "selected_inc": None,
        "cc": "ALL",
        "cat": "ALL",
        "sea_only": False,
        "gov_only": False,
        "extra_govs": [],
        "worker": None,
        "gov_worker": None,
        "news_visible": False,
        "news_count": 0,
    }

    def open_investigator(inc: dict):
        dlg = IncidentInvestigatorDialog(win, inc)
        dlg.show()

    def _make_mini_scan_btn(inc_obj: dict) -> QWidget:
        w = QWidget()
        l = QHBoxLayout(w)
        l.setContentsMargins(3, 2, 3, 2)
        b = QPushButton("SCAN")
        b.setFixedSize(60, 23)
        b.setStyleSheet(
            "QPushButton { background:#092536; border:1px solid #4ec2da; color:#76e0c6; "
            "font-size:10px; font-weight:bold; padding:1px 4px; border-radius:3px; }"
            "QPushButton:hover { background:#134c69; color:#ffffff; border-color:#76e0c6; }"
        )
        b.setToolTip("Launch GOD'S EYE Deep Attacker Unmasking, Target Vulnerability & Police Report Drawer")
        b.clicked.connect(lambda _c=False, item=inc_obj: open_investigator(item))
        l.addWidget(b, alignment=Qt.AlignmentFlag.AlignCenter)
        return w

    def _sort_incidents(rows: list[dict]) -> list[dict]:
        mode = sort_box.currentIndex()
        if mode == 0:  # Severity (Critical First)
            return sorted(rows, key=lambda x: (SEV_ORDER.get(x.get("severity", "INFO"), 9), 0 if x.get("is_gov") else 1, x.get("category", ""), x.get("timestamp", "")))
        if mode == 1:  # Category (Grouped)
            return sorted(rows, key=lambda x: (x.get("category", ""), SEV_ORDER.get(x.get("severity", "INFO"), 9), x.get("country", "")))
        if mode == 2:  # Country (SEA Priority)
            return sorted(rows, key=lambda x: (0 if x.get("country") in SEA_CODES else 1, x.get("country", ""), SEV_ORDER.get(x.get("severity", "INFO"), 9)))
        if mode == 3:  # Latest UTC Time
            return sorted(rows, key=lambda x: str(x.get("timestamp", "")), reverse=True)
        return sorted(rows, key=lambda x: str(x.get("attacker", "")).lower())

    def _update_preview(inc: dict | None):
        state["selected_inc"] = inc
        if not inc:
            return
        prev_lbl.setText(
            f"[{inc.get('severity')}] [{inc.get('country')} · {inc.get('country_name')}] [{inc.get('category')}]  "
            f"ATTACKER: {inc.get('attacker')}  |  TARGET: {inc.get('target')}\n"
            f"PURPOSE: {inc.get('motive')}  |  INFRA: {inc.get('infra_badge', inc.get('isp'))}  |  METHOD: {inc.get('method')}\n"
            f"DETAIL: {str(inc.get('details', '')).replace(chr(10), ' ')[:240]}"
        )

    def render_category_chips(cat_counts: dict[str, int]):
        while chip_lay.count():
            it = chip_lay.takeAt(0)
            if it.widget():
                it.widget().deleteLater()

        def _add_chip(label: str, cat_val: str, color: str):
            b = QPushButton(label)
            is_act = (state["cat"] == cat_val)
            if is_act:
                b.setStyleSheet(f"background:#103d54; border:1px solid {color}; color:{color}; padding:3px 9px; font-size:10px; font-weight:bold;")
            else:
                b.setStyleSheet(f"background:#051420; border:1px solid #1d4a5c; color:#b8dce8; padding:3px 9px; font-size:10px;")
            b.clicked.connect(lambda _c=False, cv=cat_val: (state.__setitem__("cat", cv), render_category_chips(cat_counts), render_table()))
            chip_lay.addWidget(b)

        _add_chip(f"ALL ({len(state['all'])})", "ALL", "#76e0c6")
        for cat, cnt in sorted(cat_counts.items(), key=lambda kv: (-1 if kv[0] == "GOV / CRITICAL INFRA" else 0, -kv[1])):
            _add_chip(f"{cat} ({cnt})", cat, CATEGORY_COLORS.get(cat, "#4ec2da"))
        chip_lay.addStretch(1)

    def render_table():
        q = search_in.text().strip().lower()
        rows = []
        for inc in state["all"]:
            if state["sea_only"] and inc["country"] not in SEA_CODES:
                continue
            if state["gov_only"] and not inc.get("is_gov"):
                continue
            if state["cc"] != "ALL" and inc["country"] != state["cc"]:
                continue
            if state["cat"] != "ALL" and inc["category"] != state["cat"]:
                continue
            if q and q not in json.dumps(inc).lower():
                continue
            rows.append(inc)
        rows = _sort_incidents(rows)
        state["visible_rows"] = rows
        tbl.setRowCount(len(rows))
        for r_idx, inc in enumerate(rows):
            cc = inc["country"]
            ctry_txt = f"{cc} · {inc.get('country_name', cc)[:11]}"
            ts_short = str(inc["timestamp"])[5:16] if len(str(inc["timestamp"])) >= 16 and str(inc["timestamp"])[4] == "-" else str(inc["timestamp"])[:13]
            sev_short = "CRIT" if inc["severity"] == "CRITICAL" else ("MED" if inc["severity"] == "MEDIUM" else inc["severity"])
            vals = [
                ts_short,
                sev_short,
                inc["category"],
                ctry_txt,
                inc["attacker"],
                inc["target"],
                inc.get("motive", ""),
                inc["method"],
                inc.get("infra_badge", inc["isp"]),
            ]
            for c_idx, v in enumerate(vals):
                it = QTableWidgetItem(str(v))
                it.setToolTip(str(inc["timestamp"]) if c_idx == 0 else str(v))
                if c_idx == 1:
                    if inc["severity"] == "CRITICAL":
                        it.setForeground(QColor("#ff4d5a"))
                    elif inc["severity"] == "HIGH":
                        it.setForeground(QColor("#ffb347"))
                    else:
                        it.setForeground(QColor("#4ec2da"))
                elif c_idx == 2:
                    it.setForeground(QColor(CATEGORY_COLORS.get(str(v), "#5ce1f6")))
                elif c_idx == 3:
                    it.setIcon(get_flag_icon(cc))
                    if cc in SEA_CODES:
                        it.setForeground(QColor("#76e0c6"))
                elif c_idx == 8 and any(t in str(v) for t in ("CLOUDFLARE", "VPN/PROXY", "TOR-EXIT")):
                    it.setForeground(QColor("#ffb347"))
                tbl.setItem(r_idx, c_idx, it)
            tbl.setCellWidget(r_idx, 9, _make_mini_scan_btn(inc))
        if rows:
            _update_preview(rows[0])

    def render_gov_attacks_table():
        reg_idx = gov_region_box.currentIndex()
        type_sel = gov_type_box.currentText()
        gov_rows: list[dict] = []

        # 1. Include ALL Government-targeting incidents from live CTI feeds (Ransomware, Phishing, CVE, Advisory, News)
        for inc in state["all"]:
            if not inc.get("is_gov"):
                continue
            gov_rows.append(inc)

        # 2. Also inject ANY live alert/degraded/defaced/TLS-warning Gov Portal from the Passive Portal Monitor!
        for r in state["gov_portals"]:
            if r["severity"] in ("CRITICAL", "HIGH", "MEDIUM"):
                gov_rows.append({
                    "timestamp": r["checked_utc"][:19],
                    "severity": r["severity"],
                    "category": "GOV / CRITICAL INFRA",
                    "attack_type": r["attack_signal"],
                    "is_gov": True,
                    "attacker": r["ip"],
                    "attacker_ip": r["ip"] if _is_ipv4(r["ip"]) else "",
                    "group": "Live Gov Portal Anomaly Sensor",
                    "country": r["cc"],
                    "country_name": r["country_name"],
                    "target": f"{r['name']} ({r['domain']})",
                    "target_domain": r["domain"],
                    "method": r["status"],
                    "motive": "Website Defacement / DDoS Outage / TLS Misconfiguration Alert",
                    "target_surface": f"Government Web Portal ({r['server']} | {r['sec_posture']})",
                    "isp": r["server"],
                    "infra_badge": f"[LIVE-PROBE] HTTP {r['http_code']} · {r['server']}",
                    "asn": f"HTTP {r['http_code']}",
                    "lat": COUNTRY_COORDS.get(r["cc"], (0.0, 0.0))[0],
                    "lon": COUNTRY_COORDS.get(r["cc"], (0.0, 0.0))[1],
                    "details": f"Live Gov Portal Alert on {r['url']} | Status: {r['status']} | Security Headers: {r['sec_posture']} | Title: {r['title']}",
                    "source": "CyberDeckOS Live Gov Monitor",
                })

        # Filter by Region & Attack Type
        filtered = []
        for inc in gov_rows:
            cc = inc.get("country", "GLOBAL")
            if reg_idx == 1 and cc != "PH":
                continue
            if reg_idx == 2 and cc not in SEA_CODES:
                continue
            if reg_idx == 3 and cc in SEA_CODES:
                continue
            if type_sel != "Attack Type: ALL":
                atk_s = f"{inc.get('attack_type', '')} {inc.get('category', '')} {inc.get('method', '')}".upper()
                key = type_sel.split("/")[0].strip()
                if key not in atk_s:
                    continue
            filtered.append(inc)

        filtered.sort(key=lambda x: (0 if x.get("country") == "PH" else (1 if x.get("country") in SEA_CODES else 2), SEV_ORDER.get(x.get("severity", "INFO"), 9), str(x.get("timestamp", ""))), reverse=False)
        gov_atk_hdr.setText(
            f"REAL-TIME GOVERNMENT CYBER ATTACKS ({len(filtered)} ACTIVE INCIDENTS — RANSOMWARE • DEFACEMENT • DDOS • PHISHING • EXPLOITS • APT)"
        )
        gov_atk_tbl.setRowCount(len(filtered))
        for idx, inc in enumerate(filtered):
            cc = inc.get("country", "GLOBAL")
            vals = [
                inc.get("timestamp", ""),
                inc.get("severity", "HIGH"),
                f"{cc} · {inc.get('country_name', cc)[:14]}",
                inc.get("attack_type", inc.get("category", "")),
                inc.get("attacker", ""),
                inc.get("target", ""),
                f"{inc.get('motive', '')[:58]}",
                inc.get("infra_badge", inc.get("source", "")),
            ]
            for ci, v in enumerate(vals):
                it = QTableWidgetItem(str(v))
                it.setToolTip(str(v))
                if ci == 1:
                    it.setForeground(QColor("#ff4d5a" if v == "CRITICAL" else ("#ffb347" if v == "HIGH" else "#4ec2da")))
                elif ci == 2:
                    it.setIcon(get_flag_icon(cc))
                    if cc in SEA_CODES:
                        it.setForeground(QColor("#76e0c6"))
                elif ci == 3:
                    it.setForeground(QColor("#ff6ba9"))
                gov_atk_tbl.setItem(idx, ci, it)
            gov_atk_tbl.setCellWidget(idx, 8, _make_mini_scan_btn(inc))

    def on_data(res: dict):
        state["all"] = res.get("incidents") or []
        fs = res.get("feed_status") or {}
        fs_txt = " • ".join(f"{k}:{v}" for k, v in fs.items())
        status_lbl.setText(f"● LIVE ({res.get('updated_utc')}) • {len(state['all'])} ATTACKS | {fs_txt}")

        cc_counts: dict[str, int] = {}
        cat_counts: dict[str, int] = {}
        for inc in state["all"]:
            cc_counts[inc["country"]] = cc_counts.get(inc["country"], 0) + 1
            cat_counts[inc["category"]] = cat_counts.get(inc["category"], 0) + 1

        list_cc.clear()
        it_all_cc = QListWidgetItem(get_flag_icon("GLOBAL"), f"ALL COUNTRIES ({len(state['all'])})")
        it_all_cc.setData(Qt.ItemDataRole.UserRole, "ALL")
        list_cc.addItem(it_all_cc)
        for cc, cnt in sorted(cc_counts.items(), key=lambda kv: (0 if kv[0] == "PH" else (1 if kv[0] in SEA_CODES else 2), -kv[1])):
            cname = COUNTRY_COORDS.get(cc, (0, 0, cc))[2]
            item = QListWidgetItem(get_flag_icon(cc), f"{cc} · {cname[:13]} ({cnt})")
            item.setData(Qt.ItemDataRole.UserRole, cc)
            if cc in SEA_CODES:
                item.setForeground(QColor("#76e0c6"))
            list_cc.addItem(item)

        list_cat.clear()
        it_all_cat = QListWidgetItem(f"ALL ({len(state['all'])})")
        it_all_cat.setData(Qt.ItemDataRole.UserRole, "ALL")
        list_cat.addItem(it_all_cat)
        for cat, cnt in sorted(cat_counts.items(), key=lambda kv: (-1 if kv[0] == "GOV / CRITICAL INFRA" else 0, -kv[1])):
            item = QListWidgetItem(f"{cat} ({cnt})")
            item.setData(Qt.ItemDataRole.UserRole, cat)
            item.setForeground(QColor(CATEGORY_COLORS.get(cat, "#dcf2f8")))
            list_cat.addItem(item)

        news_lines = []
        news_arr = res.get("news") or []
        state["news_count"] = len(news_arr)
        btn_news_tog.setText(f"NEWS ({len(news_arr)}) ▸" if state["news_visible"] else f"◂ NEWS ({len(news_arr)})")
        for n in news_arr:
            news_lines.append(f"[{n['source']}] {n['pubDate']}\n▸ {n['title']}\n{n['summary']}\n{n['link']}\n" + "─" * 40)
        news_view.setPlainText("\n".join(news_lines) or "No news items fetched yet.")

        render_category_chips(cat_counts)
        render_table()
        render_gov_attacks_table()

    def on_gov_data(rows: list):
        state["gov_portals"] = rows
        ok_n = sum(1 for r in rows if r["severity"] == "OK")
        alert_n = sum(1 for r in rows if r["severity"] in ("CRITICAL", "HIGH", "MEDIUM"))
        ts = rows[0]["checked_utc"] if rows else ""
        gov_status_lbl.setText(f"● GOV MONITOR ({ts}) • {len(rows)} PORTALS • {ok_n} ONLINE/WAF-OK • {alert_n} ALERTS/WARNINGS")
        gov_tbl.setRowCount(len(rows))
        for idx, r in enumerate(rows):
            cc = r["cc"]
            vals = [
                f"{cc} · {r['country_name'][:12]}",
                r["name"],
                r["domain"],
                r["ip"],
                str(r["http_code"] or "ERR"),
                f"{r['latency_ms']}ms",
                r["server"],
                r["sec_posture"],
                r["status"],
            ]
            for ci, v in enumerate(vals):
                it = QTableWidgetItem(v)
                it.setToolTip(v)
                if ci == 0:
                    it.setIcon(get_flag_icon(cc))
                    if cc in SEA_CODES:
                        it.setForeground(QColor("#76e0c6"))
                elif ci == 7 and "MISSING" in v:
                    it.setForeground(QColor("#ffb347"))
                elif ci == 8:
                    if r["severity"] == "OK":
                        it.setForeground(QColor("#76e0c6"))
                    elif r["severity"] == "CRITICAL":
                        it.setForeground(QColor("#ff4d5a"))
                    else:
                        it.setForeground(QColor("#ffb347"))
                gov_tbl.setItem(idx, ci, it)
            inc_obj = {
                "timestamp": r["checked_utc"][:19],
                "severity": "CRITICAL" if r["severity"] == "CRITICAL" else ("HIGH" if r["severity"] == "HIGH" else "INFO"),
                "category": "GOV / CRITICAL INFRA",
                "attack_type": r["attack_signal"],
                "is_gov": True,
                "attacker": r["ip"],
                "attacker_ip": r["ip"] if _is_ipv4(r["ip"]) else "",
                "group": "Government Portal Security & Attack Monitor",
                "country": cc,
                "country_name": r["country_name"],
                "target": r["name"],
                "target_domain": r["domain"],
                "method": r["status"],
                "isp": r["server"],
                "asn": f"HTTP {r['http_code']}",
                "lat": COUNTRY_COORDS.get(cc, (0.0, 0.0))[0],
                "lon": COUNTRY_COORDS.get(cc, (0.0, 0.0))[1],
                "motive": "Government Portal Availability, Defacement, DDoS & Vulnerability Audit",
                "details": f"URL: {r['url']} | HTTP: {r['http_code']} | Ping: {r['latency_ms']}ms | Server/WAF: {r['server']} | Security Headers: {r['sec_posture']} | CF-Ray: {r['cf_ray'] or 'None'} | Title: {r['title']}",
                "source": "CyberDeckOS Live SEA/Global Gov Monitor",
            }
            gov_tbl.setCellWidget(idx, 9, _make_mini_scan_btn(inc_obj))
        render_gov_attacks_table()

    def refresh_live():
        status_lbl.setText("● REFRESHING LIVE FEEDS (RansomLook, OpenPhish, Feodo/SSLBL, EmergingThreats, CINS, Blocklist.de, CISA KEV/Gov, DeFiLlama, News)...")
        w = FeedWorker()
        state["worker"] = w
        w.done.connect(on_data)
        w.start()

    def refresh_gov():
        gov_status_lbl.setText("● PROBING ALL 11 ASEAN + GLOBAL GOVERNMENT PORTALS (READ-ONLY PASSIVE AUDIT)...")
        gw = GovWorker(state["extra_govs"])
        state["gov_worker"] = gw
        gw.done.connect(on_gov_data)
        gw.start()

    def add_custom_gov():
        u = custom_gov_in.text().strip()
        if not u:
            return
        if not u.startswith(("http://", "https://")):
            u = "https://" + u
        host = urllib.parse.urlparse(u).hostname or u
        cc = _infer_cc(u, host)
        state["extra_govs"].append((cc, f"Custom Watch · {host}", u))
        custom_gov_in.clear()
        refresh_gov()

    def toggle_news():
        state["news_visible"] = not state["news_visible"]
        col_news.setVisible(state["news_visible"])
        cnt = state.get("news_count", 0)
        btn_news_tog.setText(f"NEWS ({cnt}) ▸" if state["news_visible"] else f"◂ NEWS ({cnt})")

    def _pick_cc(it):
        cc = it.data(Qt.ItemDataRole.UserRole) or "ALL"
        state["sea_only"] = False
        state["gov_only"] = False
        state["cc"] = cc
        render_table()

    def _pick_cat(it):
        cat = it.data(Qt.ItemDataRole.UserRole) or "ALL"
        state["cat"] = cat
        render_table()

    def _on_row_click(row: int, _col: int):
        if 0 <= row < len(state["visible_rows"]):
            _update_preview(state["visible_rows"][row])

    list_cc.itemClicked.connect(_pick_cc)
    list_cat.itemClicked.connect(_pick_cat)
    tbl.cellClicked.connect(_on_row_click)
    btn_prev_scan.clicked.connect(lambda: open_investigator(state["selected_inc"]) if state["selected_inc"] else None)
    search_in.textChanged.connect(lambda _t: render_table())
    sort_box.currentIndexChanged.connect(lambda _i: render_table())
    gov_region_box.currentIndexChanged.connect(lambda _i: render_gov_attacks_table())
    gov_type_box.currentIndexChanged.connect(lambda _i: render_gov_attacks_table())
    btn_ph.clicked.connect(lambda: (state.update(cc="PH", sea_only=False, gov_only=False), render_table()))
    btn_sea.clicked.connect(lambda: (state.update(cc="ALL", sea_only=True, gov_only=False), render_table()))
    btn_gov.clicked.connect(lambda: (state.update(cc="ALL", sea_only=False, gov_only=True), render_table()))
    btn_all.clicked.connect(lambda: (state.update(cc="ALL", cat="ALL", sea_only=False, gov_only=False), search_in.clear(), render_table()))
    btn_news_tog.clicked.connect(toggle_news)
    btn_ref.clicked.connect(refresh_live)
    btn_gov_ref.clicked.connect(refresh_gov)
    btn_add_gov.clicked.connect(add_custom_gov)

    auto_t = QTimer(win)
    auto_t.setInterval(120_000)
    auto_t.timeout.connect(refresh_live)
    auto_t.start()

    win.setCentralWidget(tabs)
    win.show()
    refresh_live()
    refresh_gov()
    sys.exit(app.exec())


def main():
    if "--cli" in sys.argv or (sys.platform.startswith("linux") and not os.environ.get("DISPLAY") and not os.environ.get("WAYLAND_DISPLAY")):
        res = fetch_real_time_incidents()
        print(f"CyberDeckOS v{APP_VERSION} // Live Cyber Attacks & Incidents ({res['updated_utc']})")
        print("Live Feeds:", json.dumps(res["feed_status"]))
        print(f"Total Live Incidents: {len(res['incidents'])} | Gov/Critical Matches: {res['gov_hits']} | News: {len(res['news'])}")
        for inc in res["incidents"][:12]:
            print(f"  [{inc['severity']:8s}] [{inc['country']:6s}] [{inc['category']:23s}] {inc['attacker'][:28]:28s} | {inc.get('infra_badge','')[:30]}")
        if "--gov" in sys.argv:
            govs = fetch_gov_watchlist_status()
            print(f"\nLive SEA (All 11 ASEAN) & Global Gov Portal Watchlist ({len(govs)} portals):")
            for g in govs:
                print(f"  [{g['cc']}] {g['domain']:24s} IP={g['ip']:15s} HTTP={str(g['http_code']):3s} {g['latency_ms']:4d}ms  {g['sec_posture']:26s} | {g['status']}")
        if "--investigate" in sys.argv:
            sample = next((x for x in res["incidents"] if x.get("attacker_ip")), res["incidents"][0])
            rep = run_deep_passive_investigation(sample)
            print("\n" + format_attacker_tab_text(rep)[:1600])
        return
    launch_gui()


if __name__ == "__main__":
    main()
