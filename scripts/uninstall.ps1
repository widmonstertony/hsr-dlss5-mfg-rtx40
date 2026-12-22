param([string]$GameDir = "")

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "common.ps1")

$fwd = @()
if ($GameDir) { $fwd += "-GameDir `"$GameDir`"" }
Ensure-Admin -ScriptPath $PSCommandPath -ForwardArgs $fwd

$targetDir = Find-HsrDir -ExplicitDir $GameDir
$running = Get-Process -Name "StarRail" -ErrorAction SilentlyContinue
if ($running) {
    Write-Host "[WARNING] Please close StarRail.exe completely before uninstalling." -ForegroundColor Yellow
    exit 1
}

Write-Host "==========================================================" -ForegroundColor Cyan
Write-Host " Honkai: Star Rail - One-Click Uninstall & Restore" -ForegroundColor Cyan
Write-Host "==========================================================" -ForegroundColor Cyan

foreach ($f in @("dxgi.dll", "winmm.dll", "version.dll", "OptiScaler.ini", "OptiScaler.log", "nvngx.dll_dlssnr.dll", "nvngx_dlssnr.dll")) {
    $p = Join-Path $targetDir $f
    if (Test-Path $p) {
        Remove-Item -Path $p -Force
        Write-Host "[Removed] $f" -ForegroundColor Green
    }
}

$optiDir = Join-Path $targetDir "OptiScaler"
if (Test-Path $optiDir) {
    Remove-Item -Path $optiDir -Recurse -Force
    Write-Host "[Removed] OptiScaler\ folder" -ForegroundColor Green
}

$backupDir = Join-Path $targetDir "_OptiScaler_Backup_PreInstall"
if (Test-Path $backupDir) {
    $restoreChoice = Read-Host "Restore previously backed-up files from _OptiScaler_Backup_PreInstall? (Y/N) [default: N]"
    if ($restoreChoice -match '^[Yy]') {
        Get-ChildItem -Path $backupDir -File | ForEach-Object {
            Move-Item -Path $_.FullName -Destination (Join-Path $targetDir $_.Name) -Force
            Write-Host "[Restored] $($_.Name)" -ForegroundColor Cyan
        }
        Remove-Item -Path $backupDir -Recurse -Force
    } else {
        Write-Host "[Info] Kept backup folder at $backupDir." -ForegroundColor Yellow
    }
}

Write-Host ""
Write-Host "[DONE] Honkai: Star Rail cleaned!" -ForegroundColor Green
