#!/usr/bin/env python3
"""
CyberDeckOS v3.5.0 — 36 Live Cyber Attacks & Incidents (Real-Time Cyber Warfare SOC)
WhiteHatDev | FuturisticSoftwares

100% REAL-TIME, ZERO FAKE DATA, ZERO SIMULATIONS, 100% LAWFUL & ETHICAL:
  Live Public Threat-Intelligence Feeds (UTC Timestamped):
    • CIRCL RansomLook Live Victims & Ransomware Group Dossiers (ransomlook.io)
    • Government & Critical Infrastructure Victim Matcher (.gov / .gov.ph / ASEAN / .mil)
    • OpenPhish Live Active Phishing / Fraudster Websites (openphish/public_feed)
    • Abuse.ch Feodo Tracker Active Botnet C2 Servers (feodotracker.abuse.ch)
    • Blocklist.de Real-Time Brute-Force, Apache Web-Exploit & SSH Attackers
    • CISA Known Exploited Vulnerabilities (cisa.gov KEV) + CISA Official Advisories XML
    • DeFiLlama Disclosed Crypto/Web3 Heists (api.llama.fi/hacks)
    • Real-Time Cyber Warfare & Threat News (The Hacker News, BleepingComputer,
      DarkReading, SecurityWeek, CISA Advisories)
  Tab 2 — Live Southeast Asia (Philippines .gov.ph & ASEAN) + Global Government
          Portal Availability, WAF/CDN Posture & Passive Defacement-Anomaly Monitor
  Pop-Out GOD'S EYE Investigation & Lawful Attribution Drawer:
    • Live IP / Geo / GPS / ISP / ASN / Hosting / Tor Exit Check (ipwho.is + Onionoo)
    • Reverse PTR Decoder + Shodan InternetDB Open Ports / CVEs / Hostnames (passive)
    • Behind-Cloudflare / CDN Passive Origin Correlation (DNS A/MX/TXT/SPF + crt.sh SANs)
    • CIRCL RansomLook Live Threat-Group Profile + Motive & TTP Classification
    • RIR RDAP Registrar & Abuse Contact Email Extraction (rdap.org)
    • 1-Click SHA-256 Sealed CERT Dossier + Law-Enforcement Preservation Request
      Generator (PNP-ACG / NBI-CCD / DICT-CERT / Cloudflare & VPN Abuse Desks)
"""
import concurrent.futures
import datetime
import hashlib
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

APP_VERSION = "3.5.0"
UA = "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) CyberDeckOS-LiveAttacks/3.5.0 (WhiteHatDev)"

COUNTRY_COORDS = {
    "PH": (14.6, 121.0, "Philippines"), "SG": (1.35, 103.8, "Singapore"),
    "MY": (3.14, 101.7, "Malaysia"), "ID": (-6.2, 106.8, "Indonesia"),
    "TH": (13.75, 100.5, "Thailand"), "VN": (21.0, 105.8, "Vietnam"),
    "BN": (4.9, 114.9, "Brunei"), "KH": (11.55, 104.9, "Cambodia"),
    "LA": (17.97, 102.6, "Laos"), "MM": (19.76, 96.1, "Myanmar"),
    "US": (39.8, -98.6, "United States"), "GB": (54.0, -2.0, "United Kingdom"),
    "DE": (51.2, 10.4, "Germany"), "FR": (46.2, 2.2, "France"), "NL": (52.1, 5.3, "Netherlands"),
    "RU": (61.5, 105.3, "Russia"), "CN": (35.9, 104.2, "China"), "JP": (36.2, 138.3, "Japan"),
    "KR": (35.9, 127.8, "South Korea"), "AU": (-25.3, 133.8, "Australia"),
    "CA": (56.1, -106.3, "Canada"), "BR": (-14.2, -51.9, "Brazil"),
    "IN": (20.6, 78.9, "India"), "UA": (48.4, 31.2, "Ukraine"), "PL": (51.9, 19.1, "Poland"),
    "IT": (41.9, 12.6, "Italy"), "ES": (40.5, -3.7, "Spain"), "SE": (60.1, 18.6, "Sweden"),
    "CH": (46.8, 8.2, "Switzerland"), "HK": (22.3, 114.2, "Hong Kong"), "TW": (23.7, 121.0, "Taiwan"),
    "MX": (23.6, -102.5, "Mexico"), "ZA": (-30.6, 22.9, "South Africa"), "IL": (31.0, 34.8, "Israel"),
    "TR": (38.9, 35.2, "Turkey"), "RO": (45.9, 24.9, "Romania"), "BG": (42.7, 25.5, "Bulgaria"),
    "CZ": (49.8, 15.5, "Czechia"),
}

SEA_CODES = {"PH", "SG", "MY", "ID", "TH", "VN", "BN", "KH", "LA", "MM"}

# Official Southeast Asian (Philippines priority) + Global Government Portals for Read-Only Health & Defacement-Anomaly Monitoring
GOV_WATCHLIST = [
    # Philippines (.gov.ph — Priority National & Cyber Defense Agencies)
    ("PH", "Philippines · Official Gazette / GovPH", "https://www.gov.ph/"),
    ("PH", "Philippines · DICT (Dept. of Info & Comm Tech)", "https://dict.gov.ph/"),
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
    # ASEAN Southeast Asia Neighbors
    ("SG", "Singapore · Gov.sg National Portal", "https://www.gov.sg/"),
    ("MY", "Malaysia · MyGovernment Portal", "https://www.malaysia.gov.my/"),
    ("ID", "Indonesia · Portal Nasional Indonesia.go.id", "https://indonesia.go.id/"),
    ("TH", "Thailand · Royal Thai Government Portal", "https://www.thaigov.go.th/"),
    ("VN", "Vietnam · Government News Portal (Chinhphu)", "https://chinhphu.vn/"),
    ("BN", "Brunei Darussalam · Gov.bn Portal", "https://www.gov.bn/"),
    # Global Allied Government Cyber & National Portals
    ("US", "USA · CISA (Cybersecurity & Infra Security Agency)", "https://www.cisa.gov/"),
    ("GB", "UK · GOV.UK National Portal", "https://www.gov.uk/"),
    ("JP", "Japan · Prime Minister / Gov.jp Portal", "https://www.japan.go.jp/"),
    ("AU", "Australia · Australian Government Portal", "https://www.australia.gov.au/"),
]

DEFACEMENT_MARKERS = (
    "hacked by", "defaced by", "pwned by", "owned by", "rooted by",
    "greetz to", "we are anonymous", "cyber army was here", "system compromised by",
)

GOV_KEYWORDS_RE = re.compile(
    r"\.gov(?:\.[a-z]{2})?\b|\.go\.[a-z]{2}\b|\.gob\.[a-z]{2}\b|\.gouv\.[a-z]{2}\b|\.mil\b"
    r"|\b(?:ministry|government|municipality|police|senate|parliament|embassy|judiciary|republic of|city of|county of|dept\.?\s+of|department of|philippines|barangay|dict|nbi|pnp)\b",
    re.I,
)


def _http_get(url: str, timeout: float = 7.5, headers: dict | None = None) -> bytes:
    hdrs = {"User-Agent": UA, "Accept": "application/json, application/xml, text/plain, */*"}
    if headers:
        hdrs.update(headers)
    req = urllib.request.Request(url, headers=hdrs)
    ctx = ssl.create_default_context()
    with urllib.request.urlopen(req, timeout=timeout, context=ctx) as resp:
        return resp.read(2_500_000)


def _fetch_json(url: str, timeout: float = 7.5):
    try:
        return json.loads(_http_get(url, timeout=timeout).decode("utf-8", "ignore"))
    except Exception:
        return None


def _fetch_text(url: str, timeout: float = 7.5) -> str:
    try:
        return _http_get(url, timeout=timeout).decode("utf-8", "ignore")
    except Exception:
        return ""


def _infer_cc(text: str, domain: str = "") -> str:
    low = f"{text} {domain}".lower()
    if re.search(r"\.gov\.ph\b|\.ph\b|philippines|manila|quezon|cebu|davao|taguig|makati", low):
        return "PH"
    if re.search(r"\.gov\.sg\b|\.sg\b|singapore", low):
        return "SG"
    if re.search(r"\.gov\.my\b|\.my\b|malaysia|kuala lumpur", low):
        return "MY"
    if re.search(r"\.go\.id\b|\.id\b|indonesia|jakarta", low):
        return "ID"
    if re.search(r"\.go\.th\b|\.th\b|thailand|bangkok", low):
        return "TH"
    if re.search(r"\.gov\.vn\b|\.vn\b|vietnam|hanoi|ho chi minh", low):
        return "VN"
    for cc, (_, _, name) in COUNTRY_COORDS.items():
        if name.lower() in low:
            return cc
    if re.search(r"\busa\b|california|texas|new york|florida|\.gov\b", low):
        return "US"
    if re.search(r"\buk\b|britain|london|england|\.gov\.uk\b", low):
        return "GB"
    m = re.search(r"\.([a-z]{2})$", domain.lower().strip())
    if m and m.group(1).upper() in COUNTRY_COORDS:
        return m.group(1).upper()
    return "GLOBAL"


def _classify_motive(category: str, group: str, details: str) -> str:
    low = f"{category} {group} {details}".lower()
    if "ransom" in low or "extort" in low or "lockbit" in low or "qilin" in low or "akira" in low or "play" in low:
        return "Financial Extortion / Double-Extortion Ransomware Syndicate"
    if "phish" in low or "scam" in low or "fraud" in low or "credential" in low:
        return "Financial Fraud / Credential Harvesting / Phishing Syndicate"
    if "defi" in low or "crypto" in low or "heist" in low:
        return "Cryptocurrency Theft / Smart-Contract Exploitation"
    if "hacktiv" in low or "defac" in low or "cyber army" in low or "ddos" in low:
        return "Hacktivism / Ideological Disruption / Website Defacement"
    if "gov" in low or "apt" in low or "cisa" in low or "cve" in low:
        return "Critical Infrastructure / Espionage / Opportunistic N-Day Exploitation"
    if "botnet" in low or "feodo" in low or "c2" in low:
        return "Botnet Command & Control / Initial Access Broker (IAB)"
    return "Automated Intrusion / Credential Brute-Force / Opportunistic Exploit"


def _batch_geoip(ips: list[str]) -> dict[str, dict]:
    uniq = [ip for ip in dict.fromkeys(ips) if re.match(r"^\d{1,3}(\.\d{1,3}){3}$", ip)][:45]
    if not uniq:
        return {}
    out: dict[str, dict] = {}
    try:
        payload = json.dumps([
            {"query": ip, "fields": "status,query,country,countryCode,regionName,city,lat,lon,isp,org,as,proxy,hosting"}
            for ip in uniq
        ]).encode()
        req = urllib.request.Request(
            "http://ip-api.com/batch",
            data=payload,
            headers={"Content-Type": "application/json", "User-Agent": UA},
            method="POST",
        )
        with urllib.request.urlopen(req, timeout=7.5) as resp:
            arr = json.loads(resp.read().decode("utf-8", "ignore"))
            if isinstance(arr, list):
                for row in arr:
                    if isinstance(row, dict) and row.get("status") == "success" and row.get("query"):
                        out[row["query"]] = row
    except Exception:
        pass
    return out


def check_gov_portal_health(cc: str, name: str, url: str) -> dict:
    """Strictly passive, single read-only HTTP GET health & defacement-anomaly probe."""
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
    defacement_flag = ""
    err_msg = ""

    def _inspect_html(body_bytes: bytes):
        nonlocal title, defacement_flag
        txt = body_bytes[:12288].decode("utf-8", "ignore")
        tm = re.search(r"<title[^>]*>(.*?)</title>", txt, re.I | re.S)
        if tm:
            title = re.sub(r"\s+", " ", tm.group(1)).strip()[:90]
        low = txt.lower()
        for mk in DEFACEMENT_MARKERS:
            if mk in low:
                defacement_flag = mk
                break

    try:
        with urllib.request.urlopen(req, timeout=7.0, context=ctx) as resp:
            http_code = int(resp.status)
            server_hdr = str(resp.headers.get("Server") or "")
            cf_ray = str(resp.headers.get("CF-Ray") or "")
            _inspect_html(resp.read(16384))
            if defacement_flag:
                status_label = f"ALERT: DEFACEMENT SIGNATURE ('{defacement_flag}')"
                severity = "CRITICAL"
            elif 200 <= http_code < 400:
                status_label = "ONLINE (HEALTHY)"
                severity = "OK"
            else:
                status_label = f"HTTP {http_code}"
                severity = "MEDIUM"
    except urllib.error.HTTPError as e:
        http_code = int(e.code)
        hdrs = e.headers or {}
        server_hdr = str(hdrs.get("Server") or "")
        cf_ray = str(hdrs.get("CF-Ray") or "")
        waf_hint = ("cloudflare" in server_hdr.lower()) or bool(cf_ray) or ("akamai" in server_hdr.lower()) or ("imperva" in server_hdr.lower()) or ("cloudfront" in server_hdr.lower())
        if http_code in (401, 403, 406, 429):
            status_label = f"ONLINE (WAF PROTECTED · {server_hdr or 'Edge WAF'})" if waf_hint else f"ONLINE (ACCESS RESTRICTED HTTP {http_code})"
            severity = "OK"
        elif http_code in (500, 502, 503, 504, 520, 521, 522, 523, 524, 525, 526):
            status_label = f"DEGRADED / ORIGIN ERROR (HTTP {http_code} — POSSIBLE OUTAGE OR DDOS)"
            severity = "CRITICAL"
        else:
            status_label = f"HTTP {http_code}"
            severity = "MEDIUM"
    except Exception as e:
        err_msg = str(e)[:90]
        status_label = f"UNREACHABLE / TIMEOUT ({err_msg[:42]})"
        severity = "HIGH"

    latency_ms = int((time.monotonic() - t0) * 1000)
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
        "server": server_hdr or ("Cloudflare" if cf_ray else "Direct Origin"),
        "cf_ray": cf_ray,
        "title": title or (err_msg if err_msg else "Protected / Headless"),
        "status": status_label,
        "severity": severity,
        "defacement_flag": defacement_flag,
        "checked_utc": now_utc,
    }


def fetch_gov_watchlist_status(extra_urls: list[tuple[str, str, str]] | None = None) -> list[dict]:
    targets = list(GOV_WATCHLIST) + list(extra_urls or [])
    results: list[dict] = []
    with concurrent.futures.ThreadPoolExecutor(max_workers=12) as ex:
        futs = [ex.submit(check_gov_portal_health, cc, nm, u) for cc, nm, u in targets]
        for f in futs:
            try:
                results.append(f.result())
            except Exception:
                pass
    return results


def fetch_real_time_incidents() -> dict:
    """Fetch 100% real, live, non-simulated global & SEA cyber warfare & incident feeds in parallel."""
    now_utc = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC")
    with concurrent.futures.ThreadPoolExecutor(max_workers=12) as ex:
        f_rl = ex.submit(_fetch_json, "https://www.ransomlook.io/api/recent/60", 8.0)
        f_feodo = ex.submit(_fetch_json, "https://feodotracker.abuse.ch/downloads/ipblocklist.json", 7.0)
        f_kev = ex.submit(_fetch_json, "https://www.cisa.gov/sites/default/files/feeds/known_exploited_vulnerabilities.json", 8.5)
        f_hacks = ex.submit(_fetch_json, "https://api.llama.fi/hacks", 8.0)
        f_phish = ex.submit(_fetch_text, "https://raw.githubusercontent.com/openphish/public_feed/refs/heads/main/feed.txt", 7.0)
        f_apache = ex.submit(_fetch_text, "https://lists.blocklist.de/lists/apache.txt", 6.5)
        f_ssh = ex.submit(_fetch_text, "https://lists.blocklist.de/lists/ssh.txt", 6.5)
        f_brute = ex.submit(_fetch_text, "https://lists.blocklist.de/lists/bruteforcelogin.txt", 6.5)
        f_thn = ex.submit(_fetch_text, "https://feeds.feedburner.com/TheHackersNews", 7.5)
        f_bc = ex.submit(_fetch_text, "https://www.bleepingcomputer.com/feed/", 7.5)
        f_dr = ex.submit(_fetch_text, "https://www.darkreading.com/rss.xml", 7.5)
        f_cisa_adv = ex.submit(_fetch_text, "https://www.cisa.gov/cybersecurity-advisories/all.xml", 7.5)

        rl_raw = f_rl.result()
        feodo_raw = f_feodo.result()
        kev_raw = f_kev.result()
        hacks_raw = f_hacks.result()
        phish_txt = f_phish.result()
        apache_txt = f_apache.result()
        ssh_txt = f_ssh.result()
        brute_txt = f_brute.result()
        thn_xml = f_thn.result()
        bc_xml = f_bc.result()
        dr_xml = f_dr.result()
        cisa_adv_xml = f_cisa_adv.result()

    def _pick_ips(txt: str, limit: int) -> list[str]:
        lines = [ln.strip() for ln in txt.splitlines() if re.match(r"^\d{1,3}(\.\d{1,3}){3}$", ln.strip())]
        if not lines:
            return []
        step = max(1, len(lines) // limit)
        return lines[::step][:limit]

    apache_ips = _pick_ips(apache_txt, 14)
    ssh_ips = _pick_ips(ssh_txt, 14)
    brute_ips = _pick_ips(brute_txt, 12)
    feodo_list = [x for x in (feodo_raw or []) if isinstance(x, dict) and x.get("ip_address")][:15]

    geo_map = _batch_geoip([x["ip_address"] for x in feodo_list] + apache_ips + ssh_ips + brute_ips)

    incidents: list[dict] = []
    feed_status: dict[str, int] = {}

    # 1. CIRCL RansomLook Real Disclosed Ransomware Attacks (+ Gov/Critical Infra Tagging)
    rl_count = 0
    gov_hits = 0
    if isinstance(rl_raw, list):
        for r in rl_raw[:55]:
            if not isinstance(r, dict):
                continue
            victim = str(r.get("post_title") or "").strip()
            group = str(r.get("group_name") or "").strip()
            if not victim or not group:
                continue
            desc = str(r.get("description") or "").strip()[:300]
            dom_m = re.search(r"\b([a-z0-9][a-z0-9-]{1,48}\.(?:gov\.[a-z]{2}|go\.[a-z]{2}|com|org|net|gov|edu|io|co|ai|ph|sg|my|id|th|vn|uk|de|fr|jp|br|au|ca|in|nl|es|it|kr))\b", f"{victim} {desc}", re.I)
            dom = dom_m.group(1) if dom_m else ""
            cc = _infer_cc(f"{victim} {desc}", dom)
            is_gov = bool(GOV_KEYWORDS_RE.search(f"{victim} {desc} {dom}"))
            cat = "GOV / CRITICAL INFRA" if is_gov else "RANSOMWARE GROUPS"
            if is_gov:
                gov_hits += 1
            lat, lon, cname = COUNTRY_COORDS.get(cc, (0.0, 0.0, cc))
            incidents.append({
                "timestamp": str(r.get("discovered") or now_utc)[:24],
                "severity": "CRITICAL",
                "category": cat,
                "attacker": f"Group: {group.upper()}",
                "attacker_ip": "",
                "group": group,
                "country": cc,
                "country_name": cname,
                "target": victim[:84],
                "target_domain": dom,
                "method": "Ransomware Extortion / Data Exfiltration",
                "isp": "Criminal Infrastructure (Investigate Group/Domain)",
                "asn": "Ransomware Syndicate",
                "lat": lat, "lon": lon,
                "motive": _classify_motive(cat, group, desc),
                "details": desc or f"Disclosed ransomware claim by {group} against {victim}.",
                "source": "CIRCL RansomLook (LIVE)",
            })
            rl_count += 1
    feed_status["RansomLook"] = rl_count

    # 2. OpenPhish Real-Time Active Phishing / Scammer / Fraudster Websites
    ph_count = 0
    if phish_txt:
        ph_lines = [ln.strip() for ln in phish_txt.splitlines() if ln.strip().startswith(("http://", "https://"))]
        seen_hosts = set()
        for u in ph_lines:
            if ph_count >= 30:
                break
            try:
                host = (urllib.parse.urlparse(u).hostname or "").lower()
            except Exception:
                continue
            if not host or host in seen_hosts:
                continue
            seen_hosts.add(host)
            cc = _infer_cc(u, host)
            is_gov_phish = bool(GOV_KEYWORDS_RE.search(u))
            cat = "GOV / CRITICAL INFRA" if is_gov_phish else "PHISHING / SCAM SITES"
            lat, lon, cname = COUNTRY_COORDS.get(cc, (0.0, 0.0, cc))
            incidents.append({
                "timestamp": now_utc,
                "severity": "CRITICAL" if is_gov_phish else "HIGH",
                "category": cat,
                "attacker": host,
                "attacker_ip": "",
                "group": "Phishing / Fraud Infrastructure",
                "country": cc,
                "country_name": cname,
                "target": u[:84],
                "target_domain": host,
                "method": "Active Phishing / Credential Theft Website",
                "isp": "Resolve via GOD'S EYE Drawer",
                "asn": "Phishing Host",
                "lat": lat, "lon": lon,
                "motive": "Financial Fraud / Credential Harvesting / Phishing Syndicate",
                "details": f"Live active phishing URL verified by OpenPhish real-time feed: {u}",
                "source": "OpenPhish Live Feed (LIVE)",
            })
            ph_count += 1
    feed_status["OpenPhish"] = ph_count

    # 3. Abuse.ch Feodo Tracker Live Botnet C2 Infrastructure
    feodo_count = 0
    for f in feodo_list:
        ip = str(f.get("ip_address"))
        g = geo_map.get(ip, {})
        cc = str(g.get("countryCode") or f.get("country") or "GLOBAL").upper()
        incidents.append({
            "timestamp": str(f.get("last_online") or f.get("first_seen") or now_utc)[:24],
            "severity": "CRITICAL",
            "category": "BOTNET C2 (FEODO)",
            "attacker": ip,
            "attacker_ip": ip,
            "group": str(f.get("malware") or "Botnet C2"),
            "country": cc,
            "country_name": str(g.get("country") or COUNTRY_COORDS.get(cc, (0, 0, cc))[2]),
            "target": f"Port {f.get('port', 443)} / Global Compromised Hosts",
            "target_domain": "",
            "method": f"Botnet C2 ({f.get('malware', 'Malware')} :{f.get('port', '?')})",
            "isp": str(g.get("isp") or f.get("as_name") or "Unknown ISP"),
            "asn": str(g.get("as") or f.get("as_number") or "N/A"),
            "lat": float(g.get("lat") or 0.0), "lon": float(g.get("lon") or 0.0),
            "city": str(g.get("city") or ""),
            "proxy_hosting": f"Proxy={g.get('proxy', False)} | Hosting={g.get('hosting', False)}",
            "motive": "Botnet Command & Control / Initial Access Broker (IAB)",
            "details": f"Active Feodo Tracker C2 Server | Malware: {f.get('malware')} | Status: {f.get('status')} | Hostname: {f.get('hostname') or 'None'} | First Seen: {f.get('first_seen')}",
            "source": "Abuse.ch Feodo Tracker (LIVE)",
        })
        feodo_count += 1
    feed_status["Feodo C2"] = feodo_count

    # 4. Blocklist.de Real-Time Web Exploit / SSH / Brute-Force Attackers
    bl_count = 0
    for cat_name, method_lbl, sev, ip_arr in [
        ("WEB / APACHE EXPLOITS", "HTTP/Web Server Exploitation (RFI/SQLi/Defacement Probe)", "HIGH", apache_ips),
        ("SSH / BRUTE-FORCE", "SSH Credential Stuffing & Server Intrusion", "MEDIUM", ssh_ips),
        ("SSH / BRUTE-FORCE", "Login Brute-Force / Database & Admin Takeover", "MEDIUM", brute_ips),
    ]:
        for ip in ip_arr:
            g = geo_map.get(ip, {})
            cc = str(g.get("countryCode") or "GLOBAL").upper()
            incidents.append({
                "timestamp": now_utc,
                "severity": sev,
                "category": cat_name,
                "attacker": ip,
                "attacker_ip": ip,
                "group": str(g.get("org") or "Active Intrusion Source"),
                "country": cc,
                "country_name": str(g.get("country") or COUNTRY_COORDS.get(cc, (0, 0, cc))[2]),
                "target": "Global Websites, Servers & Data Centers",
                "target_domain": "",
                "method": method_lbl,
                "isp": str(g.get("isp") or "Unknown ISP"),
                "asn": str(g.get("as") or "N/A"),
                "lat": float(g.get("lat") or 0.0), "lon": float(g.get("lon") or 0.0),
                "city": str(g.get("city") or ""),
                "proxy_hosting": f"Proxy={g.get('proxy', False)} | Hosting={g.get('hosting', False)}",
                "motive": "Automated Intrusion / Web Server Compromise / Credential Harvesting",
                "details": f"Reported live by Blocklist.de Fail2Ban sensors within last 48h. City: {g.get('city', 'N/A')} | Org: {g.get('org', 'N/A')}",
                "source": "Blocklist.de Live Sensors (LIVE)",
            })
            bl_count += 1
    feed_status["Blocklist.de"] = bl_count

    # 5. CISA Known Exploited Vulnerabilities (Actively Exploited in the Wild)
    kev_count = 0
    if isinstance(kev_raw, dict) and isinstance(kev_raw.get("vulnerabilities"), list):
        vulns = sorted(kev_raw["vulnerabilities"], key=lambda v: str(v.get("dateAdded") or ""), reverse=True)[:20]
        for v in vulns:
            cve = str(v.get("cveID") or "")
            rw = str(v.get("knownRansomwareCampaignUse") or "Unknown")
            incidents.append({
                "timestamp": str(v.get("dateAdded") or now_utc),
                "severity": "CRITICAL" if rw == "Known" else "HIGH",
                "category": "CISA EXPLOITED CVEs",
                "attacker": f"Active In-Wild Exploitation ({cve})",
                "attacker_ip": "",
                "group": f"Ransomware Use: {rw}",
                "country": "US",
                "country_name": "United States / Global Gov",
                "target": f"{v.get('vendorProject', '')} {v.get('product', '')}".strip(),
                "target_domain": "",
                "method": f"{cve} — {str(v.get('vulnerabilityName') or '')[:64]}",
                "isp": "CISA Federal Vulnerability Feed",
                "asn": cve,
                "lat": 38.9, "lon": -77.0,
                "motive": "Critical Infrastructure / Zero-Day & N-Day Exploitation",
                "details": f"{v.get('shortDescription', '')}\nRequired Action: {v.get('requiredAction', '')}\nDue Date: {v.get('dueDate', '')}",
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
            ts_str = datetime.datetime.fromtimestamp(ts_int, tz=datetime.timezone.utc).strftime("%Y-%m-%d UTC") if ts_int > 0 else now_utc
            amt = float(h.get("amount") or 0)
            incidents.append({
                "timestamp": ts_str,
                "severity": "CRITICAL" if amt >= 5_000_000 else "HIGH",
                "category": "CRYPTO / DEFI HEISTS",
                "attacker": str(h.get("classification") or "Threat Actor"),
                "attacker_ip": "",
                "group": str(h.get("technique") or "Exploit"),
                "country": "GLOBAL",
                "country_name": "Global Web3",
                "target": str(h.get("name") or "Protocol"),
                "target_domain": "",
                "method": f"{h.get('technique', 'Exploit')} (${amt:,.0f} USD)",
                "isp": ", ".join(h.get("chain") or []) or "Multi-Chain",
                "asn": "Web3 / Blockchain",
                "lat": 0.0, "lon": 0.0,
                "motive": "Cryptocurrency Theft / Smart-Contract Exploitation",
                "details": f"Target: {h.get('name')} | Amount: ${amt:,.0f} | Technique: {h.get('technique')} | Classification: {h.get('classification')} | Source: {h.get('source', '')}",
                "source": "DeFiLlama Hacks DB (LIVE)",
            })
            hack_count += 1
    feed_status["DeFi Heists"] = hack_count

    # 7. Real-Time Cyber Warfare, Government Advisories & Threat News RSS
    news_items: list[dict] = []
    cisa_adv_count = 0
    for src_lbl, xml_txt, max_n in [
        ("CISA Gov Advisory", cisa_adv_xml, 8),
        ("The Hacker News", thn_xml, 10),
        ("BleepingComputer", bc_xml, 10),
        ("DarkReading", dr_xml, 8),
    ]:
        if not xml_txt:
            continue
        try:
            items_parsed = []
            try:
                root = ET.fromstring(xml_txt.encode("utf-8", "ignore"))
                for item in root.findall(".//item")[:max_n]:
                    items_parsed.append((
                        (item.findtext("title") or "").strip(),
                        (item.findtext("link") or "").strip(),
                        (item.findtext("pubDate") or "").strip()[:26],
                        re.sub(r"<[^>]+>", " ", (item.findtext("description") or "")).strip()[:280],
                    ))
            except Exception:
                # Handles multi-MB RSS feeds cleanly (e.g. CISA 2.9MB all.xml truncated cleanly at 2.5MB)
                for m in re.finditer(r"<item\b[^>]*>(.*?)</item>", xml_txt[:180000], re.S | re.I):
                    blk = m.group(1)
                    t_m = re.search(r"<title[^>]*>(?:<!\[CDATA\[)?(.*?)(?:\]\]>)?</title>", blk, re.S | re.I)
                    l_m = re.search(r"<link[^>]*>(.*?)</link>", blk, re.S | re.I)
                    p_m = re.search(r"<pubDate[^>]*>(.*?)</pubDate>", blk, re.S | re.I)
                    d_m = re.search(r"<description[^>]*>(?:<!\[CDATA\[)?(.*?)(?:\]\]>)?</description>", blk, re.S | re.I)
                    t_s = re.sub(r"<[^>]+>", "", t_m.group(1)).strip() if t_m else ""
                    if t_s:
                        items_parsed.append((
                            t_s,
                            (l_m.group(1).strip() if l_m else ""),
                            (p_m.group(1).strip()[:26] if p_m else ""),
                            re.sub(r"<[^>]+>", " ", (d_m.group(1) if d_m else "")).strip()[:280],
                        ))
                    if len(items_parsed) >= max_n:
                        break
            for title, link, pub, desc in items_parsed[:max_n]:
                if not title:
                    continue
                news_items.append({"source": src_lbl, "title": title, "link": link, "pubDate": pub, "summary": desc})
                if src_lbl == "CISA Gov Advisory":
                    incidents.append({
                        "timestamp": pub or now_utc,
                        "severity": "HIGH",
                        "category": "CISA GOV ADVISORIES",
                        "attacker": "Threat Advisory / Nation-State / APT",
                        "attacker_ip": "",
                        "group": "CISA Alert",
                        "country": "US",
                        "country_name": "Global Gov / CISA",
                        "target": title[:84],
                        "target_domain": "cisa.gov",
                        "method": "Official Government Cybersecurity Advisory",
                        "isp": "CISA.gov",
                        "asn": "Advisory",
                        "lat": 38.9, "lon": -77.0,
                        "motive": "Critical Infrastructure Defense / APT Threat Intelligence",
                        "details": f"{title}\n{desc}\nURL: {link}",
                        "source": "CISA Official Advisories (LIVE)",
                    })
                    cisa_adv_count += 1
        except Exception:
            pass
    feed_status["CISA Advisories"] = cisa_adv_count
    feed_status["Live News"] = len(news_items)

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
        elif isinstance(obj, str) and "@" in obj and "." in obj and len(obj) < 90:
            m = re.search(r"[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}", obj)
            if m and m.group(0).lower() not in emails:
                emails.append(m.group(0).lower())
    _walk(rdap_dict)
    prioritized = [e for e in emails if any(k in e for k in ("abuse", "security", "cert", "noc", "legal"))]
    return ", ".join((prioritized or emails)[:4]) or "Query RIR WHOIS / ARIN / APNIC / RIPE"


def run_deep_passive_investigation(inc: dict) -> dict:
    """
    100% REAL, ZERO-CONTACT LAWFUL PASSIVE OSINT & ATTRIBUTION ENGINE:
      - IP Geo/GPS/ISP/ASN/Proxy/Hosting (ipwho.is)
      - Reverse PTR DNS Lookup & Human-Readable Forensic Explanation
      - Shodan InternetDB Open Ports / CVEs / CPEs / Hostnames (passive)
      - Tor Exit Relay Check (onionoo.torproject.org)
      - RIR RDAP Abuse Registry + Abuse Contact Email Extraction (rdap.org)
      - CIRCL RansomLook Live Threat-Group Profile Lookup (for ransomware/hacktivist groups)
      - Behind-Cloudflare / CDN Passive Origin Leads (DNS A/MX/TXT/SPF/DMARC + crt.sh SANs)
    """
    ip = str(inc.get("attacker_ip") or "").strip()
    dom = str(inc.get("target_domain") or "").strip()
    grp = str(inc.get("group") or "").strip()
    if not ip and dom:
        try:
            ip = socket.gethostbyname(dom)
        except Exception:
            ip = ""

    report: dict = {
        "investigated_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC"),
        "incident": inc,
        "resolved_ip": ip,
        "target_domain": dom,
        "geo": {},
        "ptr": "No Reverse PTR Record (ISP/hosting provider has not assigned an rDNS hostname — common on disposable VPS/botnet/proxy nodes)",
        "shodan": {},
        "tor_exit": False,
        "rdap_summary": "",
        "abuse_contacts": "Query RIR WHOIS / APNIC / ARIN / RIPE",
        "group_intel": {},
        "dns_records": {},
        "crt_subdomains": [],
        "http_headers": {},
        "cdn_waf_detected": "None / Direct Origin",
        "motive": inc.get("motive") or _classify_motive(inc.get("category", ""), grp, inc.get("details", "")),
    }

    def _job_geo():
        return _fetch_json(f"https://ipwho.is/{urllib.parse.quote(ip)}", 6.5) if ip else {}

    def _job_ptr():
        if not ip:
            return ""
        try:
            return socket.gethostbyaddr(ip)[0]
        except Exception:
            return ""

    def _job_shodan():
        return _fetch_json(f"https://internetdb.shodan.io/{urllib.parse.quote(ip)}", 6.0) if ip else {}

    def _job_tor():
        if not ip:
            return False
        d = _fetch_json(f"https://onionoo.torproject.org/summary?search={urllib.parse.quote(ip)}", 6.0)
        return bool(d and (d.get("relays") or d.get("bridges")))

    def _job_rdap():
        if not ip:
            return "", "N/A"
        d = _fetch_json(f"https://rdap.org/ip/{urllib.parse.quote(ip)}", 6.5)
        if not isinstance(d, dict):
            return "", "Query RIR WHOIS"
        summ = f"Handle: {d.get('handle', 'N/A')} | Name: {d.get('name', 'N/A')} | Range: {d.get('startAddress', '')} - {d.get('endAddress', '')} | Country: {d.get('country', 'N/A')}"
        return summ, _extract_rdap_abuse(d)

    def _job_group():
        if not grp or any(x in grp.lower() for x in ("unknown", "active", "botnet", "ransomware use", "phishing", "cisa")):
            return {}
        slug = re.sub(r"[^a-z0-9._-]", "", grp.lower())
        if not slug:
            return {}
        d = _fetch_json(f"https://www.ransomlook.io/api/group/{urllib.parse.quote(slug)}", 6.5)
        return d if isinstance(d, dict) else {}

    def _job_dns():
        if not dom:
            return {}
        rec = {}
        for rtype in ("A", "MX", "TXT", "NS"):
            d = _fetch_json(f"https://dns.google/resolve?name={urllib.parse.quote(dom)}&type={rtype}", 5.5)
            ans = [a.get("data", "") for a in (d or {}).get("Answer", []) if isinstance(a, dict)]
            if ans:
                rec[rtype] = ans[:8]
        return rec

    def _job_crt():
        if not dom:
            return []
        d = _fetch_json(f"https://crt.sh/?q=%25.{urllib.parse.quote(dom)}&output=json", 7.0)
        if not isinstance(d, list):
            return []
        subs = set()
        for row in d[:60]:
            for nm in str(row.get("name_value") or "").splitlines():
                nm = nm.strip().lower().lstrip("*.")
                if nm and dom.lower() in nm:
                    subs.add(nm)
        return sorted(subs)[:20]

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

    with concurrent.futures.ThreadPoolExecutor(max_workers=9) as ex:
        fg = ex.submit(_job_geo)
        fp = ex.submit(_job_ptr)
        fs = ex.submit(_job_shodan)
        ft = ex.submit(_job_tor)
        fr = ex.submit(_job_rdap)
        fgrp = ex.submit(_job_group)
        fd = ex.submit(_job_dns)
        fc = ex.submit(_job_crt)
        fh = ex.submit(_job_http)

        report["geo"] = fg.result() or {}
        ptr = fp.result()
        if ptr:
            report["ptr"] = ptr
        report["shodan"] = fs.result() or {}
        report["tor_exit"] = bool(ft.result())
        rdap_s, abuse_e = fr.result()
        report["rdap_summary"] = rdap_s or "RIR RDAP unavailable"
        report["abuse_contacts"] = abuse_e
        report["group_intel"] = fgrp.result() or {}
        report["dns_records"] = fd.result() or {}
        report["crt_subdomains"] = fc.result() or []
        hdrs = fh.result() or {}
        report["http_headers"] = {
            k: hdrs[k]
            for k in ("server", "cf-ray", "x-powered-by", "via", "strict-transport-security", "content-security-policy")
            if k in hdrs
        }

    srv = str(report["http_headers"].get("server") or "").lower()
    org = str((report["geo"].get("connection") or {}).get("org") or (report["geo"].get("connection") or {}).get("isp") or "").lower()
    if "cloudflare" in srv or "cf-ray" in report["http_headers"] or "cloudflare" in org:
        report["cdn_waf_detected"] = "Cloudflare Edge Proxy / WAF (Check passive MX/SPF TXT & crt.sh SANs below + Law Enforcement Preservation to lawenforcement@cloudflare.com)"
    elif "akamai" in srv or "akamai" in org:
        report["cdn_waf_detected"] = "Akamai Edge CDN / WAF"
    elif "fastly" in srv or "fastly" in org:
        report["cdn_waf_detected"] = "Fastly CDN"
    elif "cloudfront" in srv or "amazon" in org:
        report["cdn_waf_detected"] = "AWS CloudFront / Amazon Data Center"

    return report


def format_investigation_text(rep: dict) -> str:
    inc = rep.get("incident") or {}
    geo = rep.get("geo") or {}
    conn = geo.get("connection") or {}
    sh = rep.get("shodan") or {}
    dns = rep.get("dns_records") or {}
    hdrs = rep.get("http_headers") or {}
    subs = rep.get("crt_subdomains") or []
    gi = rep.get("group_intel") or {}

    lat = geo.get("latitude", inc.get("lat", 0.0))
    lon = geo.get("longitude", inc.get("lon", 0.0))
    lines = [
        "========================================================================",
        f"  CYBERDECK OS v{APP_VERSION} // GOD'S EYE PASSIVE OSINT & ATTRIBUTION DOSSIER",
        f"  WhiteHatDev | FuturisticSoftwares  •  {rep.get('investigated_utc')}",
        "========================================================================",
        f"  SOURCE FEED      : {inc.get('source', 'Live CTI')}",
        f"  INCIDENT TIME    : {inc.get('timestamp', 'N/A')}",
        f"  SEVERITY / CAT   : {inc.get('severity', 'HIGH')}  //  {inc.get('category', 'N/A')}",
        f"  ATTACKER / GROUP : {inc.get('attacker', 'N/A')}  ({inc.get('group', 'N/A')})",
        f"  PROBABLE MOTIVE  : {rep.get('motive', 'N/A')}",
        f"  TARGET           : {inc.get('target', 'N/A')}  {('[' + rep['target_domain'] + ']') if rep.get('target_domain') else ''}",
        f"  ATTACK METHOD    : {inc.get('method', 'N/A')}",
        "",
        "[1] REAL INFRASTRUCTURE, GEO-LOCATION, GPS & ISP ATTRIBUTION",
        f"  Resolved IP      : {rep.get('resolved_ip') or 'Domain/CVE Incident (No direct attacker IP disclosed in feed)'}",
        f"  Reverse PTR      : {rep.get('ptr')}",
        f"  Geo Location     : {geo.get('city', inc.get('city', 'N/A'))}, {geo.get('region', '')}, {geo.get('country', inc.get('country_name', 'N/A'))} ({geo.get('country_code', inc.get('country', 'N/A'))})",
        f"  GPS Coordinates  : LAT {lat}  |  LON {lon}",
        f"  ISP / DataCenter : {conn.get('isp', inc.get('isp', 'N/A'))}  |  Org: {conn.get('org', 'N/A')}",
        f"  ASN              : AS{conn.get('asn', '')}  ({inc.get('asn', 'N/A')})",
        f"  Tor Exit Node    : {'YES — ACTIVE TOR RELAY' if rep.get('tor_exit') else 'NO (Direct / VPS / ISP / VPN / Proxy)'}",
        f"  Proxy / Hosting  : {inc.get('proxy_hosting', 'Inspect RDAP & Shodan below')}",
        f"  RIR RDAP Record  : {rep.get('rdap_summary')}",
        f"  Abuse Contacts   : {rep.get('abuse_contacts')}",
        "",
        "[2] SHODAN INTERNETDB PASSIVE PORT, SERVICE & VULNERABILITY PROFILE",
        f"  Open Ports       : {', '.join(str(p) for p in (sh.get('ports') or [])) or 'None indexed'}",
        f"  Hostnames        : {', '.join(sh.get('hostnames') or []) or 'None'}",
        f"  Known CVEs       : {', '.join((sh.get('vulns') or [])[:12]) or 'None indexed'}",
        f"  Tags / Services  : {', '.join(sh.get('tags') or []) or 'None'}",
        "",
        "[3] BEHIND-CLOUDFLARE / VPN PASSIVE ORIGIN LEADS (DNS + CRT.SH)",
        f"  CDN / WAF Layer  : {rep.get('cdn_waf_detected')}",
        f"  HTTP Headers     : {json.dumps(hdrs) if hdrs else 'No HTTP HEAD response'}",
        f"  DNS A/MX/TXT/NS  : {json.dumps(dns) if dns else 'No domain DNS records'}",
        f"  crt.sh Subdomains: {', '.join(subs[:12]) if subs else 'None discovered'}",
    ]
    if gi:
        meta_desc = str(gi.get("meta") or "Disclosed Threat Actor Profile")[:320]
        locs = gi.get("locations") or []
        lines += [
            "",
            "[4] CIRCL RANSOMLOOK LIVE THREAT-ACTOR / GROUP INTELLIGENCE",
            f"  Group Profile    : {meta_desc}",
            f"  Tracked Nodes    : {len(locs)} known leak/infrastructure endpoints tracked by CIRCL",
        ]
    lines += [
        "",
        "[5] LAWFUL UNMASKING NEXT STEPS (FOR AUTHORIZED POLICE / CERT TEAMS)",
        "  • Passive Origin Correlation: Inspect MX/SPF TXT IPs & crt.sh subdomains above for unproxied origin hosts.",
        "  • Formal Subpoena / Preservation: True subscriber KYC behind commercial VPNs or Cloudflare requires",
        "    a formal Law Enforcement Preservation Request citing exact UTC timestamp, IP, ASN & CF-Ray ID.",
        f"  • Primary Abuse Desk: {rep.get('abuse_contacts')}",
        "  • Philippine Authorities: PNP-ACG (acg@pnp.gov.ph) | NBI-CCD (ccd@nbi.gov.ph) | DICT-CERT (cert-ph@dict.gov.ph)",
        "",
        "[6] RAW INCIDENT SUMMARY",
        f"  {inc.get('details', '')}",
        "========================================================================",
    ]
    return "\n".join(lines)


def format_police_preservation_letter(rep: dict) -> str:
    inc = rep.get("incident") or {}
    geo = rep.get("geo") or {}
    conn = geo.get("connection") or {}
    hdrs = rep.get("http_headers") or {}
    ts_now = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC")
    body = f"""========================================================================
  FORMAL CYBER INCIDENT & EVIDENCE PRESERVATION REFERRAL (LAWFUL USE)
  Generated by CyberDeckOS v{APP_VERSION} — WhiteHatDev | FuturisticSoftwares
  Report UTC Timestamp : {ts_now}
========================================================================

TO:
  • Philippine National Police — Anti-Cybercrime Group (PNP-ACG) : acg@pnp.gov.ph
  • National Bureau of Investigation — Cybercrime Division (NBI-CCD) : ccd@nbi.gov.ph
  • DICT Cybersecurity Bureau / NCERT-PH (CERT-PH) : cert-ph@dict.gov.ph
  • Upstream Provider / CDN / VPN Abuse Desk : {rep.get('abuse_contacts')}
  • Cloudflare Law Enforcement (if CF-proxied) : lawenforcement@cloudflare.com

SUBJECT:
  URGENT DATA PRESERVATION & ATTRIBUTION REQUEST — {inc.get('category', 'CYBER INCIDENT')}
  Observed Indicator: {rep.get('resolved_ip') or rep.get('target_domain') or inc.get('attacker')}

1. INCIDENT SUMMARY & TIMELINE (UTC)
   - Incident Timestamp   : {inc.get('timestamp', ts_now)}
   - Feed / Evidence Src  : {inc.get('source', 'Real-Time Public CTI / Health Monitor')}
   - Severity             : {inc.get('severity', 'HIGH')}
   - Threat Category      : {inc.get('category', 'N/A')}
   - Target / Victim      : {inc.get('target', 'N/A')} {('(' + rep['target_domain'] + ')') if rep.get('target_domain') else ''}
   - Attack Method / TTP  : {inc.get('method', 'N/A')}
   - Suspected Group      : {inc.get('attacker', 'N/A')} ({inc.get('group', 'N/A')})
   - Assessed Motive      : {rep.get('motive', 'N/A')}

2. OBSERVED NETWORK & INFRASTRUCTURE INDICATORS
   - Observed Public IP   : {rep.get('resolved_ip') or 'N/A'}
   - Reverse PTR (rDNS)   : {rep.get('ptr')}
   - ASN / ISP / Org      : AS{conn.get('asn', '')} | {conn.get('isp', inc.get('isp', 'N/A'))} | {conn.get('org', 'N/A')}
   - Geo / GPS Estimate   : {geo.get('city', 'N/A')}, {geo.get('country', inc.get('country_name', 'N/A'))} (LAT {geo.get('latitude', inc.get('lat', 0.0))}, LON {geo.get('longitude', inc.get('lon', 0.0))})
   - Tor Exit Node        : {'YES' if rep.get('tor_exit') else 'NO'}
   - CDN / WAF Layer      : {rep.get('cdn_waf_detected')}
   - CF-Ray / Server Hdr  : {hdrs.get('cf-ray', 'N/A')} / {hdrs.get('server', 'N/A')}
   - RIR RDAP Block       : {rep.get('rdap_summary')}

3. REQUESTED LAWFUL PRESERVATION & SUBSCRIBER ATTRIBUTION
   Pursuant to Republic Act No. 10175 (Cybercrime Prevention Act of 2012) and
   applicable international MLAT / Budapest Convention channels, we respectfully
   request preservation of subscriber registration, billing/KYC records, origin
   server IP mappings, and connection timestamps (+/- 24 hours around the UTC
   window above) associated with the observed indicator pending formal court
   warrant / subpoena issuance by authorized law enforcement.

4. PASSIVE OSINT SUPPORTING ARTIFACTS
   - DNS Records          : {json.dumps(rep.get('dns_records') or {})}
   - crt.sh Subdomains    : {', '.join((rep.get('crt_subdomains') or [])[:10]) or 'None'}
   - Shodan Ports / CVEs  : {json.dumps(rep.get('shodan') or {})}
   - Incident Notes       : {inc.get('details', '')}
========================================================================
"""
    digest = hashlib.sha256(body.encode("utf-8")).hexdigest()
    return body + f"SHA-256 CHAIN-OF-CUSTODY SEAL: {digest}\n"


def launch_gui():
    from PyQt6.QtCore import Qt, QThread, QTimer, pyqtSignal
    from PyQt6.QtGui import QColor, QIcon
    from PyQt6.QtWidgets import (
        QApplication, QDialog, QHBoxLayout, QHeaderView, QLabel, QLineEdit,
        QListWidget, QListWidgetItem, QMainWindow, QMessageBox, QPushButton,
        QSplitter, QTabWidget, QTableWidget, QTableWidgetItem, QTextEdit,
        QVBoxLayout, QWidget,
    )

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
            self.setWindowTitle(f"GOD'S EYE INVESTIGATOR // {inc.get('attacker', '')} -> {inc.get('target', '')}")
            self.resize(900, 610)
            self.setStyleSheet("""
                QDialog, QWidget { background: #02070d; color: #d8eef5; font-family: 'JetBrains Mono', monospace; font-size: 11px; }
                QTextEdit { background: #030b14; border: 1px solid #4ec2da; color: #d8eef5; padding: 8px; }
                QPushButton { background: #081e2c; border: 1px solid #4ec2da; color: #d8eef5; padding: 6px 11px; font-weight: bold; }
                QPushButton:hover { background: #10374c; color: #ffffff; }
            """)
            lay = QVBoxLayout(self)
            self.hdr = QLabel(f"⚡ LAWFUL PASSIVE OSINT & ATTRIBUTION SCAN RUNNING :: {inc.get('attacker')} [{inc.get('country')}] — {inc.get('method')}")
            self.hdr.setWordWrap(True)
            self.hdr.setStyleSheet("padding: 8px; background: #081f2d; border: 1px solid #4ec2da; color: #76e0c6; font-weight: bold;")
            lay.addWidget(self.hdr)

            self.out = QTextEdit()
            self.out.setReadOnly(True)
            self.out.setPlainText("Running live passive attribution (ipwho.is, PTR, Shodan InternetDB, Tor Onionoo, RDAP Abuse Desk, RansomLook Group Profile, DNS/MX/SPF, crt.sh SANs, WAF Fingerprint)...")
            lay.addWidget(self.out, 1)

            btns = QHBoxLayout()
            b_map = QPushButton("🗺 CYBERWORLD 3D MAP")
            b_map.clicked.connect(self.open_in_3d_map)
            b_exp = QPushButton("📄 EXPORT SHA-256 DOSSIER")
            b_exp.clicked.connect(self.export_dossier)
            b_le = QPushButton("⚖️ GENERATE POLICE / CERT REPORT (PNP-ACG / NBI / DICT)")
            b_le.setStyleSheet("background:#132a1f; border:1px solid #76e0c6; color:#76e0c6;")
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
            self.hdr.setText(f"✓ ATTRIBUTION SCAN COMPLETE :: {rep.get('resolved_ip') or rep.get('target_domain') or self.inc.get('attacker')}  |  Abuse: {rep.get('abuse_contacts')}  |  {rep.get('investigated_utc')}")
            self.out.setPlainText(format_investigation_text(rep))

        def open_in_3d_map(self):
            geo = (self.report or {}).get("geo") or {}
            lat = geo.get("latitude", self.inc.get("lat", 0.0))
            lon = geo.get("longitude", self.inc.get("lon", 0.0))
            ip = (self.report or {}).get("resolved_ip") or self.inc.get("attacker_ip") or ""
            for cmd in (["/usr/local/bin/cyberworld-3d", f"--lat={lat}", f"--lon={lon}", f"--ip={ip}"], ["/usr/local/bin/cyberbrowser", f"https://futuristicsoftwares.github.io/?world=1&lat={lat}&lon={lon}"]):
                if os.path.exists(cmd[0]):
                    subprocess.Popen(cmd, stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
                    return
            QMessageBox.information(self, "Coordinates Locked", f"Traced Coordinates: LAT {lat}, LON {lon}\nIP: {ip}\nOpen 03 CyberWorld 3D to fly directly to this coordinate.")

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
            QMessageBox.information(self, "SHA-256 Dossier Exported", f"Saved tamper-proof CERT forensic report:\n{md_p}\n{js_p}\nSHA-256: {digest[:24]}...")

        def export_police_report(self):
            if not self.report:
                return
            out_dir = Path.home() / "CyberDeck-Incidents"
            out_dir.mkdir(parents=True, exist_ok=True)
            letter = format_police_preservation_letter(self.report)
            ts_slug = datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%d_%H%M%S")
            p = out_dir / f"POLICE_CERT_PRESERVATION_{ts_slug}.txt"
            p.write_text(letter, encoding="utf-8")
            self.out.setPlainText(letter)
            QMessageBox.information(self, "Police / CERT Preservation Report Ready", f"Saved formal Law-Enforcement Preservation & Attribution Report:\n{p}\n\nReady to submit to PNP-ACG, NBI-CCD, DICT-CERT & Provider Abuse Desks.")

    app = QApplication(sys.argv)
    app.setDesktopFileName("cyberdeck-live-attacks")
    for ic in ("/usr/share/pixmaps/cyberdeckos-logo.png", "/usr/share/icons/hicolor/scalable/apps/cyberdeckos-logo.svg"):
        if os.path.isfile(ic):
            app.setWindowIcon(QIcon(ic))
            break

    win = QMainWindow()
    win.setWindowIcon(app.windowIcon())
    win.setWindowTitle(f"36 Live Cyber Attacks & Incidents v{APP_VERSION} // Global & SEA Gov Cyber Warfare SOC — WhiteHatDev")
    win.resize(1240, 720)
    win.setMinimumSize(880, 540)
    win.setStyleSheet("""
        QMainWindow, QWidget { background: #02060b; color: #d8eef5; font-family: 'JetBrains Mono', monospace; font-size: 11px; }
        QTabWidget::pane { border: 1px solid #245a6e; background: #02070d; }
        QTabBar::tab { background: #061420; color: #9ecbd8; padding: 7px 14px; border: 1px solid #1e4d5e; margin-right: 3px; font-weight: bold; }
        QTabBar::tab:selected { background: #0b2a3c; color: #76e0c6; border-color: #4ec2da; }
        QListWidget, QTableWidget, QTextEdit { background: #030b14; border: 1px solid #245a6e; color: #d8eef5; gridline-color: #12313f; }
        QHeaderView::section { background: #081e2c; color: #4ec2da; border: 1px solid #1e4d5e; padding: 5px; font-weight: bold; }
        QPushButton { background: #081e2c; border: 1px solid #4ec2da; color: #d8eef5; padding: 5px 10px; font-weight: bold; }
        QPushButton:hover { background: #10374c; color: #ffffff; }
        QLineEdit { background: #04101a; border: 1px solid #2a6a80; color: #d8eef5; padding: 5px 8px; }
    """)

    tabs = QTabWidget()

    # =========================================================================
    # TAB 1: GLOBAL & SEA LIVE CYBER ATTACKS (4-COLUMN SEPARATED SOC)
    # =========================================================================
    tab_soc = QWidget()
    soc_lay = QVBoxLayout(tab_soc)
    soc_lay.setContentsMargins(6, 6, 6, 6)
    soc_lay.setSpacing(6)

    top_bar = QHBoxLayout()
    status_lbl = QLabel("● SYNCING LIVE REAL-TIME CYBER WARFARE & INCIDENT FEEDS (ZERO SIMULATED DATA)...")
    status_lbl.setStyleSheet("padding: 7px 10px; background: #071b27; border: 1px solid #4ec2da; color: #76e0c6; font-weight: bold;")
    search_in = QLineEdit()
    search_in.setPlaceholderText("Filter live attacks by IP, ransomware group, .gov.ph, SEA, country, CVE, ISP...")
    btn_ph = QPushButton("🇵🇭 PH")
    btn_sea = QPushButton("🌏 SE ASIA")
    btn_gov = QPushButton("🏛️ GOV")
    btn_all = QPushButton("ALL")
    btn_ref = QPushButton("↻ REFRESH LIVE")
    top_bar.addWidget(status_lbl, 3)
    top_bar.addWidget(search_in, 1)
    for b in (btn_ph, btn_sea, btn_gov, btn_all, btn_ref):
        top_bar.addWidget(b)
    soc_lay.addLayout(top_bar)

    split = QSplitter(Qt.Orientation.Horizontal)
    soc_lay.addWidget(split, 1)

    col_cc = QWidget()
    cc_lay = QVBoxLayout(col_cc)
    cc_lay.setContentsMargins(0, 0, 0, 0)
    cc_lay.addWidget(QLabel("COUNTRIES (LIVE)"))
    list_cc = QListWidget()
    cc_lay.addWidget(list_cc)
    split.addWidget(col_cc)

    col_cat = QWidget()
    cat_lay = QVBoxLayout(col_cat)
    cat_lay.setContentsMargins(0, 0, 0, 0)
    cat_lay.addWidget(QLabel("CATEGORIES (LIVE)"))
    list_cat = QListWidget()
    cat_lay.addWidget(list_cat)
    split.addWidget(col_cat)

    col_tbl = QWidget()
    tbl_lay = QVBoxLayout(col_tbl)
    tbl_lay.setContentsMargins(0, 0, 0, 0)
    tbl = QTableWidget(0, 8)
    tbl.setHorizontalHeaderLabels(["UTC TIME", "SEV", "CATEGORY", "ATTACKER / IP / GROUP", "CC", "TARGET / DOMAIN", "METHOD / ISP", "ACTION"])
    tbl.horizontalHeader().setSectionResizeMode(QHeaderView.ResizeMode.Interactive)
    tbl.horizontalHeader().setStretchLastSection(True)
    tbl.setSelectionBehavior(QTableWidget.SelectionBehavior.SelectRows)
    tbl.setEditTriggers(QTableWidget.EditTrigger.NoEditTriggers)
    tbl_lay.addWidget(tbl)
    split.addWidget(col_tbl)

    col_news = QWidget()
    news_lay = QVBoxLayout(col_news)
    news_lay.setContentsMargins(0, 0, 0, 0)
    news_lay.addWidget(QLabel("LIVE CYBER WARFARE & GOV NEWS"))
    news_view = QTextEdit()
    news_view.setReadOnly(True)
    news_lay.addWidget(news_view)
    split.addWidget(col_news)
    split.setSizes([135, 175, 650, 265])

    tabs.addTab(tab_soc, "🌐 LIVE GLOBAL CYBER ATTACKS (SOC)")

    # =========================================================================
    # TAB 2: SE ASIA (PHILIPPINES .GOV.PH) & GLOBAL GOV PORTAL MONITOR
    # =========================================================================
    tab_gov = QWidget()
    gov_lay = QVBoxLayout(tab_gov)
    gov_lay.setContentsMargins(6, 6, 6, 6)
    gov_lay.setSpacing(6)

    gov_bar = QHBoxLayout()
    gov_status_lbl = QLabel("● PASSIVE READ-ONLY MONITOR: PHILIPPINES (.GOV.PH), ASEAN SOUTHEAST ASIA & GLOBAL GOVERNMENT PORTALS")
    gov_status_lbl.setStyleSheet("padding: 7px 10px; background: #071b27; border: 1px solid #4ec2da; color: #76e0c6; font-weight: bold;")
    custom_gov_in = QLineEdit()
    custom_gov_in.setPlaceholderText("Add custom .gov.ph / ASEAN / agency URL to monitor (e.g. https://lto.gov.ph)")
    btn_add_gov = QPushButton("+ CHECK PORTAL")
    btn_gov_ref = QPushButton("↻ SCAN ALL GOV PORTALS")
    gov_bar.addWidget(gov_status_lbl, 2)
    gov_bar.addWidget(custom_gov_in, 1)
    gov_bar.addWidget(btn_add_gov)
    gov_bar.addWidget(btn_gov_ref)
    gov_lay.addLayout(gov_bar)

    gov_tbl = QTableWidget(0, 9)
    gov_tbl.setHorizontalHeaderLabels(["CC", "AGENCY / PORTAL", "DOMAIN", "IPv4", "HTTP", "LATENCY", "WAF / SERVER", "LIVE STATUS & DEFACEMENT CHECK", "ACTION"])
    gov_tbl.horizontalHeader().setSectionResizeMode(QHeaderView.ResizeMode.Interactive)
    gov_tbl.horizontalHeader().setStretchLastSection(True)
    gov_tbl.setSelectionBehavior(QTableWidget.SelectionBehavior.SelectRows)
    gov_tbl.setEditTriggers(QTableWidget.EditTrigger.NoEditTriggers)
    gov_lay.addWidget(gov_tbl, 1)

    tabs.addTab(tab_gov, "🇵🇭 SE ASIA & GLOBAL GOV MONITOR (DEFACEMENT & STATUS)")

    # =========================================================================
    # TAB 3: LAWFUL ATTRIBUTION & POLICE / CERT REPORTING PLAYBOOK
    # =========================================================================
    tab_law = QWidget()
    law_lay = QVBoxLayout(tab_law)
    law_txt = QTextEdit()
    law_txt.setReadOnly(True)
    law_txt.setPlainText("""========================================================================
  CYBERDECK OS v3.5.0 // LAWFUL ATTRIBUTION & POLICE / CERT PLAYBOOK
  WhiteHatDev | FuturisticSoftwares — Protect the People. Protect the Grid.
========================================================================

1. HOW LAWFUL ATTRIBUTION WORKS BEHIND VPNs, PROXIES & CLOUDFLARE
   No ethical or legal tool can break commercial VPN encryption or Cloudflare
   without server-side cooperation. Authorized white-hat investigators and
   government CERT teams unmask cyber-criminals lawfully using TWO stages:

   STAGE A — AUTOMATED PASSIVE OSINT (BUILT INTO EVERY 'SCAN / INVESTIGATE' BUTTON)
   • DNS / MX / SPF / TXT Origin Leads: Checks dns.google for mail servers or
     SPF IP blocks that reveal an attacker's unproxied origin server IP.
   • Certificate Transparency Logs (crt.sh): Discovers historical subdomains &
     SSL SAN certificates that often expose staging/origin servers.
   • Shodan InternetDB & Reverse PTR: Identifies open services, CVEs, VPS hosts,
     and reverse DNS patterns without sending intrusive scan packets.
   • Tor Onionoo & Threat-Actor Dossiers: Verifies Tor relays and pulls live
     CIRCL RansomLook profiles for ransomware syndicates & hacktivist groups.
   • RIR RDAP Abuse Extraction: Automatically finds the exact hosting/VPN/CDN
     Abuse Contact email (abuse@...) for formal preservation requests.

   STAGE B — FORMAL LAW ENFORCEMENT SUBPOENA & PRESERVATION (1-CLICK EXPORT)
   • Click "GENERATE POLICE / CERT REPORT" inside any GOD'S EYE drawer.
   • CyberDeckOS generates a SHA-256 chain-of-custody Legal Preservation &
     Attribution Report formatted under RA 10175 (PH Cybercrime Prevention Act)
     & Budapest Convention channels with exact UTC timestamps, IP, ASN, CF-Ray,
     and RDAP Abuse Contacts so authorized agencies can lawfully subpoena real
     subscriber KYC/billing/connection logs from VPN, ISP, or CDN providers.

2. OFFICIAL PHILIPPINE & INTERNATIONAL CYBERCRIME REPORTING CONTACTS
   • PNP Anti-Cybercrime Group (PNP-ACG)     : acg@pnp.gov.ph  | https://acg.pnp.gov.ph
   • NBI Cybercrime Division (NBI-CCD)       : ccd@nbi.gov.ph  | https://www.nbi.gov.ph
   • DICT Cybersecurity Bureau / CERT-PH     : cert-ph@dict.gov.ph | https://dict.gov.ph
   • Cloudflare Law Enforcement Portal       : lawenforcement@cloudflare.com
   • CISA / US-CERT / INTERPOL Cybercrime    : https://www.cisa.gov/report
========================================================================
""")
    law_lay.addWidget(law_txt)
    tabs.addTab(tab_law, "⚖️ LAWFUL UNMASKING & POLICE / CERT REPORTING")

    state = {"all": [], "cc": "ALL", "cat": "ALL", "sea_only": False, "gov_only": False, "extra_govs": [], "worker": None, "gov_worker": None}

    def open_investigator(inc: dict):
        dlg = IncidentInvestigatorDialog(win, inc)
        dlg.show()

    def render_table():
        q = search_in.text().strip().lower()
        rows = []
        for inc in state["all"]:
            if state["sea_only"] and inc["country"] not in SEA_CODES:
                continue
            if state["gov_only"] and inc["category"] not in ("GOV / CRITICAL INFRA", "CISA GOV ADVISORIES"):
                continue
            if state["cc"] != "ALL" and inc["country"] != state["cc"]:
                continue
            if state["cat"] != "ALL" and inc["category"] != state["cat"]:
                continue
            if q and q not in json.dumps(inc).lower():
                continue
            rows.append(inc)
        tbl.setRowCount(len(rows))
        for r_idx, inc in enumerate(rows):
            vals = [
                inc["timestamp"], inc["severity"], inc["category"],
                inc["attacker"], inc["country"], inc["target"],
                f"{inc['method']} | {inc['isp']}",
            ]
            for c_idx, v in enumerate(vals):
                it = QTableWidgetItem(str(v))
                if c_idx == 1:
                    if v == "CRITICAL":
                        it.setForeground(QColor("#e04444"))
                    elif v == "HIGH":
                        it.setForeground(QColor("#f59e0b"))
                    else:
                        it.setForeground(QColor("#4ec2da"))
                tbl.setItem(r_idx, c_idx, it)
            act_w = QWidget()
            act_l = QHBoxLayout(act_w)
            act_l.setContentsMargins(2, 1, 2, 1)
            b_sc = QPushButton("SCAN / INVESTIGATE")
            b_sc.setStyleSheet("padding: 2px 6px; font-size: 10px; border-color: #76e0c6; color: #76e0c6;")
            b_sc.clicked.connect(lambda _c=False, item=inc: open_investigator(item))
            act_l.addWidget(b_sc)
            tbl.setCellWidget(r_idx, 7, act_w)

    def on_data(res: dict):
        state["all"] = res.get("incidents") or []
        fs = res.get("feed_status") or {}
        fs_txt = " • ".join(f"{k}: {v}" for k, v in fs.items())
        status_lbl.setText(f"● LIVE REAL-TIME ({res.get('updated_utc')}) • {len(state['all'])} INCIDENTS | {fs_txt}")

        cc_counts: dict[str, int] = {}
        cat_counts: dict[str, int] = {}
        for inc in state["all"]:
            cc_counts[inc["country"]] = cc_counts.get(inc["country"], 0) + 1
            cat_counts[inc["category"]] = cat_counts.get(inc["category"], 0) + 1

        list_cc.clear()
        list_cc.addItem(QListWidgetItem(f"ALL ({len(state['all'])})"))
        for cc, cnt in sorted(cc_counts.items(), key=lambda kv: (-1 if kv[0] in SEA_CODES else 0, -kv[1])):
            pfx = "🌏 " if cc in SEA_CODES else ""
            list_cc.addItem(QListWidgetItem(f"{pfx}{cc} ({cnt})"))

        list_cat.clear()
        list_cat.addItem(QListWidgetItem(f"ALL ({len(state['all'])})"))
        for cat, cnt in sorted(cat_counts.items(), key=lambda kv: -kv[1]):
            list_cat.addItem(QListWidgetItem(f"{cat} ({cnt})"))

        news_lines = []
        for n in (res.get("news") or []):
            news_lines.append(f"[{n['source']}] {n['pubDate']}\n{n['title']}\n{n['summary']}\n{n['link']}\n" + "-" * 42)
        news_view.setPlainText("\n".join(news_lines) or "No news items fetched yet.")
        render_table()

    def on_gov_data(rows: list):
        ok_n = sum(1 for r in rows if r["severity"] == "OK")
        alert_n = sum(1 for r in rows if r["severity"] in ("CRITICAL", "HIGH"))
        ts = rows[0]["checked_utc"] if rows else ""
        gov_status_lbl.setText(f"● GOV MONITOR ({ts}) • {len(rows)} PORTALS CHECKED • {ok_n} ONLINE/WAF-OK • {alert_n} ALERTS/UNREACHABLE")
        gov_tbl.setRowCount(len(rows))
        for idx, r in enumerate(rows):
            vals = [
                r["cc"], r["name"], r["domain"], r["ip"],
                str(r["http_code"] or "ERR"), f"{r['latency_ms']} ms",
                r["server"], r["status"],
            ]
            for ci, v in enumerate(vals):
                it = QTableWidgetItem(v)
                if ci == 7:
                    if r["severity"] == "OK":
                        it.setForeground(QColor("#76e0c6"))
                    elif r["severity"] == "CRITICAL":
                        it.setForeground(QColor("#e04444"))
                    else:
                        it.setForeground(QColor("#f59e0b"))
                gov_tbl.setItem(idx, ci, it)
            act_w = QWidget()
            act_l = QHBoxLayout(act_w)
            act_l.setContentsMargins(2, 1, 2, 1)
            b_inv = QPushButton("INVESTIGATE / REPORT")
            b_inv.setStyleSheet("padding: 2px 6px; font-size: 10px; border-color: #4ec2da; color: #76e0c6;")
            inc_obj = {
                "timestamp": r["checked_utc"],
                "severity": "CRITICAL" if r["severity"] == "CRITICAL" else ("HIGH" if r["severity"] == "HIGH" else "INFO"),
                "category": "GOV / CRITICAL INFRA",
                "attacker": r["ip"],
                "attacker_ip": r["ip"] if re.match(r"^\d{1,3}(\.\d{1,3}){3}$", r["ip"]) else "",
                "group": "Government Portal Health & Defacement Monitor",
                "country": r["cc"],
                "country_name": r["country_name"],
                "target": r["name"],
                "target_domain": r["domain"],
                "method": r["status"],
                "isp": r["server"],
                "asn": f"HTTP {r['http_code']}",
                "lat": COUNTRY_COORDS.get(r["cc"], (0.0, 0.0))[0],
                "lon": COUNTRY_COORDS.get(r["cc"], (0.0, 0.0))[1],
                "motive": "Government Portal Availability / Defacement & Infrastructure Verification",
                "details": f"URL: {r['url']} | HTTP: {r['http_code']} | Latency: {r['latency_ms']}ms | Server/WAF: {r['server']} | CF-Ray: {r['cf_ray'] or 'None'} | Page Title: {r['title']}",
                "source": "CyberDeckOS Live SEA/Global Gov Monitor",
            }
            b_inv.clicked.connect(lambda _c=False, item=inc_obj: open_investigator(item))
            act_l.addWidget(b_inv)
            gov_tbl.setCellWidget(idx, 8, act_w)

    def refresh_live():
        status_lbl.setText("● REFRESHING LIVE REAL-TIME FEEDS (RansomLook, OpenPhish, Feodo, Blocklist.de, CISA KEV, CISA Advisories, DeFiLlama, News)...")
        w = FeedWorker()
        state["worker"] = w
        w.done.connect(on_data)
        w.start()

    def refresh_gov():
        gov_status_lbl.setText("● CHECKING LIVE PHILIPPINES (.GOV.PH), ASEAN & GLOBAL GOVERNMENT PORTALS (READ-ONLY)...")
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

    def _pick_cc(it):
        raw = it.text().replace("🌏 ", "").split(" (")[0]
        state["sea_only"] = False
        state["gov_only"] = False
        state["cc"] = raw
        render_table()

    list_cc.itemClicked.connect(_pick_cc)
    list_cat.itemClicked.connect(lambda it: (state.__setitem__("cat", it.text().split(" (")[0]), render_table()))
    search_in.textChanged.connect(lambda _t: render_table())
    btn_ph.clicked.connect(lambda: (state.update(cc="PH", sea_only=False, gov_only=False), render_table()))
    btn_sea.clicked.connect(lambda: (state.update(cc="ALL", sea_only=True, gov_only=False), render_table()))
    btn_gov.clicked.connect(lambda: (state.update(cc="ALL", sea_only=False, gov_only=True), render_table()))
    btn_all.clicked.connect(lambda: (state.update(cc="ALL", cat="ALL", sea_only=False, gov_only=False), search_in.clear(), render_table()))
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
    if "--cli" in sys.argv or not os.environ.get("DISPLAY"):
        res = fetch_real_time_incidents()
        print(f"CyberDeckOS v{APP_VERSION} // Live Cyber Attacks & Incidents ({res['updated_utc']})")
        print("Live Feeds:", json.dumps(res["feed_status"]))
        print(f"Total Live Incidents: {len(res['incidents'])} | Gov/Critical Matches: {res['gov_hits']} | News: {len(res['news'])}")
        for inc in res["incidents"][:12]:
            print(f"  [{inc['severity']:8s}] [{inc['country']:6s}] [{inc['category']:22s}] {inc['attacker']} -> {inc['target'][:42]}")
        if "--gov" in sys.argv:
            govs = fetch_gov_watchlist_status()
            print(f"\nLive SEA & Global Gov Portal Watchlist ({len(govs)} portals):")
            for g in govs:
                print(f"  [{g['cc']}] {g['domain']:24s} IP={g['ip']:15s} HTTP={str(g['http_code']):3s} {g['latency_ms']:4d}ms  {g['status']}")
        return
    launch_gui()


if __name__ == "__main__":
    main()
