<#
.SYNOPSIS
  CyberBrowser v1.0.0 — Standalone Windows Tactical OSINT & Privacy Browser Launcher
.DESCRIPTION
  Runs CyberBrowser v1.0.0 natively via Python + PyQt6-WebEngine.
  Pass -InstallDeps to install PyQt6 & PyQt6-WebEngine automatically via pip.
  Falls back cleanly to an isolated standalone app-mode Chromium/Edge window if Python/PyQt6 is absent.
#>
param(
  [string]$Url = "",
  [switch]$InstallDeps
)

$ErrorActionPreference = 'Stop'
$AppDir = $PSScriptRoot
$PyScript = Join-Path $AppDir 'cyberbrowser.py'
$StartPage = Join-Path $AppDir 'startpage\index.html'

$PyCmd = Get-Command python -ErrorAction SilentlyContinue
if (-not $PyCmd) { $PyCmd = Get-Command py -ErrorAction SilentlyContinue }

if ($InstallDeps -and $PyCmd) {
  Write-Host "[CyberBrowser v1.0.0] Installing standalone PyQt6 WebEngine..." -ForegroundColor Cyan
  & $PyCmd.Source -m pip install --upgrade PyQt6 PyQt6-WebEngine
}

if ($PyCmd -and (Test-Path $PyScript)) {
  & $PyCmd.Source -c "import PyQt6.QtWebEngineWidgets" 2>$null
  if ($LASTEXITCODE -eq 0) {
    Write-Host "[CyberBrowser v1.0.0] Launching native PyQt6 HUD Web Engine..." -ForegroundColor Cyan
    if ($Url) {
      & $PyCmd.Source $PyScript $Url
    } else {
      & $PyCmd.Source $PyScript
    }
    exit $LASTEXITCODE
  }
}

# Fallback isolated app-mode launch with CyberBrowser startpage
$Target = if ($Url) { $Url } else { 'file:///' + ($StartPage -replace '\\','/') }
$ProfileDir = Join-Path $env:LOCALAPPDATA 'CyberBrowser\profile'
New-Item -ItemType Directory -Force -Path $ProfileDir | Out-Null

$Candidates = @(
  "$env:ProgramFiles\BraveSoftware\Brave-Browser\Application\brave.exe",
  "$env:ProgramFiles\Google\Chrome\Application\chrome.exe",
  "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
)
$Engine = $Candidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $Engine) {
  Write-Host "[CyberBrowser] Install Python PyQt6-WebEngine (launch-cyberbrowser.ps1 -InstallDeps) to run native mode." -ForegroundColor Yellow
  exit 1
}

Write-Host "[CyberBrowser v1.0.0] Launching standalone isolated HUD window (run -InstallDeps for full native HUD chrome)..." -ForegroundColor Cyan
Start-Process -FilePath $Engine -ArgumentList @(
  "--user-data-dir=$ProfileDir",
  "--app=$Target",
  "--no-first-run",
  "--no-default-browser-check",
  "--disable-background-networking"
)
