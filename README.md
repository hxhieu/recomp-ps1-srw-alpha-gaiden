# Super Robot Wars Alpha Gaiden

This [PSXRecomp](https://github.com/RetroPortingToolKit/psxrecomp) project
targets the Japanese v1.2 disc (`SLPS-03577`) with the Aeon Genesis English
patch v0.95b. The initial configuration uses one digital controller, a 4:3
display and OpenBIOS.

## Build on Windows

Install the [tool prerequisites](tools/README.md). From the repository root
in PowerShell, initialize both pinned dependencies and their submodules.

```powershell
git submodule update --init --recursive
```

Place your decoded CUE and matching raw BIN in `_working/decoded/`. The CUE
must name the BIN beside it. If the image is ECM-compressed, decode it first.
The build checks the data track against the hashes in [game.toml](game.toml).

```powershell
.\tools\build.ps1
```

To use a disc in another folder, pass `-Disc 'D:\Discs\Alpha Gaiden\game.cue'`.
The build activates the project toolchain, prepares the disc, generates C
from the boot executable and compiles the native application. On the first
build, CMake may download dependencies.

## Run

From the repository root, launch the application with the prepared disc.

```powershell
.\tools\activate.ps1
.\_working\game\SRWAlphaGaiden.exe --game .\game.toml --disc '.\disc\Super Robot Wars Alpha Gaiden.cue'
```

## Project files

- [game.toml](game.toml) defines the supported disc, boot addresses and runtime settings.
- [title.toml](title.toml) and [CMakeLists.txt](CMakeLists.txt) configure the native target.
- [seeds/ghidra_funcs.txt](seeds/ghidra_funcs.txt) starts with the entry point and direct call targets from the boot executable. Code loaded later from disc may need additional analysis.
- `psxrecomp/` contains the framework and `recomp-ui/` contains the launcher.

For code search, index this project and its `psxrecomp/` and `recomp-ui/`
submodules. Exclude `_working/`, `build/` and `disc/` to skip local tools,
temporary checkouts, build output and private disc data. The generated C
is available locally in `build/generated/game/` for targeted inspection.
