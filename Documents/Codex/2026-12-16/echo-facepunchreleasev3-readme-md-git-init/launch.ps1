[CmdletBinding()]
param([switch]$Update, [switch]$NoWait, [switch]$NoPause)
$ErrorActionPreference = 'Stop'
$dir = Join-Path $env:LOCALAPPDATA 'FacePunchreleasev3'
$exe = Join-Path $dir 'Facepunchclientv3.exe'
$url = 'https://raw.githubusercontent.com/zackarman28346-sketch/FacePunchreleasev3/main/Documents/Codex/2026-12-16/echo-facepunchreleasev3-readme-md-git-init/Facepunchclientv3.exe'
$expected = '6B8563D7FBEE1DB86A44F64AC9B5737D3F87A8C1E953C08E303760990305A8D4'
try {
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $download = $Update -or -not (Test-Path -LiteralPath $exe)
    if (-not $download) { $download = (Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash -ne $expected }
    if ($download) {
        $tmp = "$exe.download"
        Invoke-WebRequest -Uri $url -OutFile $tmp -UseBasicParsing
        $actual = (Get-FileHash -LiteralPath $tmp -Algorithm SHA256).Hash
        if ($actual -ne $expected) { Remove-Item $tmp -Force -ErrorAction SilentlyContinue; throw "SHA-256 mismatch: $actual" }
        Move-Item $tmp $exe -Force
    }
    if ($NoWait) { Start-Process -FilePath $exe }
    else {
        $p = Start-Process -FilePath $exe -Wait -PassThru
        if ($p.ExitCode -ne 0) { throw "Executable exited with code $($p.ExitCode)." }
    }
} catch {
    Write-Error $_.Exception.Message
    if (-not $NoPause -and [Environment]::UserInteractive) { Read-Host 'Press Enter to close' | Out-Null }
}
