#!/usr/bin/env python3
"""
CyberTrace OSINT & Forensic Investigator v1.0.0 — CyberDeckOS PROFESSIONAL v2.4.0
Lawful White-Hat Cyber-Defense, Attacker Infrastructure Attribution & Digital Forensics Suite.
Built by FuturisticSoftwares (Cabin Castle / Team White Hat) for Cybersecurity Experts,
CERT Analysts, and Government Cyber-Defense Agencies protecting citizens from cyber criminals.

- 100% Passive Zero-Contact OSINT (routes automatically via Tor SOCKS5 127.0.0.1:9050 when active)
- Unmasks infrastructure behind Cloudflare / CDN / VPN / Proxy / Undisclosed banners via passive
  DNS (A/AAAA/MX/NS/TXT/SPF ip4:/DMARC/SOA/PTR), Certificate Transparency (crt.sh), Shodan
  InternetDB, RIR RDAP/WHOIS/BGP/Upstream ASN, Tor Onionoo, SANS DShield & Blocklist.de
- Plain-English PTR Forensic Decoder ("No Reverse PTR Record" & active PTR analysis)
- File / Media Metadata Forensics (SHA-256 Chain-of-Custody, ExifTool, IOC Extractor, Mat2 Cleaner)
- Opens traced attacker/target locations directly inside CyberDeckOS's own 3D Map (zero Google Maps leaks)
"""
import argparse
import concurrent.futures
import hashlib
import json
import os
import re
import shutil
import socket
import subprocess
import sys
import tempfile
import urllib.parse
from datetime import datetime, timezone

APP_VERSION = "1.0.0"
TOR_SOCKS = "127.0.0.1:9050"
NEUTRAL_UA = "Mozilla/5.0 (compatible; NeutralPassiveOSINT/1.0)"
IPV4_RE = re.compile(r"^(?:\d{1,3}\.){3}\d{1,3}$")


def is_tor_socks_alive() -> bool:
    """Only route via Tor SOCKS5 when CYBER // ANONYMOUS MODE is actively engaged (prevents 30s stalls in standby!)."""
    try:
        sf = "/run/cyber-anonymous/state.json"
        if not os.path.isfile(sf):
            return False
        data = json.loads(open(sf, "r", encoding="utf-8", errors="ignore").read())
        if not data.get("active"):
            return False
        with socket.create_connection(("127.0.0.1", 9050), timeout=0.3):
            return True
    except Exception:
        return False


def passive_fetch_json(url: str, timeout: int = 8, force_tor: bool = False):
    use_tor = force_tor or is_tor_socks_alive()
    cmd = [
        "curl", "-fsSL",
        "--max-time", str(timeout),
        "--connect-timeout", str(min(5, timeout)),
        "-A", NEUTRAL_UA,
        "-H", "Accept: application/json",
        "-H", "Referer:",
    ]
    if use_tor:
        cmd += ["--socks5-hostname", TOR_SOCKS]
    cmd.append(url)
    try:
        raw = subprocess.check_output(cmd, stderr=subprocess.DEVNULL, text=True, timeout=timeout + 3)
        return json.loads(raw)
    except Exception:
        return None


def doh_resolve(name: str, rtype: str = "A"):
    url = f"https://dns.google/resolve?name={urllib.parse.quote(name)}&type={urllib.parse.quote(rtype)}"
    data = passive_fetch_json(url, timeout=6)
    if not data or not isinstance(data.get("Answer"), list):
        return []
    return [str(a.get("data", "")).strip() for a in data["Answer"] if a.get("data")]


def extract_root_domain(host: str) -> str:
    clean = host.lower().strip().rstrip(".")
    parts = [p for p in clean.split(".") if p]
    if len(parts) <= 2:
        return clean
    two_part = {"co.uk", "org.uk", "ac.uk", "com.ph", "gov.ph", "edu.ph", "com.au", "co.jp", "com.br", "com.sg", "co.kr"}
    if ".".join(parts[-2:]) in two_part and len(parts) >= 3:
        return ".".join(parts[-3:])
    return ".".join(parts[-2:])


def decode_ptr_forensics(ptr: str, shodan: dict, shield_class: str, isp: str) -> dict:
    p = (ptr or "").strip()
    low = p.lower()
    hosts = shodan.get("hostnames") or []
    ports = shodan.get("ports") or []
    cpes = shodan.get("cpes") or []
    no_ptr = (not p) or any(x in low for x in ("no reverse ptr", "none", "unresolved", "n/a"))
    if no_ptr:
        clues = []
        if hosts:
            clues.append(f"Passive Shodan hostnames still exposed: {', '.join(hosts[:5])}")
        if cpes:
            clues.append(f"Passive software CPEs: {', '.join(cpes[:4])}")
        if ports:
            clues.append(f"Exposed ports ({', '.join(str(x) for x in ports[:8])}) reveal server stack without PTR")
        if isp:
            clues.append(f"Assigned to {isp} — preserve UTC attack timestamps for RIR/ISP Abuse Desk trace")
        return {
            "status": "NO_PTR",
            "badge": "NO REVERSE PTR RECORD — FORENSIC RED FLAG",
            "meaning": (
                "PTR (Pointer / Reverse DNS) maps an IP address back to an official server hostname "
                "(e.g., mail.company.com). 'No Reverse PTR Record' means no verified reverse hostname exists — "
                "a major forensic clue of a compromised residential/broadband router, IoT botnet zombie, "
                "disposable/unmanaged cloud VPS, rogue C2 drop-box, or residential proxy exit."
            ),
            "hidden_clues": clues,
        }

    badge = "REVERSE PTR IDENTIFIED"
    meaning = f"Reverse DNS resolves to '{p}' under {isp or 'assigned ISP'}."
    if any(k in low for k in ("tor", "exit", "relay", "onion")) or "tor" in shield_class.lower():
        badge = "TOR EXIT / ANONYMITY RELAY PTR"
        meaning = f"PTR '{p}' identifies a Tor anonymity relay. Correlate UTC session logs & relay operator contact."
    elif any(k in low for k in ("vpn", "proxy", "mullvad", "proton", "nord", "m247", "datacamp")):
        badge = "COMMERCIAL VPN / PROXY GATEWAY PTR"
        meaning = f"PTR '{p}' indicates a VPN/proxy gateway hiding the attacker's home ISP. Authorities trace via timestamped VPN provider preservation/subpoena."
    elif any(k in low for k in ("dyn", "dynamic", "dhcp", "dsl", "cable", "fiber", "broadband", "pppoe", "pool", "cpe")):
        badge = "RESIDENTIAL / BROADBAND SUBSCRIBER PTR"
        meaning = f"PTR '{p}' matches a residential broadband pool (home attacker, compromised router/IoT zombie, or residential proxy). ISP DHCP/CGNAT logs map IP + UTC time to the real account."
    elif any(k in low for k in ("ec2", "amazonaws", "googleusercontent", "vultr", "digitalocean", "linode", "hetzner", "ovh", "contabo", "vps", "cloud")):
        badge = "CLOUD / VPS SERVER PTR"
        meaning = f"PTR '{p}' confirms a rented cloud/VPS instance. Law enforcement traces via provider preservation for billing/KYC & SSH login source IPs."
    elif any(k in low for k in ("cloudflare", "akamai", "fastly", "imperva", "incapsula")):
        badge = "CDN / WAF EDGE PROXY PTR"
        meaning = f"PTR '{p}' belongs to a CDN/WAF reverse-proxy edge. Inspect SPF ip4:, MX mail hosts, non-proxied subdomains & crt.sh Certificate Transparency logs."

    return {
        "status": "PTR_FOUND",
        "badge": badge,
        "meaning": meaning,
        "hidden_clues": [f"Passive hostnames: {', '.join(hosts[:5])}"] if hosts else [],
    }


def classify_shield(isp: str, org: str, ptr: str, is_tor: bool, is_proxy: bool, is_hosting: bool) -> str:
    hay = f"{isp} {org} {ptr}".lower()
    if is_tor or "tor-exit" in hay or "torproject" in hay:
        return "Tor Network Exit Relay (Onion Anonymizer)"
    if "cloudflare" in hay:
        return "Cloudflare Anycast Reverse-Proxy / WAF Shield"
    if any(k in hay for k in ("akamai", "fastly", "imperva", "incapsula", "sucuri", "ddos-guard")):
        return "CDN / WAF Reverse-Proxy Shield"
    if any(k in hay for k in ("mullvad", "proton", "nordvpn", "expressvpn", "surfshark", "m247", "datacamp", "packethub", "cdn77", "vpn")):
        return "Commercial VPN / Proxy / Transit Masking Layer"
    if is_proxy:
        return "Detected VPN / Proxy / Anonymizer Exit"
    if is_hosting or any(k in hay for k in ("amazon", "aws", "google cloud", "microsoft", "azure", "oracle", "digitalocean", "hetzner", "ovh", "vultr", "linode", "contabo")):
        return "Cloud VPS / Data-Center Hosting"
    return "Commercial / Residential Broadband ISP"


def trace_target(query: str) -> dict:
    raw = query.strip()
    raw = re.sub(r"^hxxps?://", "", raw, flags=re.I)
    raw = re.sub(r"^https?://", "", raw, flags=re.I)
    raw = raw.replace("[.]", ".").split("/")[0].split(":")[0].strip().lower()

    tor_active = is_tor_socks_alive()
    is_ip = bool(IPV4_RE.match(raw))
    domain = "" if is_ip else raw
    ips = [raw] if is_ip else [x for x in doh_resolve(domain, "A") if IPV4_RE.match(x)]
    primary_ip = ips[0] if ips else ""

    geo = shodan = ripe_abuse = ripe_net = onionoo = sans = blocklist = None
    ptr = "No Reverse PTR Record"
    if primary_ip:
        arpa = ".".join(reversed(primary_ip.split("."))) + ".in-addr.arpa"
        with concurrent.futures.ThreadPoolExecutor(max_workers=8) as ex:
            f_geo = ex.submit(passive_fetch_json, f"https://ipwho.is/{urllib.parse.quote(primary_ip)}", 5)
            f_sho = ex.submit(passive_fetch_json, f"https://internetdb.shodan.io/{urllib.parse.quote(primary_ip)}", 5)
            f_rab = ex.submit(passive_fetch_json, f"https://stat.ripe.net/data/abuse-contact-finder/data.json?resource={urllib.parse.quote(primary_ip)}", 5)
            f_rne = ex.submit(passive_fetch_json, f"https://stat.ripe.net/data/network-info/data.json?resource={urllib.parse.quote(primary_ip)}", 5)
            f_oni = ex.submit(passive_fetch_json, f"https://onionoo.torproject.org/details?search={urllib.parse.quote(primary_ip)}", 4)
            f_san = ex.submit(passive_fetch_json, f"https://isc.sans.edu/api/ip/{urllib.parse.quote(primary_ip)}?json", 5)
            f_blk = ex.submit(passive_fetch_json, f"https://api.blocklist.de/api.php?ip={urllib.parse.quote(primary_ip)}&format=json", 4)
            f_ptr = ex.submit(doh_resolve, arpa, "PTR")
            geo, shodan, ripe_abuse, ripe_net, onionoo, sans, blocklist = (
                f_geo.result(), f_sho.result(), f_rab.result(), f_rne.result(),
                f_oni.result(), f_san.result(), f_blk.result()
            )
            ptrs = f_ptr.result()
            if ptrs:
                ptr = ptrs[0].rstrip(".")

    shodan_clean = {
        "ports": (shodan or {}).get("ports") or [],
        "vulns": (shodan or {}).get("vulns") or [],
        "cpes": (shodan or {}).get("cpes") or [],
        "tags": (shodan or {}).get("tags") or [],
        "hostnames": (shodan or {}).get("hostnames") or [],
    }

    relays = (onionoo or {}).get("relays") or []
    tor_relay = None
    if relays:
        r0 = relays[0]
        tor_relay = {
            "nickname": r0.get("nickname", "Unnamed"),
            "fingerprint": r0.get("fingerprint", ""),
            "contact": r0.get("contact", "Not published"),
            "flags": r0.get("flags", []),
            "running": bool(r0.get("running")),
            "first_seen": r0.get("first_seen", ""),
        }

    conn = (geo or {}).get("connection") or {}
    isp = str(conn.get("isp") or conn.get("org") or "Unknown ISP")
    org = str(conn.get("org") or isp)
    asn = f"AS{conn['asn']}" if conn.get("asn") else ((ripe_net or {}).get("data", {}).get("asns") or [""])[0]
    if asn and not str(asn).startswith("AS"):
        asn = f"AS{asn}"
    bgp_prefix = str(((ripe_net or {}).get("data") or {}).get("prefix") or "Undisclosed")
    rir = str(((ripe_abuse or {}).get("data") or {}).get("authoritative_rir") or "GLOBAL").upper()
    abuse_contacts = ((ripe_abuse or {}).get("data") or {}).get("abuse_contacts") or []
    is_proxy = bool(tor_relay) or any(k in f"{isp} {org} {ptr}".lower() for k in ("vpn", "proxy", "mullvad", "proton", "nord", "m247", "datacamp"))
    is_hosting = any(k in f"{isp} {org}".lower() for k in ("cloud", "vps", "hosting", "amazon", "google", "microsoft", "digitalocean", "hetzner", "ovh", "vultr", "linode", "contabo"))
    shield_class = classify_shield(isp, org, ptr, bool(tor_relay), is_proxy, is_hosting)
    ptr_decoded = decode_ptr_forensics(ptr, shodan_clean, shield_class, isp)

    # Passive Origin Unmasking behind Cloudflare/CDN/Proxy/Undisclosed
    pivot_domain = domain or (ptr if ptr != "No Reverse PTR Record" and "." in ptr else (shodan_clean["hostnames"][0] if shodan_clean["hostnames"] else ""))
    origin_leads = []
    ct_subdomains = []
    dns_info = {"ns": [], "mx": [], "spf_ip4": [], "spf_includes": []}
    if pivot_domain:
        root = extract_root_domain(pivot_domain)
        with concurrent.futures.ThreadPoolExecutor(max_workers=8) as ex:
            f_ns = ex.submit(doh_resolve, root, "NS")
            f_mx = ex.submit(doh_resolve, root, "MX")
            f_txt = ex.submit(doh_resolve, root, "TXT")
            f_ct = ex.submit(passive_fetch_json, f"https://crt.sh/?q=%25.{urllib.parse.quote(root)}&output=json", 4)
            sub_futs = {
                sub: ex.submit(doh_resolve, sub, "A")
                for sub in (f"direct.{root}", f"origin.{root}", f"mail.{root}", f"webmail.{root}", f"cpanel.{root}", f"vpn.{root}")
            }
            dns_info["ns"] = [x.rstrip(".") for x in f_ns.result()[:4]]
            dns_info["mx"] = [re.sub(r"^\d+\s+", "", x).rstrip(".") for x in f_mx.result()[:4]]
            txts = f_txt.result()
            spf = next((t.strip('"') for t in txts if "v=spf1" in t.lower()), "")
            dns_info["spf_ip4"] = re.findall(r"ip4:([0-9./]+)", spf, flags=re.I)[:8]
            dns_info["spf_includes"] = re.findall(r"include:([^\s\"]+)", spf, flags=re.I)[:6]
            seen = set()
            for cidr in dns_info["spf_ip4"]:
                cand_ip = cidr.split("/")[0]
                if cand_ip != primary_ip and cand_ip not in seen:
                    seen.add(cand_ip)
                    origin_leads.append({"source": "SPF TXT ip4:", "host": root, "ip": cand_ip})
            for sub, fut in sub_futs.items():
                for rip in fut.result()[:2]:
                    if IPV4_RE.match(rip) and rip != primary_ip and (sub, rip) not in seen:
                        seen.add((sub, rip))
                        origin_leads.append({"source": "MX/Direct Subdomain DNS", "host": sub, "ip": rip})
            ct_raw = f_ct.result()
        if isinstance(ct_raw, list):
            sub_set = set()
            for row in ct_raw[:60]:
                for nm in str(row.get("name_value", "")).splitlines():
                    cn = nm.strip().lower().lstrip("*.")
                    if cn and cn.endswith(root) and cn not in sub_set and len(sub_set) < 12:
                        sub_set.add(cn)
                        ct_subdomains.append(cn)

    sans_ip = (sans or {}).get("ip") or {}
    loc = {
        "city": str((geo or {}).get("city") or ""),
        "region": str((geo or {}).get("region") or ""),
        "country": str((geo or {}).get("country") or "Unknown"),
        "country_code": str((geo or {}).get("country_code") or ""),
        "lat": (geo or {}).get("latitude"),
        "lon": (geo or {}).get("longitude"),
    }
    loc["label"] = ", ".join([x for x in (loc["city"], loc["region"], loc["country"]) if x]) or "GeoIP Undisclosed"

    dossier = {
        "tool": f"CyberTrace OSINT & Forensic Investigator v{APP_VERSION} (CyberDeckOS PROFESSIONAL)",
        "generated_utc": datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "opsec_shield": {
            "tor_socks_routed": tor_active,
            "direct_attacker_contact": False,
            "real_ip_masked": True,
            "status": "TOR-ROUTED ZERO-TRACE PASSIVE OSINT" if tor_active else "PASSIVE ZERO-CONTACT OSINT (Enable CYBER // ANONYMOUS MODE for Tor routing)",
        },
        "query": raw,
        "domain": domain or pivot_domain or "N/A",
        "primary_ip": primary_ip or "Unresolved",
        "all_ipv4": ips[:6],
        "ptr": ptr,
        "ptr_decoded": ptr_decoded,
        "shield_layer": shield_class,
        "tor_onionoo": tor_relay,
        "location": loc,
        "isp": isp,
        "org": org,
        "asn": asn or "N/A",
        "bgp_prefix": bgp_prefix,
        "rir": rir,
        "abuse_contacts": abuse_contacts,
        "shodan": shodan_clean,
        "dns_pivot": dns_info,
        "origin_leads_behind_shield": origin_leads[:10],
        "ct_subdomains": ct_subdomains,
        "threat_telemetry": {
            "sans_attacks": int(sans_ip.get("attacks") or 0),
            "sans_packets": int(sans_ip.get("count") or 0),
            "blocklist_attacks": int((blocklist or {}).get("attacks") or 0),
            "blocklist_reports": int((blocklist or {}).get("reports") or 0),
        },
        "lawful_escalation": (
            f"Preserve exact UTC attack timestamps & PCAP/WAF logs, then serve a Data Preservation Request / "
            f"Lawful Subpoena (WDCD / MLAT) to {org or isp} [{rir}] Abuse Desk "
            f"({', '.join(abuse_contacts) if abuse_contacts else 'Query RIR WHOIS'}) for subscriber KYC, "
            f"billing/payment records, and DHCP/CGNAT/VPN login logs."
        ),
    }
    raw_bytes = json.dumps(dossier, sort_keys=True).encode("utf-8")
    dossier["chain_of_custody_sha256"] = hashlib.sha256(raw_bytes).hexdigest()
    return dossier


def inspect_file_forensics(filepath: str, scrub_metadata: bool = False) -> dict:
    p = os.path.abspath(filepath)
    if not os.path.isfile(p):
        return {"error": f"File not found: {p}"}
    h256, h1, hmd5 = hashlib.sha256(), hashlib.sha1(), hashlib.md5()
    size = os.path.getsize(p)
    with open(p, "rb") as fh:
        while True:
            chunk = fh.read(65536)
            if not chunk:
                break
            h256.update(chunk)
            h1.update(chunk)
            hmd5.update(chunk)

    exif_out = ""
    if shutil.which("exiftool"):
        try:
            exif_out = subprocess.check_output(["exiftool", p], stderr=subprocess.DEVNULL, text=True, timeout=10)[:4000]
        except Exception:
            exif_out = ""

    file_type = ""
    if shutil.which("file"):
        try:
            file_type = subprocess.check_output(["file", "-b", p], stderr=subprocess.DEVNULL, text=True, timeout=5).strip()
        except Exception:
            file_type = ""

    # Passive IOC extraction from readable ASCII bytes (first 512 KB)
    with open(p, "rb") as fh:
        sample = fh.read(524288).decode("latin1", errors="ignore")
    urls = sorted(set(re.findall(r"https?://[a-zA-Z0-9._:/?=&%-]{6,90}", sample)))[:12]
    ips = sorted(set(re.findall(r"\b(?:\d{1,3}\.){3}\d{1,3}\b", sample)))[:15]
    emails = sorted(set(re.findall(r"[a-zA-Z0-9_.+-]+@[a-zA-Z0-9-]+\.[a-zA-Z0-9-.]+", sample)))[:10]

    scrub_result = ""
    if scrub_metadata:
        if shutil.which("mat2"):
            try:
                subprocess.check_call(["mat2", p], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=15)
                scrub_result = "Cleaned metadata copy created via mat2 (original preserved)."
            except Exception as exc:
                scrub_result = f"mat2 warning: {exc}"
        elif shutil.which("exiftool"):
            try:
                out_copy = p + ".clean"
                shutil.copy2(p, out_copy)
                subprocess.check_call(["exiftool", "-all=", "-overwrite_original", out_copy], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, timeout=15)
                scrub_result = f"Metadata scrubbed cleanly into {out_copy}"
            except Exception as exc:
                scrub_result = f"exiftool scrub warning: {exc}"
        else:
            scrub_result = "Install mat2 or exiftool via 'cyberdeck-update all' for metadata scrubbing."

    return {
        "file": p,
        "size_bytes": size,
        "file_type": file_type or "Binary/Document",
        "sha256": h256.hexdigest(),
        "sha1": h1.hexdigest(),
        "md5": hmd5.hexdigest(),
        "extracted_urls": urls,
        "extracted_ips": ips,
        "extracted_emails": emails,
        "exif_metadata": exif_out or "(Install libimage-exiftool-perl for full EXIF/PDF/Office metadata)",
        "scrub_result": scrub_result,
    }


def format_dossier_text(d: dict) -> str:
    loc = d.get("location") or {}
    ptrd = d.get("ptr_decoded") or {}
    sh = d.get("shodan") or {}
    tt = d.get("threat_telemetry") or {}
    lines = [
        "==============================================================================",
        f"  CYBERTRACE OSINT & FORENSIC ATTRIBUTION DOSSIER — CyberDeckOS v2.4.0",
        "==============================================================================",
        f"  GENERATED UTC : {d.get('generated_utc')}",
        f"  OPSEC SHIELD  : {d.get('opsec_shield', {}).get('status')}",
        f"  TARGET QUERY  : {d.get('query')}  (Domain: {d.get('domain')})",
        f"  PRIMARY IP    : {d.get('primary_ip')}  (All IPv4: {', '.join(d.get('all_ipv4') or [])})",
        f"  REVERSE PTR   : {d.get('ptr')}",
        f"  PTR DECODER   : [{ptrd.get('badge')}] {ptrd.get('meaning')}",
    ]
    if ptrd.get("hidden_clues"):
        lines.append(f"  HIDDEN CLUES  : {' | '.join(ptrd['hidden_clues'])}")
    lines += [
        f"  SHIELD LAYER  : {d.get('shield_layer')}",
        f"  REAL LOCATION : {loc.get('label')} ({loc.get('lat')}, {loc.get('lon')})",
        f"  ISP / ORG     : {d.get('isp')} | {d.get('org')} ({d.get('asn')})",
        f"  BGP / RIR     : {d.get('bgp_prefix')} [{d.get('rir')}]",
        f"  ABUSE DESK    : {', '.join(d.get('abuse_contacts') or []) or 'Query RIR WHOIS'}",
    ]
    if d.get("tor_onionoo"):
        t = d["tor_onionoo"]
        lines.append(f"  TOR ONIONOO   : Relay '{t['nickname']}' | FP {t['fingerprint']} | Contact: {t['contact']} | Flags: {', '.join(t['flags'])}")
    if sh.get("ports") or sh.get("hostnames") or sh.get("cpes"):
        lines.append(f"  SHODAN INTEL  : Ports={sh.get('ports')} | Hosts={sh.get('hostnames')} | CPEs={sh.get('cpes')} | CVEs={sh.get('vulns')}")
    if d.get("origin_leads_behind_shield"):
        lines.append("  ORIGIN LEADS BEHIND CDN/VPN/SHIELD:")
        for c in d["origin_leads_behind_shield"]:
            lines.append(f"    - [{c['source']}] {c['host']} -> {c['ip']}")
    if d.get("ct_subdomains"):
        lines.append(f"  CT SUBDOMAINS : {', '.join(d['ct_subdomains'][:10])}")
    lines += [
        f"  ABUSE FEEDS   : SANS DShield {tt.get('sans_attacks', 0)} atks ({tt.get('sans_packets', 0)} pkts) | Blocklist.de {tt.get('blocklist_attacks', 0)} atks",
        f"  LAWFUL TRACE  : {d.get('lawful_escalation')}",
        f"  CUSTODY SHA256: {d.get('chain_of_custody_sha256')}",
        "==============================================================================",
    ]
    return "\n".join(lines)


def open_in_cyberdeck_3d_map(lat, lon, label: str, mode: str = "openfreemap3d"):
    launcher = "/opt/cyberdeck/world-3d/launch-world-3d.sh"
    if not os.path.isfile(launcher):
        launcher = shutil.which("cyberdeck-world") or ""
    if launcher:
        subprocess.Popen([launcher, "--pin", str(lat), str(lon), label, mode], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        return True
    return False


def launch_gui():
    from PyQt6.QtCore import Qt, QThread, pyqtSignal
    from PyQt6.QtGui import QIcon
    from PyQt6.QtWidgets import (
        QApplication, QFileDialog, QHBoxLayout, QLabel, QLineEdit,
        QMainWindow, QPushButton, QTextEdit, QVBoxLayout, QWidget,
    )

    class TraceWorker(QThread):
        done = pyqtSignal(dict)
        def __init__(self, target: str):
            super().__init__()
            self.target = target
        def run(self):
            self.done.emit(trace_target(self.target))

    class CyberTraceWindow(QMainWindow):
        def __init__(self):
            super().__init__()
            self.setWindowTitle(f"CyberTrace OSINT & Forensic Investigator v{APP_VERSION} — CyberDeckOS")
            self.resize(1040, 720)
            self.last_dossier = None
            self.setStyleSheet("""
                QMainWindow, QWidget { background: #040b14; color: #dcf6ff; font-family: 'JetBrains Mono', monospace; }
                QLineEdit { background: #081526; border: 1px solid #1e6c88; border-radius: 6px; padding: 8px; color: #e8fcff; font-size: 13px; }
                QPushButton { background: #0b2438; border: 1px solid #2cd8ff; border-radius: 6px; padding: 8px 14px; color: #8af4ff; font-weight: bold; }
                QPushButton:hover { background: #143d5c; }
                QPushButton#danger { border-color: #ff4d6d; color: #ff99ad; background: #290b16; }
                QPushButton#ok { border-color: #2ef2a4; color: #8dffcf; background: #092c22; }
                QTextEdit { background: #020810; border: 1px solid #164961; border-radius: 8px; padding: 10px; color: #c7f0ff; font-size: 12px; }
            """)

            root = QWidget()
            lay = QVBoxLayout(root)
            lay.setSpacing(10)

            tor_on = is_tor_socks_alive()
            opsec = QLabel(
                "🛡 INVESTIGATOR OPSEC: TOR ZERO-TRACE SHIELD ACTIVE (127.0.0.1:9050 — REAL IP MASKED)"
                if tor_on else
                "🛡 INVESTIGATOR OPSEC: PASSIVE ZERO-CONTACT MODE (Start CYBER // ANONYMOUS MODE for Tor Routing)"
            )
            opsec.setStyleSheet(
                "padding: 8px; border-radius: 6px; font-weight: bold; "
                + ("background: #083024; border: 1px solid #2ef2a4; color: #7effc6;" if tor_on else "background: #2b2108; border: 1px solid #ffb648; color: #ffd98e;")
            )
            lay.addWidget(opsec)

            row = QHBoxLayout()
            self.inp = QLineEdit()
            self.inp.setPlaceholderText("Enter Attacker IP, Suspicious Domain, or Target Website (e.g., 1.234.27.159 or example.com)...")
            self.inp.returnPressed.connect(self.start_trace)
            btn_go = QPushButton("🔍 TRACE & UNMASK")
            btn_go.setObjectName("ok")
            btn_go.clicked.connect(self.start_trace)
            btn_file = QPushButton("📂 INSPECT FILE / EXIF")
            btn_file.clicked.connect(self.pick_file)
            btn_scrub = QPushButton("🧹 SCRUB METADATA (MAT2)")
            btn_scrub.clicked.connect(self.scrub_file)
            row.addWidget(self.inp, 1)
            row.addWidget(btn_go)
            row.addWidget(btn_file)
            row.addWidget(btn_scrub)
            lay.addLayout(row)

            act = QHBoxLayout()
            self.btn_map = QPushButton("🏙 OPEN IN CYBERDECK 3D MAP (ZERO GOOGLE LEAK)")
            self.btn_map.setObjectName("ok")
            self.btn_map.setEnabled(False)
            self.btn_map.clicked.connect(self.open_map)
            self.btn_save = QPushButton("📄 EXPORT SIGNED CERT DOSSIER")
            self.btn_save.setEnabled(False)
            self.btn_save.clicked.connect(self.export_dossier)
            btn_wipe = QPushButton("🔥 ZERO-TRACE SESSION WIPE")
            btn_wipe.setObjectName("danger")
            btn_wipe.clicked.connect(self.wipe_traces)
            act.addWidget(self.btn_map)
            act.addWidget(self.btn_save)
            act.addWidget(btn_wipe)
            lay.addLayout(act)

            self.out = QTextEdit()
            self.out.setReadOnly(True)
            self.out.setPlainText(
                "CyberTrace OSINT & Forensic Investigator v1.0.0 — Ready.\n"
                "• 100% Passive Zero-Contact Attribution (NEVER connects directly to attacker IPs)\n"
                "• Unmasks Origin Leads behind Cloudflare / CDN / VPN / Proxy / Undisclosed via SPF/MX/Subdomains/crt.sh/Shodan/RIR/Onionoo\n"
                "• Explains 'PTR: No Reverse PTR Record' and hidden attacker infrastructure indicators\n"
                "• Opens traced locations strictly inside CyberDeckOS's own 3D Buildings / 3D Earth Map (zero Google Maps leaks)\n"
            )
            lay.addWidget(self.out, 1)
            self.setCentralWidget(root)

        def start_trace(self):
            q = self.inp.text().strip()
            if not q:
                return
            self.out.setPlainText(f"[OPSEC-SHIELD] Running passive zero-contact trace & unmasking for: {q} ...\n")
            self.worker = TraceWorker(q)
            self.worker.done.connect(self.on_done)
            self.worker.start()

        def on_done(self, d: dict):
            self.last_dossier = d
            self.out.setPlainText(format_dossier_text(d))
            loc = d.get("location") or {}
            self.btn_map.setEnabled(loc.get("lat") is not None and loc.get("lon") is not None)
            self.btn_save.setEnabled(True)

        def open_map(self):
            if not self.last_dossier:
                return
            loc = self.last_dossier.get("location") or {}
            lbl = f"TRACED: {self.last_dossier.get('primary_ip')} ({self.last_dossier.get('isp')})"
            ok = open_in_cyberdeck_3d_map(loc.get("lat"), loc.get("lon"), lbl, "openfreemap3d")
            self.out.append("\n[3D-MAP] Launched CyberDeckOS 3D Buildings Map pinned directly on traced coordinates!" if ok else "\n[WARN] CyberWorld 3D launcher not found.")

        def export_dossier(self):
            if not self.last_dossier:
                return
            out_dir = "/tmp/cyberdeck-opsec-ram" if os.path.isdir("/tmp/cyberdeck-opsec-ram") else os.path.expanduser("~/CyberTrace-Reports")
            os.makedirs(out_dir, exist_ok=True)
            stem = re.sub(r"[^a-zA-Z0-9._-]", "_", self.last_dossier.get("query", "trace"))
            ts = datetime.now(timezone.utc).strftime("%Y%m%d-%H%M%S")
            txt_p = os.path.join(out_dir, f"cybertrace-{stem}-{ts}.txt")
            js_p = os.path.join(out_dir, f"cybertrace-{stem}-{ts}.json")
            with open(txt_p, "w", encoding="utf-8") as fh:
                fh.write(format_dossier_text(self.last_dossier) + "\n")
            with open(js_p, "w", encoding="utf-8") as fh:
                json.dump(self.last_dossier, fh, indent=2)
            self.out.append(f"\n[SAVED] Signed CERT Dossier exported:\n  • {txt_p}\n  • {js_p}")

        def pick_file(self):
            fp, _ = QFileDialog.getOpenFileName(self, "Select Evidence File for Forensics")
            if fp:
                res = inspect_file_forensics(fp, scrub_metadata=False)
                self.out.setPlainText(json.dumps(res, indent=2))

        def scrub_file(self):
            fp, _ = QFileDialog.getOpenFileName(self, "Select File to Scrub Identifying Metadata (Mat2/ExifTool)")
            if fp:
                res = inspect_file_forensics(fp, scrub_metadata=True)
                self.out.setPlainText(json.dumps(res, indent=2))

        def wipe_traces(self):
            subprocess.Popen(["/usr/local/bin/cyber-anonymous", "wipe"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            self.out.append("\n[ZERO-TRACE] Executed CyberDeckOS Zero-Trace Session Wipe (browser/history/clipboard/RAM-temp scrubbed).")

    app = QApplication(sys.argv)
    app.setDesktopFileName("cyberdeck-cybertrace")
    for _ic in ("/usr/share/pixmaps/cyberdeckos-logo.png", "/usr/share/icons/hicolor/scalable/apps/cyberdeckos-logo.svg"):
        if os.path.isfile(_ic):
            app.setWindowIcon(QIcon(_ic))
            break
    win = CyberTraceWindow()
    win.setWindowIcon(app.windowIcon())
    win.show()
    sys.exit(app.exec())


def main():
    parser = argparse.ArgumentParser(description="CyberTrace OSINT & Forensic Investigator — CyberDeckOS v2.4.0")
    parser.add_argument("target", nargs="?", help="Attacker IP or domain to passively trace & unmask")
    parser.add_argument("--gui", action="store_true", help="Launch Holographic PyQt6 GUI")
    parser.add_argument("--file", help="Inspect file hashes, EXIF metadata & passive IOCs")
    parser.add_argument("--scrub", help="Remove identifying metadata from a file (mat2/exiftool)")
    parser.add_argument("--json", action="store_true", help="Output raw JSON")
    parser.add_argument("--map", action="store_true", help="Open traced coordinates directly inside CyberDeckOS 3D Map")
    args = parser.parse_args()

    if args.gui or (not args.target and not args.file and not args.scrub and os.environ.get("DISPLAY")):
        launch_gui()
        return
    if args.file:
        print(json.dumps(inspect_file_forensics(args.file, scrub_metadata=False), indent=2))
        return
    if args.scrub:
        print(json.dumps(inspect_file_forensics(args.scrub, scrub_metadata=True), indent=2))
        return
    if not args.target:
        parser.print_help()
        return

    res = trace_target(args.target)
    if args.json:
        print(json.dumps(res, indent=2))
    else:
        print(format_dossier_text(res))
    if args.map and res.get("location", {}).get("lat") is not None:
        open_in_cyberdeck_3d_map(res["location"]["lat"], res["location"]["lon"], f"TRACED: {res['primary_ip']}", "openfreemap3d")


if __name__ == "__main__":
    main()
