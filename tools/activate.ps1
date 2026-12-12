# Run .\tools\activate.ps1 in a PowerShell session before configuring a build.
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$prefix = Join-Path $root '_working\msys2\ucrt64'
$venv = Join-Path $PSScriptRoot '.venv'
$cmakeBin = Join-Path $venv 'Lib\site-packages\cmake\data\bin'
$scripts = Join-Path $venv 'Scripts'
$gitRoot = Split-Path -Parent (Split-Path -Parent (Get-Command git.exe).Source)
$gitBin = Join-Path $gitRoot 'bin'
if (!(Test-Path -LiteralPath "$gitBin\bash.exe")) {
    throw 'Git for Windows with Git Bash is required.'
}

uv sync --directory $PSScriptRoot --locked --managed-python --link-mode copy --quiet
if ($LASTEXITCODE) { throw 'Failed to prepare the tools environment with uv.' }
& "$scripts\python.exe" "$PSScriptRoot\setup_ucrt.py"
if ($LASTEXITCODE) { throw 'Failed to prepare the UCRT64 toolchain.' }

$bins = @($cmakeBin, "$prefix\bin", $scripts, $gitBin)
foreach ($file in @("$prefix\bin\gcc.exe", "$prefix\bin\g++.exe", "$prefix\bin\windres.exe",
                    "$prefix\lib\libz.a", "$scripts\ninja.exe", "$cmakeBin\cmake.exe")) {
    if (!(Test-Path -LiteralPath $file)) { throw "Missing toolchain file: $file" }
}
# Keep Windows and unrelated tools available without mixing MSYS2 runtimes.
$remaining = $env:Path -split ';' | Where-Object {
    $_ -and $_ -notin $bins -and $_ -notmatch '^[A-Z]:[\\/]msys64([\\/]|$)'
}
$env:Path = ($bins + $remaining) -join ';'
$env:VIRTUAL_ENV = $venv
$env:PSX_MINGW_BIN = "$prefix\bin"
$env:PSXRECOMP_TOOLCHAIN_DIR = $prefix
$env:RETCOMM_TOOLCHAIN_DIR = $prefix
# The version floor applies to RetroPorting's Clang bundles. This GCC build
# uses the MSYS2 package hashes in ucrt64.sha256 instead.
$env:RETCOMM_TOOLCHAIN_MIN_VERSION = 'off'
$env:CC = "$prefix\bin\gcc.exe"
$env:CXX = "$prefix\bin\g++.exe"
$env:RC = "$prefix\bin\windres.exe"
$env:ZLIB_ROOT = $prefix
$env:CMAKE_PREFIX_PATH = $prefix
$env:CMAKE_GENERATOR = 'Ninja'
if (!$env:SRWAG_INSTALL_DIR) { $env:SRWAG_INSTALL_DIR = 'D:\Games\SRWAGRecomp' }

Write-Host "UCRT64 GCC $(gcc.exe -dumpfullversion) at $prefix"
