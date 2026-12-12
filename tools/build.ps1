param(
    [string]$Disc,
    [ValidateRange(1, 128)]
    [int]$Jobs = [Math]::Min(6, [Environment]::ProcessorCount)
)

$ErrorActionPreference = 'Stop'
if ($Disc) { $Disc = (Resolve-Path -LiteralPath $Disc).Path }
Push-Location (Split-Path -Parent $PSScriptRoot)
try {
    & "$PSScriptRoot\activate.ps1"
    if (!(Test-Path -LiteralPath 'psxrecomp\tools\title.py') -or
        !(Test-Path -LiteralPath 'recomp-ui\CMakeLists.txt')) {
        throw 'Initialize the source dependencies with git submodule update --init --recursive.'
    }
    if (!$Disc) {
        $cues = @(Get-ChildItem -LiteralPath '_working\decoded' -File -Filter '*.cue' -ErrorAction SilentlyContinue)
        if ($cues.Count -ne 1) {
            throw 'Supply -Disc with the path to a decoded CUE or put one CUE and its BIN under _working\decoded.'
        }
        $Disc = $cues[0].FullName
    }

    python psxrecomp/tools/title.py generate --project-root . --disc $Disc --jobs $Jobs
    if ($LASTEXITCODE) { throw 'PSXRecomp could not generate the game sources.' }

    # Keep diagnostics available while optimizing the generated C.
    cmake -S . -B _working/game -G Ninja -DCMAKE_BUILD_TYPE=Release `
        -DPSX_BUILD_MODE=debug -DPSX_DEBUG_TOOLS=ON -DPSX_ENABLE_VULKAN=OFF `
        -DPSX_REWIND=OFF -DBUILD_TESTING=OFF `
        "-DPython3_EXECUTABLE=$env:VIRTUAL_ENV\Scripts\python.exe" `
        "-DPSXRECOMP_BIOS_EMITTER_BUILD_DIR=$PWD\psxrecomp\recompiler\build"
    if ($LASTEXITCODE) { throw 'Game configuration failed.' }
    cmake --build _working/game --target psx-runtime --parallel $Jobs
    if ($LASTEXITCODE) { throw 'Game compilation failed.' }

    python "$PSScriptRoot\install.py" $env:SRWAG_INSTALL_DIR
    if ($LASTEXITCODE) { throw 'Game installation failed.' }
}
finally {
    Pop-Location
}
