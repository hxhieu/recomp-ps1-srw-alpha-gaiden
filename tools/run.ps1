$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
& "$PSScriptRoot\activate.ps1"
$exe = Join-Path $env:SRWAG_INSTALL_DIR 'SRWAlphaGaiden.exe'
if (!(Test-Path -LiteralPath $exe -PathType Leaf)) {
    throw "Run .\tools\build.ps1 first to install $exe."
}

# PSXRecomp writes its watchdog dumps and exit report relative to the working directory.
$reports = New-Item -ItemType Directory -Path "$root\_working\diagnostics" -Force
Push-Location -LiteralPath $reports.FullName
try {
    # Piping to Out-Host makes PowerShell wait for the Windows GUI executable.
    & $exe @args | Out-Host
    exit $LASTEXITCODE
}
finally {
    Pop-Location
}
