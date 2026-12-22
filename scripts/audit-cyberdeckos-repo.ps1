<#
.SYNOPSIS
  CyberDeckOS Public-Repository Zero-Leak Security & Integrity Auditor
.DESCRIPTION
  Verifies .gitignore coverage, scans tracked/publishable text files for
  accidental API keys, private keys, tokens, VPN secrets, verifies JSON syntax,
  and checks for prohibited binary artifacts outside gitignored local build dirs
  (wsl/, live-build/work/, live-build/out/, root CyberDeckOS.iso).
#>

$ErrorActionPreference = 'Stop'
$RepoRoot = Split-Path -Parent $PSScriptRoot
$Failures = 0

Write-Host "==============================================================" -ForegroundColor Cyan
Write-Host "  CYBERDECKOS PROFESSIONAL // PUBLIC REPO SECURITY AUDITOR" -ForegroundColor Cyan
Write-Host "==============================================================" -ForegroundColor Cyan

# 1. Verify hardened .gitignore rules exist
$GitIgnorePath = Join-Path $RepoRoot '.gitignore'
if (-not (Test-Path $GitIgnorePath)) {
  Write-Host "[FAIL] Missing .gitignore!" -ForegroundColor Red
  $Failures++
} else {
  $gi = Get-Content -Raw $GitIgnorePath
  foreach ($must in @('wsl/', '*.iso', '*.vdi', '*.vhdx', '.env', '*.pem', '*.key', '*.ovpn', '*.pcap', 'evidence/', 'secrets/', 'docs/', '*GUIDE*.md', '*HOW-TO*.md')) {
    if ($gi -notmatch [regex]::Escape($must)) {
      Write-Host "[FAIL] .gitignore missing critical rule: $must" -ForegroundColor Red
      $Failures++
    }
  }
}

# 2. Scan files excluding strictly gitignored local runtime/build directories
$IgnoredDirRegex = '\\(\.git|wsl|live-build\\work|live-build\\out|apps\\cyberbrowser\\dist)\\'
$ProhibitedExts = @('.vdi', '.vmdk', '.vhdx', '.ova', '.qcow2', '.pem', '.key', '.p12', '.pfx', '.ovpn', '.pcap', '.pcapng')
$AllFiles = Get-ChildItem -Path $RepoRoot -Recurse -File -Force | Where-Object {
  $_.FullName -notmatch $IgnoredDirRegex
}

foreach ($f in $AllFiles) {
  if ($f.Name -like '.env*' -and $f.Name -ne '.env.example') {
    Write-Host "[FAIL] Prohibited .env file detected: $($f.FullName)" -ForegroundColor Red
    $Failures++
  }
  # Allow only gitignored local build outputs (CyberDeckOS.iso at root or versions/v*/ archives)
  if ($f.Extension.ToLower() -eq '.iso' -and $f.DirectoryName -ne $RepoRoot -and $f.FullName -notmatch '\\versions\\v[0-9.]+\\') {
    Write-Host "[FAIL] Misplaced .iso artifact inside tracked subfolder: $($f.FullName)" -ForegroundColor Red
    $Failures++
  }
  if ($ProhibitedExts -contains $f.Extension.ToLower()) {
    Write-Host "[FAIL] Prohibited binary/secret artifact in repo tree: $($f.FullName)" -ForegroundColor Red
    $Failures++
  }
}

# 3. Secret pattern scan across all text files (never prints matched secret text)
$SecretPatterns = @(
  'AKIA[0-9A-Z]{16}',
  'ghp_[A-Za-z0-9]{20,}',
  'github_pat_[A-Za-z0-9_]{20,}',
  'sk-[A-Za-z0-9]{24,}',
  'BEGIN (RSA|OPENSSH|EC|PGP|PRIVATE) PRIVATE KEY'
)
$SkipExts = @('.png', '.jpg', '.jpeg', '.mp4', '.webm', '.svg', '.ico', '.gif', '.webp', '.iso', '.deb', '.zip', '.gz', '.woff2', '.ttf')
$Scanned = 0
foreach ($f in $AllFiles) {
  if ($SkipExts -contains $f.Extension.ToLower()) { continue }
  $Scanned++
  $raw = Get-Content -Raw -LiteralPath $f.FullName -ErrorAction SilentlyContinue
  if (-not $raw) { continue }
  foreach ($pat in $SecretPatterns) {
    if ($raw -match $pat) {
      Write-Host "[FAIL] Secret pattern matched in $($f.Name) (value redacted)" -ForegroundColor Red
      $Failures++
    }
  }
  if ($f.Extension.ToLower() -eq '.json') {
    try {
      $null = $raw | ConvertFrom-Json
    } catch {
      Write-Host "[FAIL] Invalid JSON syntax in $($f.FullName): $($_.Exception.Message)" -ForegroundColor Red
      $Failures++
    }
  }
}

if ($Failures -eq 0) {
  Write-Host "[PASS] Audited $Scanned text files + .gitignore + JSON integrity: 0 exposures, 0 errors!" -ForegroundColor Green
  exit 0
} else {
  Write-Host "[FAIL] CyberDeckOS audit detected $Failures issue(s). Fix before committing/pushing!" -ForegroundColor Red
  exit 1
}
