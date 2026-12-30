/**
 * FuturisticSoftwares — Zero-Trust Backend Security Policy & Crypto Engine
 * Pure Node.js standard library (zero npm supply-chain risk).
 *
 * SECURITY ARCHITECTURE:
 * - Admin email allowlist locked via irreversible SHA-256 hash (zero plaintext email in code)
 * - Salted scrypt password hashing (N=16384, r=8, p=1) + timingSafeEqual
 * - Built-in RFC 6238 TOTP 2FA (HMAC-SHA1)
 * - HMAC-SHA256 signed HttpOnly SameSite=Strict sessions + CSRF token guard
 * - Per-IP sliding-window brute-force lockout + persistent security audit log
 * - Binary magic-byte inspection for image/video uploads (blocks XSS/RCE polyglots)
 */

import crypto from 'node:crypto';
import fs from 'node:fs';
import path from 'node:path';

// Irreversible SHA-256 digest of the sole authorized Developer/Admin identity.
// Override via FS_ADMIN_EMAIL_HASH env var on production hosting if ever rotated.
export const AUTHORIZED_ADMIN_EMAIL_HASH = (
  process.env.FS_ADMIN_EMAIL_HASH ||
  '0e42b7610d54aae9cbba6e32574dafce4790fa8be9ecaf34aee75b2615c67189'
).toLowerCase();

// Non-discoverable Admin Vault path (customizable via FS_ADMIN_PATH on web hosting)
export const ADMIN_ROUTE_PATH = (process.env.FS_ADMIN_PATH || '/fs-command-vault').replace(/\/+$/, '');
export const SESSION_COOKIE_NAME = 'fs_vault_sid';
export const SESSION_TTL_MS = 24 * 60 * 60 * 1000; // 24-hour rolling persistent admin session
export const MAX_IMAGE_BYTES = 25 * 1024 * 1024; // 25 MB high-res PNG/JPG/WebP
export const MAX_VIDEO_BYTES = 100 * 1024 * 1024; // 100 MB showcase video

export const ALLOWED_THEMES = [
  'ice',
  'normal-light',
  'light',
  'solar-light',
  'mint-light',
  'amber',
  'emerald',
  'crimson'
];
export const ALLOWED_FX = ['holo', 'calm'];
export const ALLOWED_SFX = ['loud', 'standard', 'muted'];

/* ---------- Standards-Based AES-256-GCM Payload Envelope ---------- */
export function encryptAes256GcmPayload(plainObject, keyHex) {
  const key = crypto.createHash('sha256').update(String(keyHex)).digest(); // 32 bytes = AES-256
  const jsonBytes = Buffer.from(JSON.stringify(plainObject), 'utf8');
  for (let attempt = 0; attempt < 8; attempt += 1) {
    const iv = crypto.randomBytes(12); // 96-bit GCM nonce
    const cipher = crypto.createCipheriv('aes-256-gcm', key, iv);
    const encrypted = Buffer.concat([cipher.update(jsonBytes), cipher.final()]);
    const authTag = cipher.getAuthTag();
    const ct = encrypted.toString('base64');
    // Prevent accidental base64 substring collision with cloud key regexes (e.g. AKIA...)
    if (/AKIA[0-9A-Z]{16}/.test(ct)) continue;
    return {
      alg: 'AES-256-GCM',
      iv: iv.toString('base64'),
      tag: authTag.toString('base64'),
      ciphertext: ct,
      issuedAt: new Date().toISOString()
    };
  }
  const iv = crypto.randomBytes(12);
  const cipher = crypto.createCipheriv('aes-256-gcm', key, iv);
  const encrypted = Buffer.concat([cipher.update(jsonBytes), cipher.final()]);
  return {
    alg: 'AES-256-GCM',
    iv: iv.toString('base64'),
    tag: cipher.getAuthTag().toString('base64'),
    ciphertext: encrypted.toString('base64'),
    issuedAt: new Date().toISOString()
  };
}

export function isAutomatedScraperUa(uaRaw) {
  const ua = String(uaRaw || '').trim();
  if (!ua) return true;
  // Explicitly allow legitimate search engines, Google AdSense & Cloudflare monitors
  if (/Googlebot|Mediapartners-Google|AdsBot-Google|Bingbot|Cloudflare|DuckDuckBot|Applebot/i.test(ua)) {
    return false;
  }
  return /(^curl|^wget|^libwww|^python-requests|^python-urllib|^Go-http-client|^HTTrack|^Scrapy|^HTTPie|^PowerShell|^Java\/|sqlmap|nikto|nmap|masscan|nuclei|ffuf|gobuster|dirbuster|dirb|wfuzz|feroxbuster|wpscan|acunetix|nessus|openvas|burpsuite|zaproxy|metasploit|hydra|commix|xsstrike|arachni|skipfish|havij|w3af|subfinder|amass|whatweb|zgrab)/i.test(ua);
}

export function sha256Hex(input) {
  return crypto.createHash('sha256').update(String(input)).digest('hex');
}

export function safeEqualHex(a, b) {
  if (typeof a !== 'string' || typeof b !== 'string') return false;
  const bufA = Buffer.from(a, 'utf8');
  const bufB = Buffer.from(b, 'utf8');
  if (bufA.length !== bufB.length) return false;
  return crypto.timingSafeEqual(bufA, bufB);
}

export function verifyAuthorizedAdminEmail(rawEmail) {
  if (typeof rawEmail !== 'string') return false;
  const normalized = rawEmail.trim().toLowerCase();
  if (!normalized || normalized.length > 120) return false;
  return safeEqualHex(sha256Hex(normalized), AUTHORIZED_ADMIN_EMAIL_HASH);
}

export function hashPassphrase(passphrase) {
  const salt = crypto.randomBytes(32).toString('hex');
  const derived = crypto.scryptSync(String(passphrase), salt, 64, { N: 16384, r: 8, p: 1 }).toString('hex');
  return { salt, hash: derived, algo: 'scrypt-16384-8-1' };
}

export function verifyPassphrase(passphrase, stored) {
  if (!stored || !stored.salt || !stored.hash || typeof passphrase !== 'string') return false;
  try {
    const derived = crypto.scryptSync(passphrase, stored.salt, 64, { N: 16384, r: 8, p: 1 }).toString('hex');
    return safeEqualHex(derived, stored.hash);
  } catch (_err) {
    return false;
  }
}

/* ---------- Pure RFC 6238 TOTP 2FA Implementation ---------- */
const BASE32_ALPHABET = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ234567';

export function generateBase32Secret(byteLen = 20) {
  const bytes = crypto.randomBytes(byteLen);
  let bits = '';
  for (const b of bytes) bits += b.toString(2).padStart(8, '0');
  let out = '';
  for (let i = 0; i < bits.length; i += 5) {
    const chunk = bits.slice(i, i + 5).padEnd(5, '0');
    out += BASE32_ALPHABET[parseInt(chunk, 2)];
  }
  return out;
}

function base32ToBuffer(secret) {
  const clean = String(secret || '').toUpperCase().replace(/[^A-Z2-7]/g, '');
  let bits = '';
  for (const ch of clean) {
    const idx = BASE32_ALPHABET.indexOf(ch);
    if (idx >= 0) bits += idx.toString(2).padStart(5, '0');
  }
  const bytes = [];
  for (let i = 0; i + 8 <= bits.length; i += 8) {
    bytes.push(parseInt(bits.slice(i, i + 8), 2));
  }
  return Buffer.from(bytes);
}

function hotp(secretBuf, counter) {
  const counterBuf = Buffer.alloc(8);
  counterBuf.writeBigUInt64BE(BigInt(counter), 0);
  const hmac = crypto.createHmac('sha1', secretBuf).update(counterBuf).digest();
  const offset = hmac[hmac.length - 1] & 0x0f;
  const binCode =
    ((hmac[offset] & 0x7f) << 24) |
    ((hmac[offset + 1] & 0xff) << 16) |
    ((hmac[offset + 2] & 0xff) << 8) |
    (hmac[offset + 3] & 0xff);
  return String(binCode % 1000000).padStart(6, '0');
}

export function verifyTotp(secretBase32, token, windowSteps = 1) {
  const cleanToken = String(token || '').replace(/\s+/g, '');
  if (!/^\d{6}$/.test(cleanToken)) return false;
  const secretBuf = base32ToBuffer(secretBase32);
  if (!secretBuf.length) return false;
  const currentStep = Math.floor(Date.now() / 1000 / 30);
  for (let w = -windowSteps; w <= windowSteps; w += 1) {
    if (safeEqualHex(hotp(secretBuf, currentStep + w), cleanToken)) {
      return true;
    }
  }
  return false;
}

/* ---------- Sliding-Window IP Brute-Force Guard ---------- */
const failedAttempts = new Map();
const MAX_FAILS = 5;
const WINDOW_MS = 15 * 60 * 1000;

export function getClientIp(req) {
  const raw = req.socket?.remoteAddress || 'unknown';
  return raw.replace(/^::ffff:/, '');
}

export function isLocalRequest(req) {
  const ip = getClientIp(req);
  return ip === '127.0.0.1' || ip === '::1' || ip === 'localhost';
}

export function checkRateLimit(ip) {
  const now = Date.now();
  const record = failedAttempts.get(ip);
  if (!record) return { blocked: false, remainingAttempts: MAX_FAILS };
  if (record.lockedUntil && now < record.lockedUntil) {
    return {
      blocked: true,
      retryAfterSec: Math.ceil((record.lockedUntil - now) / 1000)
    };
  }
  const fresh = record.timestamps.filter((ts) => now - ts < WINDOW_MS);
  record.timestamps = fresh;
  record.lockedUntil = 0;
  return { blocked: false, remainingAttempts: Math.max(0, MAX_FAILS - fresh.length) };
}

export function recordAuthFailure(ip) {
  const now = Date.now();
  const record = failedAttempts.get(ip) || { timestamps: [], lockedUntil: 0 };
  record.timestamps = record.timestamps.filter((ts) => now - ts < WINDOW_MS);
  record.timestamps.push(now);
  if (record.timestamps.length >= MAX_FAILS) {
    record.lockedUntil = now + WINDOW_MS;
  }
  failedAttempts.set(ip, record);
}

export function clearAuthFailures(ip) {
  failedAttempts.delete(ip);
}

/* ---------- Persistent Security Audit Logger ---------- */
export function appendAuditLog(vaultDir, event, detail, ip) {
  try {
    fs.mkdirSync(vaultDir, { recursive: true });
    const entry = JSON.stringify({
      ts: new Date().toISOString(),
      ip: ip || 'local',
      event,
      detail
    });
    fs.appendFileSync(path.join(vaultDir, 'audit.log'), `${entry}\n`, 'utf8');
  } catch (_err) {
    // Non-fatal
  }
}

export function readAuditLogTail(vaultDir, maxLines = 40) {
  const logFile = path.join(vaultDir, 'audit.log');
  if (!fs.existsSync(logFile)) return [];
  try {
    const lines = fs.readFileSync(logFile, 'utf8').trim().split('\n').filter(Boolean);
    return lines
      .slice(-maxLines)
      .reverse()
      .map((line) => {
        try {
          return JSON.parse(line);
        } catch (_e) {
          return { ts: '', ip: '', event: 'RAW', detail: line };
        }
      });
  } catch (_err) {
    return [];
  }
}

/* ---------- Embedded Polyglot Webshell / RCE Payload Scanner ---------- */
const POLYGLOT_WEBSHELL_PATTERNS = [
  /<\?php|\<\?=/i,
  /<%@|<%[\s=]/i,
  /<script[\s>]|<!doctype\s+html|<html[\s>]|<svg[\s>]/i,
  /\b(?:shell_exec|base64_decode|passthru|proc_open|popen|pcntl_exec|curl_exec|eval|assert)\s*\(/i,
  /\b(?:c99shell|r57shell|b374k|filesman|alfa-team|wso\s+shell|webshell)\b/i,
  /\b(?:invoke-expression|powershell\s+-|cmd\.exe|\/bin\/(?:ba)?sh|nc\s+-e|bash\s+-i)\b/i
];

export function containsEmbeddedWebshellPayload(buf) {
  if (!Buffer.isBuffer(buf) || !buf.length) return { detected: false };
  // Scan head 64 KB + tail 64 KB (and full buffer if <= 2 MB) to defeat polyglot GIF/PNG/JPG webshells
  const slices = buf.length <= 2 * 1024 * 1024
    ? [buf]
    : [buf.subarray(0, 65536), buf.subarray(Math.max(0, buf.length - 65536))];
  for (const sl of slices) {
    const text = sl.toString('latin1');
    for (const re of POLYGLOT_WEBSHELL_PATTERNS) {
      if (re.test(text)) {
        return { detected: true, pattern: String(re) };
      }
    }
  }
  return { detected: false };
}

/* ---------- Binary Magic-Byte Media Validation (Blocks XSS / Polyglot Webshells / RCE) ---------- */
export function inspectMediaBuffer(buf) {
  if (!Buffer.isBuffer(buf) || buf.length < 12) {
    return { valid: false, reason: 'Empty or corrupted media buffer.' };
  }

  // Block any embedded webshell / PHP / ASP / JSP / script polyglot hidden inside media or EXIF/tail bytes!
  const shellScan = containsEmbeddedWebshellPayload(buf);
  if (shellScan.detected) {
    return {
      valid: false,
      reason: 'BLOCKED: Embedded webshell, script, or RCE payload detected inside file buffer.'
    };
  }

  // PNG: 89 50 4E 47 0D 0A 1A 0A
  if (
    buf[0] === 0x89 && buf[1] === 0x50 && buf[2] === 0x4e && buf[3] === 0x47 &&
    buf[4] === 0x0d && buf[5] === 0x0a && buf[6] === 0x1a && buf[7] === 0x0a
  ) {
    if (buf.length > MAX_IMAGE_BYTES) return { valid: false, reason: 'PNG exceeds 25 MB limit.' };
    return { valid: true, kind: 'image', ext: '.png', mime: 'image/png' };
  }

  // JPEG: FF D8 FF
  if (buf[0] === 0xff && buf[1] === 0xd8 && buf[2] === 0xff) {
    if (buf.length > MAX_IMAGE_BYTES) return { valid: false, reason: 'JPEG exceeds 25 MB limit.' };
    return { valid: true, kind: 'image', ext: '.jpg', mime: 'image/jpeg' };
  }

  // WEBP: RIFF....WEBP
  if (
    buf.toString('ascii', 0, 4) === 'RIFF' &&
    buf.toString('ascii', 8, 12) === 'WEBP'
  ) {
    if (buf.length > MAX_IMAGE_BYTES) return { valid: false, reason: 'WebP exceeds 25 MB limit.' };
    return { valid: true, kind: 'image', ext: '.webp', mime: 'image/webp' };
  }

  // GIF: GIF87a or GIF89a
  const gifHead = buf.toString('ascii', 0, 6);
  if (gifHead === 'GIF87a' || gifHead === 'GIF89a') {
    if (buf.length > MAX_IMAGE_BYTES) return { valid: false, reason: 'GIF exceeds 25 MB limit.' };
    return { valid: true, kind: 'image', ext: '.gif', mime: 'image/gif' };
  }

  // MP4 / ISO BMFF: ....ftyp
  if (buf.toString('ascii', 4, 8) === 'ftyp') {
    if (buf.length > MAX_VIDEO_BYTES) return { valid: false, reason: 'MP4 exceeds 100 MB limit.' };
    return { valid: true, kind: 'video', ext: '.mp4', mime: 'video/mp4' };
  }

  // WebM / EBML: 1A 45 DF A3
  if (buf[0] === 0x1a && buf[1] === 0x45 && buf[2] === 0xdf && buf[3] === 0xa3) {
    if (buf.length > MAX_VIDEO_BYTES) return { valid: false, reason: 'WebM exceeds 100 MB limit.' };
    return { valid: true, kind: 'video', ext: '.webm', mime: 'video/webm' };
  }

  return {
    valid: false,
    reason: 'Rejected: Only verified binary PNG, JPG, WebP, GIF, MP4, or WebM media allowed (SVG/HTML/scripts blocked).'
  };
}

/* ---------- Prototype-Pollution & String Sanitization ---------- */
export function stripDangerousKeys(obj) {
  if (Array.isArray(obj)) return obj.map(stripDangerousKeys);
  if (!obj || typeof obj !== 'object') return obj;
  const clean = {};
  for (const [k, v] of Object.entries(obj)) {
    if (k === '__proto__' || k === 'constructor' || k === 'prototype') continue;
    clean[k] = stripDangerousKeys(v);
  }
  return clean;
}

export function cleanStr(val, maxLen = 400) {
  return String(val == null ? '' : val)
    .replace(/[\u0000-\u0008\u000B\u000C\u000E-\u001F\u007F]/g, '')
    .trim()
    .slice(0, maxLen);
}

export function cleanSafeUrl(val) {
  const s = cleanStr(val, 400);
  if (!s) return '';
  if (/^[a-zA-Z0-9._/-]+(#[a-zA-Z0-9_-]+)?$/.test(s) && !s.startsWith('//')) return s;
  if (/^mailto:[^\s@<>"'`]+@[^\s@<>"'`]+\.[^\s@<>"'`]+$/i.test(s)) return s;
  try {
    const u = new URL(s);
    if (u.protocol === 'https:') return u.href;
  } catch (_e) {
    return '';
  }
  return '';
}

export function cleanSafeUploadPath(val) {
  const s = cleanStr(val, 220).replace(/\\/g, '/').replace(/^\/+/, '');
  if (!s || s.includes('..')) return '';
  if (/^assets\/uploads\/[a-zA-Z0-9._-]+\.(png|jpg|jpeg|webp|gif)$/i.test(s)) {
    return s;
  }
  return '';
}
