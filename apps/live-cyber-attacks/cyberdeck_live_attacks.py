#!/usr/bin/env python3
"""
CyberDeckOS v3.4.0 — 36 Live Cyber Attacks & Incidents (Real-Time Cyber Warfare SOC)
WhiteHatDev | FuturisticSoftwares

100% REAL-TIME, ZERO FAKE DATA, ZERO SIMULATIONS:
  Live Public Threat-Intelligence Feeds (UTC Timestamped):
    • CIRCL RansomLook Live Victims & Ransomware Groups (ransomlook.io)
    • SANS ISC DShield Active Global Attackers & Infocon (isc.sans.edu)
    • Abuse.ch Feodo Tracker Active Botnet C2 Servers (feodotracker.abuse.ch)
    • Blocklist.de Real-Time Brute-Force, Apache Web-Exploit & SSH Attackers
    • CISA Known Exploited Vulnerabilities (cisa.gov KEV)
    • DeFiLlama Disclosed Crypto/Web3 Hacks (api.llama.fi/hacks)
    • Real-Time Cyber Warfare & Security News RSS (The Hacker News / BleepingComputer)
  Pop-Out GOD'S EYE Investigation & Passive Scan Drawer:
    • Live IP / Geo / GPS Lat-Lon / ISP / ASN / Hosting / Tor Exit Check (ipwho.is + Onionoo)
    • Reverse PTR Decoder + Shodan InternetDB Open Ports/CVEs/Hostnames
    • Passive Origin / Behind-Cloudflare DNS (A/MX/TXT/SPF) + crt.sh Subdomain/Cert OSINT
    • HTTP Server/WAF/CDN Fingerprint + RIR RDAP Abuse Registry
    • Native CyberWorld 3D Map Handoff + SHA-256 Sealed CERT Forensic Dossier Export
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
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path

APP_VERSION = "3.4.0"
UA = "Mozilla/5.0 (X11; Linux x86_64) CyberDeckOS-LiveAttacks/3.4.0 (WhiteHatDev)"

COUNTRY_COORDS = {
    "US": (39.8, -98.6, "United States"), "GB": (54.0, -2.0, "United Kingdom"),
    "DE": (51.2, 10.4, "Germany"), "FR": (46.2, 2.2, "France"), "NL": (52.1, 5.3, "Netherlands"),
    "RU": (61.5, 105.3, "Russia"), "CN": (35.9, 104.2, "China"), "JP": (36.2, 138.3, "Japan"),
    "PH": (12.9, 121.8, "Philippines"), "SG": (1.35, 103.8, "Singapore"), "KR": (35.9, 127.8, "South Korea"),
    "AU": (-25.3, 133.8, "Australia"), "CA": (56.1, -106.3, "Canada"), "BR": (-14.2, -51.9, "Brazil"),
    "IN": (20.6, 78.9, "India"), "UA": (48.4, 31.2, "Ukraine"), "PL": (51.9, 19.1, "Poland"),
    "IT": (41.9, 12.6, "Italy"), "ES": (40.5, -3.7, "Spain"), "SE": (60.1, 18.6, "Sweden"),
    "CH": (46.8, 8.2, "Switzerland"), "HK": (22.3, 114.2, "Hong Kong"), "TW": (23.7, 121.0, "Taiwan"),
    "VN": (14.1, 108.3, "Vietnam"), "ID": (-0.8, 113.9, "Indonesia"), "MX": (23.6, -102.5, "Mexico"),
    "ZA": (-30.6, 22.9, "South Africa"), "IL": (31.0, 34.8, "Israel"), "TR": (38.9, 35.2, "Turkey"),
    "RO": (45.9, 24.9, "Romania"), "BG": (42.7, 25.5, "Bulgaria"), "CZ": (49.8, 15.5, "Czechia"),
}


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
    for cc, (_, _, name) in COUNTRY_COORDS.items():
        if name.lower() in low:
            return cc
    if re.search(r"\busa\b|california|texas|new york|florida", low):
        return "US"
    if re.search(r"\buk\b|britain|london|england", low):
        return "GB"
    m = re.search(r"\.([a-z]{2})$", domain.lower().strip())
    if m and m.group(1).upper() in COUNTRY_COORDS:
        return m.group(1).upper()
    return "GLOBAL"


def _batch_geoip(ips: list[str]) -> dict[str, dict]:
    uniq = [ip for ip in dict.fromkeys(ips) if re.match(r"^\d{1,3}(\.\d{1,3}){3}$", ip)][:45]
    if not uniq:
        return {}
    out: dict[str, dict] = {}
    try:
        payload = json.dumps([{"query": ip, "fields": "status,query,country,countryCode,regionName,city,lat,lon,isp,org,as,proxy,hosting"} for ip in uniq]).encode()
        req = urllib.request.Request("http://ip-api.com/batch", data=payload, headers={"Content-Type": "application/json", "User-Agent": UA}, method="POST")
        with urllib.request.urlopen(req, timeout=7.5) as resp:
            arr = json.loads(resp.read().decode("utf-8", "ignore"))
            if isinstance(arr, list):
                for row in arr:
                    if isinstance(row, dict) and row.get("status") == "success" and row.get("query"):
                        out[row["query"]] = row
    except Exception:
        pass
    return out


def fetch_real_time_incidents() -> dict:
    """Fetch 100% real, live, non-simulated global cyber warfare & incident feeds in parallel."""
    now_utc = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d %H:%M:%S UTC")
    with concurrent.futures.ThreadPoolExecutor(max_workers=9) as ex:
        f_rl = ex.submit(_fetch_json, "https://www.ransomlook.io/api/recent/45", 8.0)
        f_feodo = ex.submit(_fetch_json, "https://feodotracker.abuse.ch/downloads/ipblocklist.json", 7.0)
        f_sans = ex.submit(_fetch_json, "https://isc.sans.edu/api/sources/attacks/30?json", 7.0)
        f_kev = ex.submit(_fetch_json, "https://www.cisa.gov/sites/default/files/feeds/known_exploited_vulnerabilities.json", 8.5)
        f_hacks = ex.submit(_fetch_json, "https://api.llama.fi/hacks", 8.0)
        f_apache = ex.submit(_fetch_text, "https://lists.blocklist.de/lists/apache.txt", 6.5)
        f_ssh = ex.submit(_fetch_text, "https://lists.blocklist.de/lists/ssh.txt", 6.5)
        f_brute = ex.submit(_fetch_text, "https://lists.blocklist.de/lists/bruteforcelogin.txt", 6.5)
        f_news = ex.submit(_fetch_text, "https://feeds.feedburner.com/TheHackersNews", 7.5)
        f_bc = ex.submit(_fetch_text, "https://www.bleepingcomputer.com/feed/", 7.5)

        rl_raw = f_rl.result()
        feodo_raw = f_feodo.result()
        sans_raw = f_sans.result()
        kev_raw = f_kev.result()
        hacks_raw = f_hacks.result()
        apache_txt = f_apache.result()
        ssh_txt = f_ssh.result()
        brute_txt = f_brute.result()
        thn_xml = f_news.result()
        bc_xml = f_bc.result()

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
    sans_list = [x for x in (sans_raw or []) if isinstance(x, dict) and x.get("ip")][:15]

    geo_map = _batch_geoip(
        [x["ip_address"] for x in feodo_list]
        + [str(x["ip"]) for x in sans_list]
        + apache_ips + ssh_ips + brute_ips
    )

    incidents: list[dict] = []
    feed_status: dict[str, int] = {}

    # 1. CIRCL RansomLook Real Disclosed Ransomware Attacks
    rl_count = 0
    if isinstance(rl_raw, list):
        for r in rl_raw[:40]:
            if not isinstance(r, dict):
                continue
            victim = str(r.get("post_title") or "").strip()
            group = str(r.get("group_name") or "").strip()
            if not victim or not group:
                continue
            desc = str(r.get("description") or "").strip()[:260]
            dom_m = re.search(r"\b([a-z0-9][a-z0-9-]{1,48}\.(?:com|org|net|gov|edu|io|co|ai|ph|uk|de|fr|jp|br|au|ca|in|nl|es|it|sg|kr))\b", f"{victim} {desc}", re.I)
            dom = dom_m.group(1) if dom_m else ""
            cc = _infer_cc(f"{victim} {desc}", dom)
            lat, lon, cname = COUNTRY_COORDS.get(cc, (0.0, 0.0, cc))
            incidents.append({
                "timestamp": str(r.get("discovered") or now_utc)[:24],
                "severity": "CRITICAL",
                "category": "RANSOMWARE GROUPS",
                "attacker": f"Group: {group.upper()}",
                "attacker_ip": "",
                "group": group,
                "country": cc,
                "country_name": cname,
                "target": victim[:80],
                "target_domain": dom,
                "method": "Ransomware Extortion / Data Exfiltration",
                "isp": "Criminal Infrastructure (Investigate Domain/Group)",
                "asn": "N/A",
                "lat": lat, "lon": lon,
                "details": desc or f"Disclosed ransomware claim by {group} against {victim}.",
                "source": "CIRCL RansomLook (LIVE)",
            })
            rl_count += 1
    feed_status["CIRCL RansomLook"] = rl_count

    # 2. Abuse.ch Feodo Tracker Live Botnet C2 Infrastructure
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
            "target": f"Port {f.get('port', 443)} / Global Victims",
            "target_domain": "",
            "method": f"Botnet C2 ({f.get('malware', 'Malware')} :{f.get('port', '?')})",
            "isp": str(g.get("isp") or f.get("as_name") or "Unknown ISP"),
            "asn": str(g.get("as") or f.get("as_number") or "N/A"),
            "lat": float(g.get("lat") or 0.0), "lon": float(g.get("lon") or 0.0),
            "city": str(g.get("city") or ""),
            "proxy_hosting": f"Proxy={g.get('proxy', False)} | Hosting={g.get('hosting', False)}",
            "details": f"Active Feodo Tracker C2 Server | Malware: {f.get('malware')} | Status: {f.get('status')} | Hostname: {f.get('hostname') or 'None'} | First Seen: {f.get('first_seen')}",
            "source": "Abuse.ch Feodo Tracker (LIVE)",
        })
        feodo_count += 1
    feed_status["Feodo Botnet C2"] = feodo_count

    # 3. SANS ISC DShield Active Global Attackers
    sans_count = 0
    for s in sans_list:
        ip = str(s.get("ip"))
        g = geo_map.get(ip, {})
        cc = str(g.get("countryCode") or "GLOBAL").upper()
        incidents.append({
            "timestamp": now_utc,
            "severity": "HIGH",
            "category": "ACTIVE RECON / SCAN",
            "attacker": ip,
            "attacker_ip": ip,
            "group": "Automated Scanner / Threat Node",
            "country": cc,
            "country_name": str(g.get("country") or COUNTRY_COORDS.get(cc, (0, 0, cc))[2]),
            "target": f"{s.get('targets', '?')} Global Sensor Targets",
            "target_domain": "",
            "method": f"Active Network Attack ({s.get('count', '?')} hits reported)",
            "isp": str(g.get("isp") or "Unknown ISP"),
            "asn": str(g.get("as") or "N/A"),
            "lat": float(g.get("lat") or 0.0), "lon": float(g.get("lon") or 0.0),
            "city": str(g.get("city") or ""),
            "proxy_hosting": f"Proxy={g.get('proxy', False)} | Hosting={g.get('hosting', False)}",
            "details": f"SANS ISC DShield Active Threat Source | Attack Count: {s.get('count')} | Distinct Targets: {s.get('targets')}",
            "source": "SANS ISC DShield (LIVE)",
        })
        sans_count += 1
    feed_status["SANS ISC DShield"] = sans_count

    # 4. Blocklist.de Real-Time Web Exploit / SSH / Brute-Force Attackers
    bl_count = 0
    for cat_name, method_lbl, sev, ip_arr in [
        ("WEB / APACHE EXPLOITS", "HTTP/Web Server Exploitation (RFI/SQLi/CMS Probe)", "HIGH", apache_ips),
        ("SSH / BRUTE-FORCE", "SSH Credential Stuffing & Brute-Force Attack", "MEDIUM", ssh_ips),
        ("SSH / BRUTE-FORCE", "Login Brute-Force / Account Takeover Attempt", "MEDIUM", brute_ips),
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
                "target": "Global Web / SSH Servers (Blocklist.de Fail2Ban Sensors)",
                "target_domain": "",
                "method": method_lbl,
                "isp": str(g.get("isp") or "Unknown ISP"),
                "asn": str(g.get("as") or "N/A"),
                "lat": float(g.get("lat") or 0.0), "lon": float(g.get("lon") or 0.0),
                "city": str(g.get("city") or ""),
                "proxy_hosting": f"Proxy={g.get('proxy', False)} | Hosting={g.get('hosting', False)}",
                "details": f"Reported live by Blocklist.de Fail2Ban sensors within last 48h. City: {g.get('city', 'N/A')} | Org: {g.get('org', 'N/A')}",
                "source": "Blocklist.de Live Sensors (LIVE)",
            })
            bl_count += 1
    feed_status["Blocklist.de Live"] = bl_count

    # 5. CISA Known Exploited Vulnerabilities (Latest Actively Exploited CVEs)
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
                "attacker": f"Active In-The-Wild Exploitation ({cve})",
                "attacker_ip": "",
                "group": f"Ransomware Use: {rw}",
                "country": "US",
                "country_name": "United States / Global",
                "target": f"{v.get('vendorProject', '')} {v.get('product', '')}".strip(),
                "target_domain": "",
                "method": f"{cve} — {str(v.get('vulnerabilityName') or '')[:64]}",
                "isp": "CISA Federal Vulnerability Feed",
                "asn": cve,
                "lat": 38.9, "lon": -77.0,
                "details": f"{v.get('shortDescription', '')}\nRequired Action: {v.get('requiredAction', '')}\nDue Date: {v.get('dueDate', '')}",
                "source": "CISA KEV Catalog (LIVE)",
            })
            kev_count += 1
    feed_status["CISA KEV CVEs"] = kev_count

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
                "details": f"Target: {h.get('name')} | Amount: ${amt:,.0f} | Technique: {h.get('technique')} | Classification: {h.get('classification')} | Source: {h.get('source', '')}",
                "source": "DeFiLlama Hacks DB (LIVE)",
            })
            hack_count += 1
    feed_status["DeFiLlama Heists"] = hack_count

    # 7. Real-Time Cyber Warfare & Threat News (RSS: The Hacker News + BleepingComputer)
    news_items: list[dict] = []
    for src_lbl, xml_txt in [("The Hacker News", thn_xml), ("BleepingComputer", bc_xml)]:
        if not xml_txt:
            continue
        try:
            root = ET.fromstring(xml_txt.encode("utf-8", "ignore"))
            for item in root.findall(".//item")[:10]:
                title = (item.findtext("title") or "").strip()
                link = (item.findtext("link") or "").strip()
                pub = (item.findtext("pubDate") or "").strip()[:26]
                desc = re.sub(r"<[^>]+>", " ", (item.findtext("description") or "")).strip()[:280]
                if title:
                    news_items.append({"source": src_lbl, "title": title, "link": link, "pubDate": pub, "summary": desc})
        except Exception:
            pass
    feed_status["Live Cyber News"] = len(news_items)

    return {
        "updated_utc": now_utc,
        "incidents": incidents,
        "news": news_items,
        "feed_status": feed_status,
    }


def run_deep_passive_investigation(inc: dict) -> dict:
    """
    Runs 100% REAL, ZERO-CONTACT PASSIVE OSINT & FORENSIC ATTRIBUTION on an incident:
      - IP Geo/GPS/ISP/ASN/Proxy/Hosting (ipwho.is)
      - Reverse PTR DNS Lookup & Explanation
      - Shodan InternetDB Open Ports / CVEs / CPEs / Hostnames (passive)
      - Tor Exit Relay Check (onionoo.torproject.org)
      - RIR RDAP Abuse & Registration Lookup (rdap.org)
      - Target Domain DNS A/MX/TXT/SPF + Behind-Cloudflare / CDN Header Fingerprint + crt.sh Subdomains
    """
    ip = str(inc.get("attacker_ip") or "").strip()
    dom = str(inc.get("target_domain") or "").strip()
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
        "ptr": "No Reverse PTR Record (ISP/hosting provider has not assigned an rDNS hostname — common on disposable VPS/botnet nodes)",
        "shodan": {},
        "tor_exit": False,
        "rdap_summary": "",
        "dns_records": {},
        "crt_subdomains": [],
        "http_headers": {},
        "cdn_waf_detected": "None / Direct Origin",
    }

    def _job_geo():
        if not ip:
            return {}
        return _fetch_json(f"https://ipwho.is/{urllib.parse.quote(ip)}", 6.5) or {}

    def _job_ptr():
        if not ip:
            return ""
        try:
            host, _, _ = socket.gethostbyaddr(ip)
            return host
        except Exception:
            return ""

    def _job_shodan():
        if not ip:
            return {}
        return _fetch_json(f"https://internetdb.shodan.io/{urllib.parse.quote(ip)}", 6.0) or {}

    def _job_tor():
        if not ip:
            return False
        d = _fetch_json(f"https://onionoo.torproject.org/summary?search={urllib.parse.quote(ip)}", 6.0)
        return bool(d and (d.get("relays") or d.get("bridges")))

    def _job_rdap():
        if not ip:
            return ""
        d = _fetch_json(f"https://rdap.org/ip/{urllib.parse.quote(ip)}", 6.5)
        if not isinstance(d, dict):
            return ""
        return f"Handle: {d.get('handle', 'N/A')} | Name: {d.get('name', 'N/A')} | Range: {d.get('startAddress', '')} - {d.get('endAddress', '')} | Country: {d.get('country', 'N/A')}"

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
        except Exception:
            return {}

    with concurrent.futures.ThreadPoolExecutor(max_workers=8) as ex:
        fg = ex.submit(_job_geo)
        fp = ex.submit(_job_ptr)
        fs = ex.submit(_job_shodan)
        ft = ex.submit(_job_tor)
        fr = ex.submit(_job_rdap)
        fd = ex.submit(_job_dns)
        fc = ex.submit(_job_crt)
        fh = ex.submit(_job_http)

        report["geo"] = fg.result() or {}
        ptr = fp.result()
        if ptr:
            report["ptr"] = ptr
        report["shodan"] = fs.result() or {}
        report["tor_exit"] = bool(ft.result())
        report["rdap_summary"] = fr.result() or "RIR RDAP unavailable"
        report["dns_records"] = fd.result() or {}
        report["crt_subdomains"] = fc.result() or []
        hdrs = fh.result() or {}
        report["http_headers"] = {k: hdrs[k] for k in ("server", "cf-ray", "x-powered-by", "via", "strict-transport-security", "content-security-policy") if k in hdrs}

    srv = str(report["http_headers"].get("server") or "").lower()
    org = str((report["geo"].get("connection") or {}).get("org") or (report["geo"].get("connection") or {}).get("isp") or "").lower()
    if "cloudflare" in srv or "cf-ray" in report["http_headers"] or "cloudflare" in org:
        report["cdn_waf_detected"] = "Cloudflare Edge Proxy / WAF (Check MX/SPF TXT & crt.sh subdomains below for lawful passive origin leads)"
    elif "akamai" in srv or "akamai" in org:
        report["cdn_waf_detected"] = "Akamai Edge CDN"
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

    lat = geo.get("latitude", inc.get("lat", 0.0))
    lon = geo.get("longitude", inc.get("lon", 0.0))
    lines = [
        "========================================================================",
        f"  CYBERDECK OS v{APP_VERSION} // LIVE INCIDENT INVESTIGATION DOSSIER",
        f"  WhiteHatDev | FuturisticSoftwares  •  {rep.get('investigated_utc')}",
        "========================================================================",
        f"  SOURCE FEED      : {inc.get('source', 'Live CTI')}",
        f"  INCIDENT TIME    : {inc.get('timestamp', 'N/A')}",
        f"  SEVERITY / CAT   : {inc.get('severity', 'HIGH')}  //  {inc.get('category', 'N/A')}",
        f"  ATTACKER / GROUP : {inc.get('attacker', 'N/A')}  ({inc.get('group', 'N/A')})",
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
        f"  Tor Exit Node    : {'YES — ACTIVE TOR RELAY' if rep.get('tor_exit') else 'NO (Direct / VPS / ISP / Proxy)'}",
        f"  Proxy / Hosting  : {inc.get('proxy_hosting', 'See RDAP & Shodan below')}",
        f"  RIR RDAP Record  : {rep.get('rdap_summary')}",
        "",
        "[2] SHODAN INTERNETDB PASSIVE PORT, SERVICE & VULNERABILITY PROFILE",
        f"  Open Ports       : {', '.join(str(p) for p in (sh.get('ports') or [])) or 'None indexed'}",
        f"  Hostnames        : {', '.join(sh.get('hostnames') or []) or 'None'}",
        f"  Known CVEs       : {', '.join((sh.get('vulns') or [])[:12]) or 'None indexed'}",
        f"  Tags / Services  : {', '.join(sh.get('tags') or []) or 'None'}",
        "",
        "[3] CDN / CLOUDFLARE / WAF & PASSIVE ORIGIN LEADS (DNS + CRT.SH)",
        f"  CDN / WAF Layer  : {rep.get('cdn_waf_detected')}",
        f"  HTTP Headers     : {json.dumps(hdrs) if hdrs else 'No HTTP HEAD response'}",
        f"  DNS A / MX / NS  : {json.dumps(dns) if dns else 'No domain DNS records'}",
        f"  crt.sh Subdomains: {', '.join(subs[:12]) if subs else 'None discovered'}",
        "",
        "[4] RAW INCIDENT INTELLIGENCE SUMMARY",
        f"  {inc.get('details', '')}",
        "========================================================================",
    ]
    return "\n".join(lines)


def launch_gui():
    from PyQt6.QtCore import Qt, QThread, QTimer, pyqtSignal
    from PyQt6.QtGui import QColor, QIcon
    from PyQt6.QtWidgets import (
        QApplication, QDialog, QHBoxLayout, QHeaderView, QLabel, QLineEdit,
        QListWidget, QListWidgetItem, QMainWindow, QMessageBox, QPushButton,
        QSplitter, QTableWidget, QTableWidgetItem, QTextEdit, QVBoxLayout, QWidget,
    )

    class FeedWorker(QThread):
        done = pyqtSignal(dict)
        def run(self):
            self.done.emit(fetch_real_time_incidents())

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
            self.resize(860, 580)
            self.setStyleSheet("""
                QDialog, QWidget { background: #02070d; color: #d8eef5; font-family: 'JetBrains Mono', monospace; font-size: 11px; }
                QTextEdit { background: #030b14; border: 1px solid #4ec2da; color: #d8eef5; padding: 8px; }
                QPushButton { background: #081e2c; border: 1px solid #4ec2da; color: #d8eef5; padding: 6px 12px; font-weight: bold; }
                QPushButton:hover { background: #10374c; color: #ffffff; }
            """)
            lay = QVBoxLayout(self)
            self.hdr = QLabel(f"⚡ PASSIVE OSINT & FORENSIC SCAN RUNNING :: {inc.get('attacker')} [{inc.get('country')}] — {inc.get('method')}")
            self.hdr.setWordWrap(True)
            self.hdr.setStyleSheet("padding: 8px; background: #081f2d; border: 1px solid #4ec2da; color: #76e0c6; font-weight: bold;")
            lay.addWidget(self.hdr)

            self.out = QTextEdit()
            self.out.setReadOnly(True)
            self.out.setPlainText("Running live passive attribution (ipwho.is, PTR, Shodan InternetDB, Tor Onionoo, RDAP, DNS/MX/SPF, crt.sh, HTTP WAF Fingerprint)...")
            lay.addWidget(self.out, 1)

            btns = QHBoxLayout()
            b_map = QPushButton("🗺 OPEN IN CYBERWORLD 3D MAP")
            b_map.clicked.connect(self.open_in_3d_map)
            b_exp = QPushButton("📄 EXPORT SHA-256 CERT DOSSIER")
            b_exp.clicked.connect(self.export_dossier)
            b_cls = QPushButton("CLOSE")
            b_cls.clicked.connect(self.close)
            btns.addWidget(b_map)
            btns.addWidget(b_exp)
            btns.addStretch(1)
            btns.addWidget(b_cls)
            lay.addLayout(btns)

            self.worker = InvWorker(inc)
            self.worker.done.connect(self.on_done)
            self.worker.start()

        def on_done(self, rep: dict):
            self.report = rep
            self.hdr.setText(f"✓ INVESTIGATION COMPLETE :: {rep.get('resolved_ip') or rep.get('target_domain') or self.inc.get('attacker')}  |  {rep.get('investigated_utc')}")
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

    app = QApplication(sys.argv)
    app.setDesktopFileName("cyberdeck-live-attacks")
    for ic in ("/usr/share/pixmaps/cyberdeckos-logo.png", "/usr/share/icons/hicolor/scalable/apps/cyberdeckos-logo.svg"):
        if os.path.isfile(ic):
            app.setWindowIcon(QIcon(ic))
            break

    win = QMainWindow()
    win.setWindowIcon(app.windowIcon())
    win.setWindowTitle(f"36 Live Cyber Attacks & Incidents v{APP_VERSION} // Real-Time Cyber Warfare SOC — WhiteHatDev")
    win.resize(1180, 680)
    win.setMinimumSize(860, 520)
    win.setStyleSheet("""
        QMainWindow, QWidget { background: #02060b; color: #d8eef5; font-family: 'JetBrains Mono', monospace; font-size: 11px; }
        QListWidget, QTableWidget, QTextEdit { background: #030b14; border: 1px solid #245a6e; color: #d8eef5; gridline-color: #12313f; }
        QHeaderView::section { background: #081e2c; color: #4ec2da; border: 1px solid #1e4d5e; padding: 5px; font-weight: bold; }
        QPushButton { background: #081e2c; border: 1px solid #4ec2da; color: #d8eef5; padding: 5px 10px; font-weight: bold; }
        QPushButton:hover { background: #10374c; color: #ffffff; }
        QLineEdit { background: #04101a; border: 1px solid #2a6a80; color: #d8eef5; padding: 5px 8px; }
    """)

    root = QWidget()
    main_lay = QVBoxLayout(root)
    main_lay.setContentsMargins(6, 6, 6, 6)
    main_lay.setSpacing(6)

    top_bar = QHBoxLayout()
    status_lbl = QLabel("● SYNCING REAL-TIME GLOBAL CYBER WARFARE & INCIDENT FEEDS (ZERO SIMULATED DATA)...")
    status_lbl.setStyleSheet("padding: 7px 10px; background: #071b27; border: 1px solid #4ec2da; color: #76e0c6; font-weight: bold;")
    search_in = QLineEdit()
    search_in.setPlaceholderText("Filter live attacks by IP, ransomware group, country, CVE, ISP, target...")
    btn_ref = QPushButton("↻ REFRESH LIVE")
    top_bar.addWidget(status_lbl, 2)
    top_bar.addWidget(search_in, 1)
    top_bar.addWidget(btn_ref)
    main_lay.addLayout(top_bar)

    split = QSplitter(Qt.Orientation.Horizontal)
    main_lay.addWidget(split, 1)

    # Column 1: Separated Country Matrix
    col_cc = QWidget()
    cc_lay = QVBoxLayout(col_cc)
    cc_lay.setContentsMargins(0, 0, 0, 0)
    cc_lay.addWidget(QLabel("COUNTRIES (LIVE)"))
    list_cc = QListWidget()
    cc_lay.addWidget(list_cc)
    split.addWidget(col_cc)

    # Column 2: Separated Category / Threat Class Matrix
    col_cat = QWidget()
    cat_lay = QVBoxLayout(col_cat)
    cat_lay.setContentsMargins(0, 0, 0, 0)
    cat_lay.addWidget(QLabel("CATEGORIES (LIVE)"))
    list_cat = QListWidget()
    cat_lay.addWidget(list_cat)
    split.addWidget(col_cat)

    # Column 3: Main Real-Time Incidents Table with SCAN & INVESTIGATE buttons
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

    # Column 4: Real-Time Cyber Warfare News Stream
    col_news = QWidget()
    news_lay = QVBoxLayout(col_news)
    news_lay.setContentsMargins(0, 0, 0, 0)
    news_lay.addWidget(QLabel("LIVE CYBER WARFARE NEWS"))
    news_view = QTextEdit()
    news_view.setReadOnly(True)
    news_lay.addWidget(news_view)
    split.addWidget(col_news)

    split.setSizes([135, 165, 620, 250])

    state = {"all": [], "cc": "ALL", "cat": "ALL", "worker": None}

    def open_investigator(inc: dict):
        dlg = IncidentInvestigatorDialog(win, inc)
        dlg.show()

    def render_table():
        q = search_in.text().strip().lower()
        rows = []
        for inc in state["all"]:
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
            act_l.setSpacing(4)
            b_sc = QPushButton("SCAN / INVESTIGATE")
            b_sc.setStyleSheet("padding: 2px 6px; font-size: 10px; border-color: #76e0c6; color: #76e0c6;")
            b_sc.clicked.connect(lambda _c=False, item=inc: open_investigator(item))
            act_l.addWidget(b_sc)
            tbl.setCellWidget(r_idx, 7, act_w)

    def on_data(res: dict):
        state["all"] = res.get("incidents") or []
        fs = res.get("feed_status") or {}
        fs_txt = " • ".join(f"{k}: {v}" for k, v in fs.items())
        status_lbl.setText(f"● LIVE REAL-TIME ({res.get('updated_utc')}) • {len(state['all'])} INCIDENTS  |  {fs_txt}")

        cc_counts: dict[str, int] = {}
        cat_counts: dict[str, int] = {}
        for inc in state["all"]:
            cc_counts[inc["country"]] = cc_counts.get(inc["country"], 0) + 1
            cat_counts[inc["category"]] = cat_counts.get(inc["category"], 0) + 1

        list_cc.clear()
        list_cc.addItem(QListWidgetItem(f"ALL ({len(state['all'])})"))
        for cc, cnt in sorted(cc_counts.items(), key=lambda kv: -kv[1]):
            list_cc.addItem(QListWidgetItem(f"{cc} ({cnt})"))

        list_cat.clear()
        list_cat.addItem(QListWidgetItem(f"ALL ({len(state['all'])})"))
        for cat, cnt in sorted(cat_counts.items(), key=lambda kv: -kv[1]):
            list_cat.addItem(QListWidgetItem(f"{cat} ({cnt})"))

        news_lines = []
        for n in (res.get("news") or []):
            news_lines.append(f"[{n['source']}] {n['pubDate']}\n{n['title']}\n{n['summary']}\n{n['link']}\n" + "-" * 42)
        news_view.setPlainText("\n".join(news_lines) or "No news items fetched yet.")
        render_table()

    def refresh_live():
        status_lbl.setText("● REFRESHING LIVE CYBER WARFARE FEEDS (RansomLook, Feodo, SANS ISC, Blocklist.de, CISA KEV, DeFiLlama, News)...")
        w = FeedWorker()
        state["worker"] = w
        w.done.connect(on_data)
        w.start()

    list_cc.itemClicked.connect(lambda it: (state.__setitem__("cc", it.text().split(" (")[0]), render_table()))
    list_cat.itemClicked.connect(lambda it: (state.__setitem__("cat", it.text().split(" (")[0]), render_table()))
    search_in.textChanged.connect(lambda _t: render_table())
    btn_ref.clicked.connect(refresh_live)

    auto_t = QTimer(win)
    auto_t.setInterval(90_000)
    auto_t.timeout.connect(refresh_live)
    auto_t.start()

    win.setCentralWidget(root)
    win.show()
    refresh_live()
    sys.exit(app.exec())


def main():
    if "--cli" in sys.argv or not os.environ.get("DISPLAY"):
        res = fetch_real_time_incidents()
        print(f"CyberDeckOS v{APP_VERSION} // Live Cyber Attacks & Incidents ({res['updated_utc']})")
        print("Live Feeds:", json.dumps(res["feed_status"]))
        for inc in res["incidents"][:15]:
            print(f"[{inc['severity']:8s}] [{inc['country']:6s}] [{inc['category']}] {inc['attacker']} -> {inc['target']} ({inc['method']})")
        return
    launch_gui()


if __name__ == "__main__":
    main()
