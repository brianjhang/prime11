<#
.SYNOPSIS
    Optional pre-build helper for Proxmox VE / KVM users: extracts a single Windows 11 edition
    (typically Windows 11 Pro) from an official Microsoft ISO and injects the 7 core VirtIO w11/amd64 drivers.

.DESCRIPTION
    Physical PC and VMware/Hyper-V users do NOT need this script—load a Prime11 recipe directly in
    Tiny11 Builder against your official Microsoft Windows 11 ISO.

    For Proxmox VE / KVM users, this script injects only the 7 essential Windows 11 amd64 VirtIO drivers
    (vioscsi, viostor, NetKVM, Balloon, vioserial, qxldod, fwcfg) into boot.wim (Index 2) and install.wim
    so Windows Setup detects VirtIO SCSI disks and networking out of the box (~15 MB compressed overhead,
    zero impact on bare-metal installs).

.EXAMPLE
    # 1. First inspect your official ISO to find the exact index for Windows 11 Pro
    #    (Pro index varies by language/release, commonly 3 or 6):
    dism /Get-WimInfo /WimFile:D:\sources\install.wim

    # 2. Extract Windows 11 Pro (replace -EditionIndex with your Pro index) and inject VirtIO drivers:
    .\stage-virtio.ps1 -WinIsoDrive "D:" -VirtioDrive "E:" -EditionIndex 6
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [string]$WinIsoDrive,

    [Parameter(Mandatory = $true)]
    [string]$VirtioDrive,

    [Parameter(Mandatory = $true)]
    [int]$EditionIndex,

    [string]$StageDir = "C:\Prime11Src",

    [string]$MountDir = "C:\Prime11Mount"
)

$ErrorActionPreference = "Stop"

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)
if (-not $isAdmin) {
    throw "Please run this PowerShell script as Administrator."
}

$WinIsoDrive = $WinIsoDrive.TrimEnd('\')
$VirtioDrive = $VirtioDrive.TrimEnd('\')

$SrcInstall = if (Test-Path "$WinIsoDrive\sources\install.wim") {
    "$WinIsoDrive\sources\install.wim"
} elseif (Test-Path "$WinIsoDrive\sources\install.esd") {
    "$WinIsoDrive\sources\install.esd"
} else {
    throw "Could not find install.wim or install.esd under $WinIsoDrive\sources. Mount an official Windows 11 ISO first."
}

if (-not (Test-Path "$VirtioDrive\vioscsi\w11\amd64")) {
    throw "Could not find $VirtioDrive\vioscsi\w11\amd64. Mount RedHat virtio-win.iso first."
}

if (Test-Path $StageDir) {
    throw "Staging directory $StageDir already exists. Remove or rename it first to avoid overwriting."
}

New-Item -ItemType Directory -Force -Path $StageDir, $MountDir | Out-Null

Write-Host "[1/4] Copying Windows setup layout to $StageDir ..." -ForegroundColor Cyan
$null = robocopy $WinIsoDrive $StageDir /E /XF install.wim install.esd
if ($LASTEXITCODE -ge 8) {
    throw "robocopy failed with exit code $LASTEXITCODE."
}
attrib -R "$StageDir\sources\boot.wim"

$DestWim = "$StageDir\sources\install.wim"
Write-Host "[2/4] Exporting edition index $EditionIndex to writable $DestWim ..." -ForegroundColor Cyan
& dism /Export-Image /SourceImageFile:$SrcInstall /SourceIndex:$EditionIndex /DestinationImageFile:$DestWim /Compress:fast
if ($LASTEXITCODE -ne 0) {
    throw "DISM export failed for EditionIndex $EditionIndex. Verify the index with 'dism /Get-WimInfo'."
}

Write-Host "[3/4] Injecting storage & network drivers into boot.wim (Index 2: Windows Setup) ..." -ForegroundColor Cyan
$BootDrivers = @("vioscsi", "viostor", "NetKVM")
& dism /Mount-Image /ImageFile:"$StageDir\sources\boot.wim" /Index:2 /MountDir:$MountDir
if ($LASTEXITCODE -ne 0) { throw "Failed to mount boot.wim." }
try {
    foreach ($drv in $BootDrivers) {
        $p = Join-Path $VirtioDrive "$drv\w11\amd64"
        if (Test-Path $p) {
            & dism /Image:$MountDir /Add-Driver /Driver:$p /Recurse
            if ($LASTEXITCODE -ne 0) { throw "Failed to inject boot driver: $drv" }
        }
    }
    & dism /Unmount-Image /MountDir:$MountDir /Commit
    if ($LASTEXITCODE -ne 0) { throw "Failed to commit boot.wim." }
}
catch {
    & dism /Unmount-Image /MountDir:$MountDir /Discard
    throw
}

Write-Host "[4/4] Injecting 7 core VirtIO drivers into install.wim (Index 1) ..." -ForegroundColor Cyan
$OsDrivers = @("vioscsi", "viostor", "NetKVM", "Balloon", "vioserial", "qxldod", "fwcfg")
& dism /Mount-Image /ImageFile:$DestWim /Index:1 /MountDir:$MountDir
if ($LASTEXITCODE -ne 0) { throw "Failed to mount install.wim." }
try {
    foreach ($drv in $OsDrivers) {
        $p = Join-Path $VirtioDrive "$drv\w11\amd64"
        if (Test-Path $p) {
            & dism /Image:$MountDir /Add-Driver /Driver:$p /Recurse
            if ($LASTEXITCODE -ne 0) { throw "Failed to inject OS driver: $drv" }
        }
    }
    & dism /Unmount-Image /MountDir:$MountDir /Commit
    if ($LASTEXITCODE -ne 0) { throw "Failed to commit install.wim." }
}
catch {
    & dism /Unmount-Image /MountDir:$MountDir /Discard
    throw
}

Remove-Item $MountDir -Force -ErrorAction SilentlyContinue
Write-Host "Done! Open Tiny11Builder.exe, load a Prime11 recipe, and point Source Path to $StageDir (ImageIndex: 1)." -ForegroundColor Green
& dism /Get-WimInfo /WimFile:$DestWim
