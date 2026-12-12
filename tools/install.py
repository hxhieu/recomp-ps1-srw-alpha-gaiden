"""Update a private Windows game installation without touching player data."""

import hashlib
import shutil
import sys
import tomllib
from pathlib import Path


def install(root: Path, destination: Path) -> None:
    build = root / "_working/game"
    if not destination.is_absolute() or destination.resolve() in (root, build):
        raise ValueError("Choose an absolute install directory separate from the source and build.")

    game = tomllib.loads((root / "game.toml").read_text(encoding="utf-8"))
    title = tomllib.loads((root / "title.toml").read_text(encoding="utf-8"))
    exe = title["title"]["executable"]
    cue = Path(game["game"]["disc"])
    image = cue.with_name(game["prepare_disc"]["bin_name"])

    # The prepared BIN is large. Reuse it on rebuilds, but never replace an
    # unfamiliar disc image in the player's folder.
    installed_image = destination / image
    installed_image.parent.mkdir(parents=True, exist_ok=True)
    if not installed_image.exists():
        shutil.copy2(root / image, installed_image)
    with installed_image.open("rb") as stream:
        if hashlib.file_digest(stream, "sha1").hexdigest() not in game["prepare_disc"]["known_sha1"]:
            raise ValueError(f"Unexpected disc image at {installed_image}. Check it before rebuilding.")
    for path in (cue, Path(game["game"]["exe"]), cue.with_name("SYSTEM.CNF")):
        shutil.copy2(root / path, destination / path)

    # Only ship runtime files. In particular, never mirror the build tree,
    # settings.toml, saves/, input bindings, or the player's mods/state.toml.
    for name in (f"{exe}.exe", f"{exe}.execution.json", "psx_game_version.txt", "replay-diagnostics.py"):
        shutil.copy2(build / name, destination / name)
    for name in ("assets", "mods/bundled"):
        shutil.copytree(build / name, destination / name, dirs_exist_ok=True)
    (destination / "bios").mkdir(exist_ok=True)
    for name in ("openbios.bin", "OpenBIOS.LICENSE"):
        shutil.copy2(build / "bios" / name, destination / "bios" / name)

    # This license also marks the install directory as PSXRecomp's game root.
    licenses = destination / "licenses"
    shutil.copytree(root / "psxrecomp/runtime/licenses", licenses, dirs_exist_ok=True)
    for project in ("psxrecomp", "recomp-ui"):
        shutil.copy2(root / project / "LICENSE", licenses / f"{project}-LICENSE")
    for name in ("PERMISSIONS.md", "THIRD_PARTY_ATTRIBUTION.md"):
        shutil.copy2(root / "psxrecomp" / name, licenses / f"psxrecomp-{name}")

    # CMake's post-build copies can be stale when only data files changed.
    for name in ("game.toml", "title.toml", "LICENSE"):
        shutil.copy2(root / name, destination / name)
    shutil.copytree(root / "assets", destination / "assets", dirs_exist_ok=True)
    print(f"Installed {destination / (exe + '.exe')}")


if __name__ == "__main__":
    install(Path(__file__).resolve().parents[1], Path(sys.argv[1]))
