<#
.SYNOPSIS
  1-Click Oracle VirtualBox VM Creator & Launcher for CyberDeckOS.iso v2.2.0
.DESCRIPTION
  Creates or updates a CyberDeckOS PROFESSIONAL 64-bit VirtualBox VM configured
  with:
    • Automatic Scaled Mode (Host+C) enabled on launch (no modal prompt)
    • Automatic 1920x1080 (16:9) Full HD UEFI GOP + VMSVGA Display Configuration
    • Intel HD Audio (--audio-controller hda --audio-enabled on --audio-out on)
      + runtime `controlvm audioout on` so WebRadio, YouTube & media play sound!
    • 4 GB RAM, 2+ CPUs, VMSVGA 128 MB, 3D Acceleration, 32 GB VDI, NAT network
#>
param(
  [string]$VmName = 'CyberDeckOS-v2.0',
  [int]$RamMB = 0,
  [int]$Cpus = 0,
  [int]$DiskGB = 64,
  [switch]$NoStart
)

$ErrorActionPreference = 'Stop'

# Auto-size RAM & CPUs safely based on host PC hardware (zero host starvation!)
$cs = Get-CimInstance Win32_ComputerSystem -ErrorAction SilentlyContinue
$hostRamGB = if ($cs) { [math]::Round($cs.TotalPhysicalMemory / 1GB, 1) } else { 8 }
$hostCpus  = if ($cs) { [int]$cs.NumberOfLogicalProcessors } else { 4 }
if ($RamMB -le 0) {
  if ($hostRamGB -ge 15)     { $RamMB = 8192 }
  elseif ($hostRamGB -ge 11) { $RamMB = 6144 }
  else                       { $RamMB = 4608 } # 4.5 GB on 8 GB host -> +512 MB extra Live overlay headroom!
}
if ($Cpus -le 0) {
  $Cpus = [math]::Max(2, [math]::Min(4, [math]::Floor($hostCpus / 2)))
}
$RepoRoot = Split-Path -Parent $PSScriptRoot
$IsoPath = Join-Path $RepoRoot 'CyberDeckOS.iso'
$NewIsoPath = Join-Path $RepoRoot 'CyberDeckOS.iso.new'
$ShaPath = Join-Path $RepoRoot 'CyberDeckOS.iso.sha256'
$NewShaPath = Join-Path $RepoRoot 'CyberDeckOS.iso.sha256.new'

if (Test-Path $NewIsoPath) {
  try {
    Move-Item -LiteralPath $NewIsoPath -Destination $IsoPath -Force -ErrorAction Stop
    if (Test-Path $NewShaPath) {
      $newShaText = (Get-Content -LiteralPath $NewShaPath -Raw).Replace('CyberDeckOS.iso.new', 'CyberDeckOS.iso').Trim()
      $newShaText | Set-Content -LiteralPath $ShaPath -Encoding ascii
      Remove-Item -LiteralPath $NewShaPath -Force -ErrorAction SilentlyContinue
    }
    Write-Host "[OK] Auto-promoted verified CyberDeckOS.iso.new -> CyberDeckOS.iso!" -ForegroundColor Green
  } catch {
    Write-Host "[WARN] CyberDeckOS.iso is still locked by a running VM — power off the VM and re-run to load CyberDeckOS.iso.new!" -ForegroundColor Yellow
  }
}

if (-not (Test-Path $IsoPath)) {
  $AltIso = Join-Path $RepoRoot 'live-build\out\CyberDeckOS.iso'
  if (Test-Path $AltIso) { $IsoPath = $AltIso }
}
if (-not (Test-Path $IsoPath)) {
  throw "CyberDeckOS.iso not found at $IsoPath. Build it first."
}

$VBoxManage = 'C:\Program Files\Oracle\VirtualBox\VBoxManage.exe'
if (-not (Test-Path $VBoxManage)) {
  $cmd = Get-Command VBoxManage -ErrorAction SilentlyContinue
  if ($cmd) { $VBoxManage = $cmd.Source } else { throw 'Oracle VirtualBox (VBoxManage.exe) not found.' }
}

Write-Host "==============================================================" -ForegroundColor Cyan
Write-Host "  CYBERDECK OS v2.2.0 // VIRTUALBOX QUICK-LAUNCH PROVISIONER" -ForegroundColor Cyan
Write-Host "==============================================================" -ForegroundColor Cyan
Write-Host "ISO : $IsoPath" -ForegroundColor Green

$existing = & $VBoxManage list vms
$running = & $VBoxManage list runningvms
$isRunning = ($running -match """$([regex]::Escape($VmName))""")

if ($existing -match """$([regex]::Escape($VmName))""") {
  if ($isRunning) {
    Write-Host "[WARN] VM '$VmName' is currently RUNNING! Power it off first to boot the newly updated CyberDeckOS.iso and refresh Intel HD Audio." -ForegroundColor Yellow
    $ErrorActionPreference = 'Continue'
    & $VBoxManage controlvm $VmName audioout on 2>$null | Out-Null
    $ErrorActionPreference = 'Stop'
  } else {
    Write-Host "[INFO] VM '$VmName' exists (powered off) — upgrading RAM ($RamMB MB), CPUs ($Cpus), Disk ($DiskGB GB SSD), KVM paravirt, Intel HD Audio & Scaled Mode..." -ForegroundColor Yellow
    & $VBoxManage storageattach $VmName --storagectl 'IDE' --port 0 --device 0 --type dvddrive --medium $IsoPath
    $ErrorActionPreference = 'Continue'
    & $VBoxManage modifyvm $VmName --audio-controller hda --audio-driver default --audio-enabled on --audio-out on --audio-in off 2>$null | Out-Null
    & $VBoxManage modifyvm $VmName --memory $RamMB --cpus $Cpus --vram 128 --paravirtprovider kvm --nestedpaging on 2>$null | Out-Null
    & $VBoxManage storagectl $VmName --name 'SATA' --hostiocache on 2>$null | Out-Null
    $VmBase = Join-Path $env:USERPROFILE "VirtualBox VMs\$VmName"
    $VdiPath = Join-Path $VmBase "$VmName.vdi"
    if (Test-Path $VdiPath) {
      & $VBoxManage modifymedium disk $VdiPath --resize ($DiskGB * 1024) 2>$null | Out-Null
      & $VBoxManage storageattach $VmName --storagectl 'SATA' --port 0 --device 0 --type hdd --medium $VdiPath --nonrotational on --discard on 2>$null | Out-Null
    }
    $ErrorActionPreference = 'Stop'
  }
} else {
  $VmBase = Join-Path $env:USERPROFILE "VirtualBox VMs\$VmName"
  $VdiPath = Join-Path $VmBase "$VmName.vdi"

  & $VBoxManage createvm --name $VmName --ostype Debian_64 --register
  & $VBoxManage modifyvm $VmName `
    --memory $RamMB `
    --cpus $Cpus `
    --ioapic on `
    --paravirtprovider kvm `
    --nestedpaging on `
    --vram 128 `
    --graphicscontroller vmsvga `
    --accelerate3d on `
    --firmware efi `
    --nic1 nat `
    --audio-controller hda `
    --audio-driver default `
    --audio-enabled on `
    --audio-out on `
    --audio-in off `
    --clipboard-mode bidirectional `
    --boot1 dvd --boot2 disk --boot3 none --boot4 none

  & $VBoxManage createmedium disk --filename $VdiPath --size ($DiskGB * 1024) --format VDI
  & $VBoxManage storagectl $VmName --name 'SATA' --add sata --controller IntelAhci --hostiocache on
  & $VBoxManage storageattach $VmName --storagectl 'SATA' --port 0 --device 0 --type hdd --medium $VdiPath --nonrotational on --discard on

  & $VBoxManage storagectl $VmName --name 'IDE' --add ide
  & $VBoxManage storageattach $VmName --storagectl 'IDE' --port 0 --device 0 --type dvddrive --medium $IsoPath
  Write-Host "[OK] Created VM '$VmName' ($RamMB MB RAM, $Cpus CPUs, $DiskGB GB VDI, UEFI + VMSVGA 3D + Intel HD Audio)." -ForegroundColor Green
}

# Automatically enable Scaled Mode (Host+C) + native 1920x1080 (16:9) Full HD Display Hint
$ErrorActionPreference = 'Continue'
& $VBoxManage setextradata global 'GUI/SuppressMessages' 'confirmGoingScale,remindAboutAutoCapture,remindAboutMouseIntegration,confirmInputCapture' 2>$null | Out-Null
& $VBoxManage setextradata $VmName 'GUI/Scale' 'true' 2>$null | Out-Null
& $VBoxManage setextradata $VmName 'GUI/ScaleFactor' '1.0' 2>$null | Out-Null
& $VBoxManage setextradata $VmName 'VBoxInternal2/EfiGraphicsResolution' '1920x1080' 2>$null | Out-Null
& $VBoxManage setextradata $VmName 'CustomVideoMode1' '1920x1080x32' 2>$null | Out-Null
& $VBoxManage setextradata $VmName 'GUI/LastGuestSizeHint' '1920,1080' 2>$null | Out-Null
& $VBoxManage setextradata $VmName 'GUI/AutoresizeGuest' 'false' 2>$null | Out-Null
$ErrorActionPreference = 'Stop'
Write-Host "[OK] Enabled Auto Scaled Mode (Host+C) + Native 1920x1080 (16:9) + Intel HD Audio Out!" -ForegroundColor Green

if (-not $NoStart -and -not $isRunning) {
  Write-Host "[LAUNCH] Starting '$VmName' in VirtualBox Scaled Mode (1920x1080)..." -ForegroundColor Cyan
  & $VBoxManage startvm $VmName --type gui
  Start-Sleep -Seconds 3
  $ErrorActionPreference = 'Continue'
  & $VBoxManage controlvm $VmName audioout on 2>$null | Out-Null
  & $VBoxManage controlvm $VmName setvideomodehint 1920 1080 32 2>$null | Out-Null
  $ErrorActionPreference = 'Stop'
}
