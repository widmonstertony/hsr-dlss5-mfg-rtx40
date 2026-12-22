param([string]$GameDir = "")

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "common.ps1")

$fwd = @()
if ($GameDir) { $fwd += "-GameDir `"$GameDir`"" }
Ensure-Admin -ScriptPath $PSCommandPath -ForwardArgs $fwd

$repoRoot = Split-Path $PSScriptRoot -Parent
$targetDir = Find-HsrDir -ExplicitDir $GameDir

$running = Get-Process -Name "StarRail" -ErrorAction SilentlyContinue
if ($running) {
    Write-Host "[WARNING] Please close StarRail.exe first before switching modes." -ForegroundColor Yellow
    exit 1
}

Write-Host "Select Honkai: Star Rail OptiScaler preset:" -ForegroundColor Cyan
Write-Host "  1) DX11 Stable: DLSS 5 Pre-SR (dlss_12) + NVIDIA Smooth Motion 2x"
Write-Host "  2) DX12 Experimental: DLSS 5 Pre-SR + Upscaler->DLSS-G 4x MFG (requires -force-d3d12)"
$choice = Read-Host "Enter 1 or 2"

if ($choice -eq "1") {
    Copy-Item -Path (Join-Path $repoRoot "config\OptiScaler.dx11-smoothmotion.ini") -Destination (Join-Path $targetDir "OptiScaler.ini") -Force
    Write-Host "[OK] Switched to DX11 Stable mode (DLSS 5 Pre-SR + Smooth Motion 2x)." -ForegroundColor Green
} elseif ($choice -eq "2") {
    Copy-Item -Path (Join-Path $repoRoot "config\OptiScaler.dx12-4xmfg-exp.ini") -Destination (Join-Path $targetDir "OptiScaler.ini") -Force
    Write-Host "[OK] Switched to DX12 Experimental 4x MFG mode." -ForegroundColor Green
    Write-Host "Launch command for DX12 mode:" -ForegroundColor Yellow
    Write-Host "  `"$targetDir\StarRail.exe`" -force-d3d12" -ForegroundColor White
} else {
    Write-Host "Invalid selection, aborted." -ForegroundColor Yellow
    exit 1
}
