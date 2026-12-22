function Ensure-Admin {
    param([string]$ScriptPath, [string[]]$ForwardArgs)
    $isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
    if (-not $isAdmin) {
        Write-Host "[Info] Requesting Administrator privileges (UAC)..." -ForegroundColor Yellow
        $argStr = "-NoProfile -ExecutionPolicy Bypass -File `"$ScriptPath`""
        if ($ForwardArgs -and $ForwardArgs.Count -gt 0) {
            $argStr += " " + ($ForwardArgs -join " ")
        }
        Start-Process powershell.exe -Verb RunAs -ArgumentList $argStr -Wait
        exit 0
    }
}

function Find-HsrDir {
    param([string]$ExplicitDir)
    if ($ExplicitDir -and (Test-Path (Join-Path $ExplicitDir "StarRail.exe"))) {
        return $ExplicitDir
    }
    $subPaths = @(
        "Program Files\miHoYo Launcher\games\Star Rail Game",
        "Program Files\HoYoPlay\games\Star Rail Game",
        "Program Files\Star Rail\Games",
        "Star Rail\Games",
        "Games\Star Rail Game",
        "miHoYo Launcher\games\Star Rail Game",
        "HoYoPlay\games\Star Rail Game"
    )
    foreach ($drive in (Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Root -match '^[A-Z]:\\$' })) {
        foreach ($sub in $subPaths) {
            $candidate = Join-Path $drive.Root $sub
            if (Test-Path (Join-Path $candidate "StarRail.exe")) {
                return $candidate
            }
        }
    }
    while ($true) {
        $inputDir = Read-Host "Enter path to Honkai: Star Rail game folder (containing StarRail.exe)"
        $inputDir = $inputDir.Trim('"')
        if (Test-Path (Join-Path $inputDir "StarRail.exe")) {
            return $inputDir
        }
        Write-Host "[ERROR] StarRail.exe not found in: $inputDir" -ForegroundColor Red
    }
}
