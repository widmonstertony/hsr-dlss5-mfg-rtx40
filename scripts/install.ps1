param(
    [string]$GameDir = "",
    [string]$ArchivePath = "",
    [ValidateSet("", "dx11", "dx12")]
    [string]$Mode = ""
)

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "common.ps1")

$fwd = @()
if ($GameDir) { $fwd += "-GameDir `"$GameDir`"" }
if ($ArchivePath) { $fwd += "-ArchivePath `"$ArchivePath`"" }
if ($Mode) { $fwd += "-Mode $Mode" }
Ensure-Admin -ScriptPath $PSCommandPath -ForwardArgs $fwd

$repoRoot = Split-Path $PSScriptRoot -Parent
$cacheDir = Join-Path $repoRoot ".cache"
$upstreamTag = "NR-v0.10.17"
$archiveName = "dlss-unlocked-standalone-$upstreamTag.zip"
$archiveUrl = "https://github.com/ShyVortex/dlss-unlocked/releases/download/$upstreamTag/$archiveName"

$targetDir = Find-HsrDir -ExplicitDir $GameDir

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " Honkai: Star Rail - DLSS 5 (Pre-SR) + MFG Installer" -ForegroundColor Cyan
Write-Host " Target: $targetDir" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

$running = Get-Process -Name "StarRail" -ErrorAction SilentlyContinue
if ($running) {
    Write-Host "[WARNING] Honkai: Star Rail is currently running:" -ForegroundColor Yellow
    $running | Format-Table Name, Id -AutoSize
    Write-Host "Please close StarRail.exe completely first, then re-run 1_Install.bat." -ForegroundColor Yellow
    exit 1
}

# Back up any legacy ReShade / RenoDX / old nvngx_dlssnr.dll before deploying
$backupDir = Join-Path $targetDir "_OptiScaler_Backup_PreInstall"
$legacyFiles = @("nvngx_dlssnr.dll", "renodx-dlss5.addon64", "d3d11.dll", "dxgi.dll", "winmm.dll", "version.dll")
if (-not (Test-Path $backupDir)) {
    foreach ($lf in $legacyFiles) {
        $lp = Join-Path $targetDir $lf
        if (Test-Path $lp) {
            if (-not (Test-Path $backupDir)) { New-Item -ItemType Directory -Force -Path $backupDir | Out-Null }
            Move-Item -Path $lp -Destination (Join-Path $backupDir $lf) -Force
            Write-Host "[Backup] Moved existing $lf -> _OptiScaler_Backup_PreInstall\" -ForegroundColor Yellow
        }
    }
}

if (-not $Mode) {
    Write-Host ""
    Write-Host "Choose initial rendering mode:" -ForegroundColor Cyan
    Write-Host "  1) DX11 Stable (Recommended): DLSS 5 Pre-SR (dlss_12) + NVIDIA Smooth Motion 2x"
    Write-Host "  2) DX12 Experimental (-force-d3d12): DLSS 5 Pre-SR + Upscaler->DLSS-G 4x MFG"
    $c = Read-Host "Enter 1 or 2 [default: 1]"
    $Mode = if ($c -eq "2") { "dx12" } else { "dx11" }
}

if ($Mode -eq "dx12") {
    $iniSource = Join-Path $repoRoot "config\OptiScaler.dx12-4xmfg-exp.ini"
    $modeLabel = "DX12 Experimental (DLSS 5 Pre-SR + 4x MFG; launch StarRail.exe -force-d3d12)"
} else {
    $iniSource = Join-Path $repoRoot "config\OptiScaler.dx11-smoothmotion.ini"
    $modeLabel = "DX11 Stable (DLSS 5 Pre-SR via dlss_12 + NVIDIA Smooth Motion 2x)"
}

# Locate or download upstream dlss-unlocked standalone zip
$zipFile = $null
$searchPaths = @(
    $ArchivePath,
    (Join-Path $cacheDir $archiveName),
    (Join-Path "$env:USERPROFILE\Downloads" $archiveName),
    "D:\Downloads\$archiveName"
) | Where-Object { $_ -and (Test-Path $_) }

if ($searchPaths.Count -gt 0) {
    $zipFile = $searchPaths[0]
    Write-Host "[Cache] Using existing archive: $zipFile" -ForegroundColor Green
} else {
    New-Item -ItemType Directory -Force -Path $cacheDir | Out-Null
    $zipFile = Join-Path $cacheDir $archiveName
    Write-Host "[Download] Fetching $archiveName from ShyVortex/dlss-unlocked..." -ForegroundColor Cyan
    & curl.exe -L --retry 3 --connect-timeout 20 -o $zipFile $archiveUrl
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path $zipFile)) {
        Write-Host "[ERROR] Failed to download $archiveUrl" -ForegroundColor Red
        exit 1
    }
}

$extractDir = Join-Path $cacheDir "extracted-$upstreamTag"
if (Test-Path $extractDir) { Remove-Item -Path $extractDir -Recurse -Force }
New-Item -ItemType Directory -Force -Path $extractDir | Out-Null

Write-Host "[Extract] Extracting upstream archive..." -ForegroundColor Cyan
& tar.exe -xf $zipFile -C $extractDir
if ($LASTEXITCODE -ne 0) {
    Write-Host "[ERROR] Failed to extract $zipFile" -ForegroundColor Red
    exit 1
}

foreach ($f in @("dxgi.dll", "nvngx.dll_dlssnr.dll", "nvngx_dlssnr.dll")) {
    Write-Host "[Copy] $f"
    Copy-Item -Path (Join-Path $extractDir $f) -Destination (Join-Path $targetDir $f) -Force
}

Write-Host "[Copy] OptiScaler.ini ($modeLabel)"
Copy-Item -Path $iniSource -Destination (Join-Path $targetDir "OptiScaler.ini") -Force

Write-Host "[Copy] OptiScaler\ directory (excluding RTX 20/30 sr/rr)..."
robocopy (Join-Path $extractDir "OptiScaler") (Join-Path $targetDir "OptiScaler") /MIR /XD "sr" "rr" /NFL /NDL /NJH /NJS /NC /NS | Out-Null
if ($LASTEXITCODE -ge 8) {
    Write-Host "[ERROR] robocopy failed with exit code $LASTEXITCODE" -ForegroundColor Red
    exit $LASTEXITCODE
}

Remove-Item -Path $extractDir -Recurse -Force -ErrorAction SilentlyContinue

Write-Host ""
Write-Host "[Verify] Installed files:" -ForegroundColor Green
foreach ($f in @("dxgi.dll", "OptiScaler.ini", "nvngx.dll_dlssnr.dll", "nvngx_dlssnr.dll")) {
    $item = Get-Item (Join-Path $targetDir $f)
    Write-Host ("  OK  {0,-24} {1,12:N0} bytes" -f $item.Name, $item.Length) -ForegroundColor Green
}
$optiCount = (Get-ChildItem -Path (Join-Path $targetDir "OptiScaler") -Recurse -File).Count
Write-Host ("  OK  OptiScaler\              {0} files" -f $optiCount) -ForegroundColor Green

Write-Host ""
Write-Host "[DONE] Honkai: Star Rail installed! Mode: $modeLabel" -ForegroundColor Green
Write-Host "  - Enable DLSS in Star Rail Graphics Settings."
Write-Host "  - Press [Insert] for OptiScaler overlay, [PageUp] for FPS overlay."
Write-Host "  - Use 2_Switch_Mode_DX11_DX12.bat anytime to toggle DX11 vs Experimental DX12 4x MFG."
