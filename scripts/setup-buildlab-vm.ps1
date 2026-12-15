<#
.SYNOPSIS
  CyberDeckOS — Debian 13 VirtualBox BuildLab VM Provisioning Helper (Owner-Executed)
.DESCRIPTION
  Creates and configures a clean "CyberDeckOS-BuildLab-Debian13" VM in Oracle VirtualBox
  using your downloaded Debian 13 (Trixie) netinst amd64 ISO, with a shared folder pointing
  to CyberDeckOS so you can compile CyberDeckOS-v1.0.0-amd64.iso cleanly.
.EXAMPLE
  powershell -ExecutionPolicy Bypass -File .\scripts\setup-buildlab-vm.ps1 -DebianIsoPath "D:\ISOs\debian-13-amd64-netinst.iso" -VmFolder "D:\VirtualBoxVMs"
#>

param(
  [Parameter(Mandatory = $true)]
  [string]$DebianIsoPath,
  [string]$VmName = 'CyberDeckOS-BuildLab-Debian13',
  [string]$VmFolder = 'D:\VirtualBoxVMs',
  [int]$RamMb = 4096,
  [int]$Cpus = 4,
  [int]$DiskMb = 45000
)

$ErrorActionPreference = 'Stop'
$VBox = 'C:\Program Files\Oracle\VirtualBox\VBoxManage.exe'
$RepoRoot = Split-Path -Parent $PSScriptRoot

if (-not (Test-Path $VBox)) {
  Write-Error "Oracle VirtualBox not found at $VBox. Install VirtualBox 7.x first."
  exit 1
}
if (-not (Test-Path $DebianIsoPath)) {
  Write-Error "Debian 13 netinst ISO not found at: $DebianIsoPath"
  exit 1
}

New-Item -ItemType Directory -Path $VmFolder -Force | Out-Null
$DriveLetter = ($VmFolder -split ':')[0]
$DriveFreeGb = [math]::Round((Get-PSDrive -Name $DriveLetter).Free / 1GB, 2)
if ($DriveFreeGb -lt 35) {
  Write-Warning "Drive ${DriveLetter}: currently has ${DriveFreeGb} GB free. Recommend at least 40-50 GB free before running live-build inside the VM!"
}

$VdiPath = Join-Path (Join-Path $VmFolder $VmName) "${VmName}.vdi"
& $VBox createvm --name $VmName --ostype "Debian_64" --basefolder $VmFolder --register
& $VBox modifyvm $VmName --memory $RamMb --cpus $Cpus --vram 64 --graphicscontroller vmsvga --nic1 nat --audio-enabled off --clipboard-mode bidirectional
& $VBox createhd --filename $VdiPath --size $DiskMb --format VDI
& $VBox storagectl $VmName --name "SATA Controller" --add sata --controller IntelAhci
& $VBox storageattach $VmName --storagectl "SATA Controller" --port 0 --device 0 --type hdd --medium $VdiPath
& $VBox storagectl $VmName --name "IDE Controller" --add ide
& $VBox storageattach $VmName --storagectl "IDE Controller" --port 0 --device 0 --type dvddrive --medium $DebianIsoPath
& $VBox sharedfolder add $VmName --name "CyberDeckOS" --hostpath $RepoRoot --automount

Write-Host "[OK] VirtualBox BuildLab VM '$VmName' created cleanly in $VmFolder!" -ForegroundColor Green
Write-Host "     Next: Start '$VmName' in VirtualBox, install minimal Debian 13, then follow docs/BUILDLAB-DEBIAN13.md." -ForegroundColor Cyan
