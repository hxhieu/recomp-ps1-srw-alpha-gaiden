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

The Windows build installs the game in `D:\Games\SRWAGRecomp`. Set
`$env:SRWAG_INSTALL_DIR` to another absolute path before building and running
to use a different folder. CMake and Ninja keep their files in `_working/game/`.

Every successful build refreshes the executable, `game.toml`, `title.toml`,
assets, OpenBIOS and bundled mods. The installer copies the prepared disc
once and checks its hash on later builds. Keep this installation private
because it includes your disc data.

The launcher stores `settings.toml` beside the installed executable.
Memory cards, save states and replays live in its `saves/` folder. Rebuilding
leaves those files, controller bindings and mod preferences alone.

## Run

Open `D:\Games\SRWAGRecomp\SRWAlphaGaiden.exe` directly, or run the installed
game from the repository root with the following command.

```powershell
.\tools\run.ps1
```

The script sends freeze dumps, the heartbeat and the last-run report to
`_working/diagnostics/`. A direct launch writes these reports to the current
working directory. Both launch methods use the same installed settings and
saves. Use absolute paths for extra file arguments passed to the script.

## Project files

- [game.toml](game.toml) defines the supported disc, boot addresses and runtime settings.
- [title.toml](title.toml) and [CMakeLists.txt](CMakeLists.txt) configure the native target.
- [seeds/ghidra_funcs.txt](seeds/ghidra_funcs.txt) starts with the entry point and direct call targets from the boot executable. Code loaded later from disc may need additional analysis.
- `psxrecomp/` contains the framework and `recomp-ui/` contains the launcher.

For code search, index this project and its `psxrecomp/` and `recomp-ui/`
submodules. Exclude `_working/`, `build/` and `disc/` to skip local tools,
temporary checkouts, build output and private disc data. The generated C
is available locally in `build/generated/game/` for targeted inspection.
