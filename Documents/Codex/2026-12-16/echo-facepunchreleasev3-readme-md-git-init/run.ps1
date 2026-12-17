[CmdletBinding()]
param([switch]$Update, [switch]$NoWait, [switch]$NoPause)

$ErrorActionPreference = 'Stop'
$installDir = Join-Path $env:LOCALAPPDATA 'FacePunchreleasev3'
$exeName = 'Facepunchclientv3.exe'
$exePath = Join-Path $installDir $exeName
$expectedHash = '6B8563D7FBEE1DB86A44F64AC9B5737D3F87A8C1E953C08E303760990305A8D4'
$rawBase = 'https://raw.githubusercontent.com/zackarman28346-sketch/FacePunchreleasev3/main/Documents/Codex/2026-12-16/echo-facepunchreleasev3-readme-md-git-init'

function Stop-WithError([string]$Message) {
    Write-Error $Message
    if (-not $NoPause -and [Environment]::UserInteractive) { Read-Host 'Press Enter to close' | Out-Null }
    exit 1
}

try {
    New-Item -ItemType Directory -Force -Path $installDir | Out-Null
    $download = $Update -or -not (Test-Path -LiteralPath $exePath)
    if (-not $download) { $download = (Get-FileHash $exePath -Algorithm SHA256).Hash -ne $expectedHash }
    if ($download) {
        $temp = "$exePath.download"
        Invoke-WebRequest "$rawBase/$exeName" -OutFile $temp -UseBasicParsing
        $actual = (Get-FileHash $temp -Algorithm SHA256).Hash
        if ($actual -ne $expectedHash) { Remove-Item $temp -Force -ErrorAction SilentlyContinue; Stop-WithError "SHA-256 verification failed. Expected $expectedHash; received $actual." }
        Move-Item $temp $exePath -Force
    }
    if ($NoWait) {
        Start-Process -FilePath $exePath
    } else {
        & $exePath
        if ($LASTEXITCODE -is [int] -and $LASTEXITCODE -ne 0) {
            Stop-WithError "Executable exited with code $LASTEXITCODE."
        }
    }
} catch { Stop-WithError $_.Exception.Message }
