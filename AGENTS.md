# Project maintenance instructions

- Research artifacts and intermediate files put under git ignored root `_working` folder
- Create `uv` project for support scriptings, under root `tools`
- Keep architecture documentation under root `docs`
- Do not keep ledger files but instead use `nmem` for work history
- Use a headless emulator to take screenshots to check and verify
- Always capture verification screenshots for each change and save them in a relevant subfolder under `reviews/` for user review.

## Windows toolchain

- Run `.\tools\activate.ps1` from the project root in each PowerShell session. It restores the pinned UCRT64 GCC toolchain in `_working/msys2/ucrt64` and the uv environment in `tools/.venv`. See [tools/README.md](tools/README.md) for prerequisites.
- Use the activated compiler, CMake, Ninja and Python. Keep builds independent of global MinGW and use a fresh CMake build directory when switching toolchains.
- Pass `--toolchain-bin "$env:PSX_MINGW_BIN"` to the upstream Windows release packager.

## Alpha Gaiden and PSXRecomp

- Keep the original files in `_working/_iso/` read-only. The supplied English patch v0.95b BIN is ECM-compressed despite its extension. Use the CUE in `_working/decoded/` with its matching raw BIN. Expect disc ID `SLPS-03577` and boot executable `SLPS_035.77`.
- Use `tools/title.py add` from the [PSXRecomp](https://github.com/RetroPortingToolKit/psxrecomp) checkout to scaffold a new title. It initializes Git, adds `psxrecomp` and `recomp-ui` as submodules and rewrites `.gitignore`. Scaffold in a fresh directory and preserve this project's existing files and ignore rules when integrating.
- Keep disc images, BIOS dumps and generated game code out of source control.

## Verification and handoff

- For framework checks, boot bundled OpenBIOS with `--headless --no-launcher --renderer software` and an isolated `--memcard-dir` under `_working/`. For game changes, capture the affected game screen. OpenBIOS verifies the runtime only.
- For TCP screenshots, use a debug-enabled build with `PSX_DEBUG_SERVER=1` and a dedicated loopback port. Send each newline-terminated JSON command on a fresh connection. Inspect the PNGs before saving them under `reviews/<change>/`.
- Use `recomp-srwag-ps1` as the nmem project key. Keep build results, known test failures and session handoffs in nmem.
