#!/usr/bin/env python3
"""
=============================================================================
CyberDeckOS — Tor-First Multi-Hop Residential & Public Proxy Local Bridge
File   : /opt/cyberdeck/cyber-anonymous-mode/relay_bridge.py
Listen : 127.0.0.1:1088 (HTTP CONNECT + Plain HTTP proxy for CyberBrowser,
         Chromium, curl, Python, and desktop apps)
Chain  : Local App -> 127.0.0.1:1088 -> Tor SOCKS5 (127.0.0.1:9050)
                   -> Upstream Residential / Public Proxy (SOCKS5 or HTTP/HTTPS,
                      with optional user:pass auth) -> Internet!
Privacy: Real machine IP & Real ISP NEVER touch the upstream proxy!
         Credentials live strictly in chmod 600 /run/cyber-anonymous/relay_auth.json.
=============================================================================
"""

import base64
import json
import os
import select
import signal
import socket
import struct
import sys
import threading
from pathlib import Path

AUTH_FILE = Path("/run/cyber-anonymous/relay_auth.json")
LISTEN_HOST = "127.0.0.1"
LISTEN_PORT = 1088
TOR_HOST = "127.0.0.1"
TOR_PORT = 9050


def load_upstream() -> dict:
    try:
        if AUTH_FILE.exists():
            return json.loads(AUTH_FILE.read_text(encoding="utf-8"))
    except Exception:
        pass
    return {}


def socks5_connect(sock: socket.socket, dst_host: str, dst_port: int, user: str = "", pwd: str = ""):
    """Perform RFC 1928 SOCKS5 handshake (+ optional RFC 1929 user/pass auth) with remote DNS."""
    if user:
        sock.sendall(b"\x05\x02\x00\x02")
    else:
        sock.sendall(b"\x05\x01\x00")
    resp = _recv_exact(sock, 2)
    if len(resp) != 2 or resp[0] != 5:
        raise OSError("Invalid SOCKS5 greeting")
    method = resp[1]
    if method == 2:
        ub = user.encode("utf-8")[:255]
        pb = pwd.encode("utf-8")[:255]
        sock.sendall(b"\x01" + bytes([len(ub)]) + ub + bytes([len(pb)]) + pb)
        aresp = _recv_exact(sock, 2)
        if len(aresp) != 2 or aresp[1] != 0:
            raise OSError("SOCKS5 upstream proxy authentication failed")
    elif method != 0:
        raise OSError(f"Unsupported SOCKS5 auth method: {method}")

    hb = dst_host.encode("idna")[:255]
    req = b"\x05\x01\x00\x03" + bytes([len(hb)]) + hb + struct.pack("!H", int(dst_port))
    sock.sendall(req)
    hdr = _recv_exact(sock, 4)
    if len(hdr) != 4 or hdr[1] != 0:
        raise OSError(f"SOCKS5 CONNECT failed (code={hdr[1] if len(hdr) > 1 else -1})")
    atyp = hdr[3]
    if atyp == 1:
        _recv_exact(sock, 6)
    elif atyp == 3:
        ln = _recv_exact(sock, 1)[0]
        _recv_exact(sock, ln + 2)
    elif atyp == 4:
        _recv_exact(sock, 18)


def http_proxy_connect(sock: socket.socket, dst_host: str, dst_port: int, user: str = "", pwd: str = ""):
    """Tunnel through an upstream HTTP/HTTPS CONNECT proxy (supports Basic Proxy-Authorization)."""
    hdrs = [
        f"CONNECT {dst_host}:{dst_port} HTTP/1.1",
        f"Host: {dst_host}:{dst_port}",
        "Proxy-Connection: Keep-Alive",
    ]
    if user:
        tok = base64.b64encode(f"{user}:{pwd}".encode("utf-8")).decode("ascii")
        hdrs.append(f"Proxy-Authorization: Basic {tok}")
    sock.sendall(("\r\n".join(hdrs) + "\r\n\r\n").encode("ascii"))
    buf = b""
    while b"\r\n\r\n" not in buf and len(buf) < 8192:
        chunk = sock.recv(1024)
        if not chunk:
            break
        buf += chunk
    first = buf.split(b"\r\n", 1)[0].decode("latin1", "ignore")
    if " 200" not in first:
        raise OSError(f"Upstream HTTP proxy rejected CONNECT: {first}")


def _recv_exact(sock: socket.socket, n: int) -> bytes:
    buf = bytearray()
    while len(buf) < n:
        chunk = sock.recv(n - len(buf))
        if not chunk:
            break
        buf.extend(chunk)
    return bytes(buf)


def open_chained_tunnel(dst_host: str, dst_port: int) -> socket.socket:
    cfg = load_upstream()
    proto = str(cfg.get("proto", "socks5")).lower()
    up_host = str(cfg.get("host", "")).strip().lower()
    up_port = int(cfg.get("port", 0) or 0)
    up_user = str(cfg.get("user", "") or "")
    up_pass = str(cfg.get("password", "") or "")

    # Loopback self-loop guard: Tor REFUSES to exit to 127.0.0.1/localhost!
    # If upstream is Tor's own port (9050/9040/1088), route directly via Tor (:9050) with zero self-loop.
    is_loopback = up_host in ("127.0.0.1", "localhost", "::1", "0.0.0.0")
    if is_loopback and up_port in (TOR_PORT, 9040, LISTEN_PORT):
        s = socket.create_connection((TOR_HOST, TOR_PORT), timeout=20)
        s.settimeout(25)
        socks5_connect(s, dst_host, dst_port)
        return s

    # If upstream is another local tunnel port (e.g. SSH SOCKS5 127.0.0.1:1080), connect locally;
    # fall back cleanly to Tor (:9050) if that local tunnel isn't open!
    if is_loopback and up_port > 0:
        try:
            s = socket.create_connection(("127.0.0.1", up_port), timeout=8)
            s.settimeout(25)
            if proto in ("http", "https"):
                http_proxy_connect(s, dst_host, dst_port, up_user, up_pass)
            else:
                socks5_connect(s, dst_host, dst_port, up_user, up_pass)
            return s
        except Exception:
            s = socket.create_connection((TOR_HOST, TOR_PORT), timeout=20)
            s.settimeout(25)
            socks5_connect(s, dst_host, dst_port)
            return s

    # Step 1: ALWAYS connect to local Tor SOCKS5 first (Zero Real-ISP Exposure!)
    s = socket.create_connection((TOR_HOST, TOR_PORT), timeout=20)
    s.settimeout(25)

    if not up_host or not up_port:
        # Pure Tor fallback if no upstream relay configured
        socks5_connect(s, dst_host, dst_port)
        return s

    # Step 2: Connect through Tor to the external Residential/Public proxy!
    socks5_connect(s, up_host, up_port)

    # Step 3: Ask the upstream Residential/Public proxy to connect to final target!
    if proto in ("http", "https"):
        http_proxy_connect(s, dst_host, dst_port, up_user, up_pass)
    else:
        socks5_connect(s, dst_host, dst_port, up_user, up_pass)
    return s


def pipe_sockets(a: socket.socket, b: socket.socket):
    a.setblocking(False)
    b.setblocking(False)
    try:
        while True:
            r, _, _ = select.select([a, b], [], [], 60.0)
            if not r:
                break
            for src in r:
                dst = b if src is a else a
                try:
                    data = src.recv(16384)
                except BlockingIOError:
                    continue
                if not data:
                    return
                dst.sendall(data)
    except Exception:
        pass


def handle_client(client: socket.socket):
    upstream = None
    try:
        client.settimeout(15)
        peek = client.recv(8192)
        if not peek:
            return
        # Support BOTH local SOCKS5 (first byte 0x05) AND HTTP/HTTPS CONNECT!
        if peek[0] == 5:
            # Minimal local SOCKS5 server (no-auth loopback only)
            client.sendall(b"\x05\x00")
            req = client.recv(1024)
            if len(req) < 7 or req[1] != 1:
                client.sendall(b"\x05\x07\x00\x01\x00\x00\x00\x00\x00\x00")
                return
            atyp = req[3]
            if atyp == 1:
                dst_host = socket.inet_ntoa(req[4:8])
                dst_port = struct.unpack("!H", req[8:10])[0]
            elif atyp == 3:
                ln = req[4]
                dst_host = req[5:5 + ln].decode("utf-8", "ignore")
                dst_port = struct.unpack("!H", req[5 + ln:7 + ln])[0]
            elif atyp == 4:
                dst_host = socket.inet_ntop(socket.AF_INET6, req[4:20])
                dst_port = struct.unpack("!H", req[20:22])[0]
            else:
                return
            upstream = open_chained_tunnel(dst_host, dst_port)
            client.sendall(b"\x05\x00\x00\x01\x00\x00\x00\x00\x00\x00")
            pipe_sockets(client, upstream)
            return

        # HTTP / HTTPS Proxy Request
        head_end = peek.find(b"\r\n\r\n")
        raw = peek
        while head_end == -1 and len(raw) < 32768:
            more = client.recv(4096)
            if not more:
                break
            raw += more
            head_end = raw.find(b"\r\n\r\n")
        first_line = raw.split(b"\r\n", 1)[0].decode("latin1", "ignore")
        parts = first_line.split()
        if len(parts) < 2:
            return
        method, target = parts[0].upper(), parts[1]
        if method == "CONNECT":
            if ":" in target:
                dst_host, dp = target.rsplit(":", 1)
                dst_port = int(dp)
            else:
                dst_host, dst_port = target, 443
            upstream = open_chained_tunnel(dst_host.strip("[]"), dst_port)
            client.sendall(b"HTTP/1.1 200 Connection Established\r\n\r\n")
            pipe_sockets(client, upstream)
        else:
            # Plain HTTP request forwarding
            from urllib.parse import urlsplit
            u = urlsplit(target)
            dst_host = u.hostname or ""
            dst_port = u.port or 80
            if not dst_host:
                return
            path_q = u.path or "/"
            if u.query:
                path_q += "?" + u.query
            ver = parts[2] if len(parts) >= 3 else "HTTP/1.1"
            rest = raw.split(b"\r\n", 1)[1] if b"\r\n" in raw else b"\r\n"
            rebuilt = f"{method} {path_q} {ver}\r\n".encode("latin1") + rest
            upstream = open_chained_tunnel(dst_host, dst_port)
            upstream.sendall(rebuilt)
            pipe_sockets(client, upstream)
    except Exception:
        try:
            client.sendall(b"HTTP/1.1 502 Bad Gateway\r\nConnection: close\r\n\r\n")
        except Exception:
            pass
    finally:
        for sk in (upstream, client):
            if sk:
                try:
                    sk.close()
                except Exception:
                    pass


def main() -> int:
    srv = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
    srv.bind((LISTEN_HOST, LISTEN_PORT))
    srv.listen(64)

    def _stop(_sig, _frm):
        try:
            srv.close()
        except Exception:
            pass
        sys.exit(0)

    signal.signal(signal.SIGTERM, _stop)
    signal.signal(signal.SIGINT, _stop)

    while True:
        try:
            cli, _ = srv.accept()
            threading.Thread(target=handle_client, args=(cli,), daemon=True).start()
        except OSError:
            break
    return 0


if __name__ == "__main__":
    sys.exit(main())
