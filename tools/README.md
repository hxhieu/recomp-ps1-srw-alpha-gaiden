# Windows build environment

From the project root in PowerShell, run this once per session.

```powershell
.\tools\activate.ps1
gcc -dumpfullversion
cmake --version
ninja --version
```

The bootstrap requires Git for Windows, uv and Windows tar with Zstandard
support. It restores Python, CMake and Ninja in `tools/.venv` and GCC,
binutils and zlib in `_working/msys2/ucrt64`. The first setup downloads
missing packages. MSYS2 archives are checked against `ucrt64.sha256` and
cached in `_working/msys2/cache`. No global MSYS2 installation is needed.

Use a fresh CMake build directory when switching from MINGW64 to UCRT64.
Old CMake caches and compiled objects can refer to the previous compiler
and C runtime.

PSXRecomp uses the local GCC tools for the active PowerShell session.
The script sets `RETCOMM_TOOLCHAIN_MIN_VERSION=off` because the upstream
version check applies to its prebuilt Clang bundle. For the upstream Windows
release packager, pass `--toolchain-bin "$env:PSX_MINGW_BIN"`.
Close the shell to return to your usual environment.
