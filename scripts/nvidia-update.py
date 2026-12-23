"""Helper script to automate NVIDIA driver updates."""

import json
import subprocess
import tomllib
from pathlib import Path

FILE = Path.home() / "nix-config/data/nvidia.toml"


def run(*args) -> str:  # noqa: ANN002
    """Run a subprocess command."""
    result = subprocess.run(args, check=True, stdout=subprocess.PIPE, text=True)  # noqa: S603
    return result.stdout.strip()


def main() -> None:
    """Run the version checker, and update the TOML file if necessary."""
    version = run("/usr/sbin/modinfo", "-F", "version", "nvidia")

    if FILE.exists():
        data = tomllib.loads(FILE.read_text())
        if data.get("version") == version:
            print(f"NVIDIA {version} is already recorded, skipping...")
            return

    url = f"https://download.nvidia.com/XFree86/Linux-x86_64/{version}/NVIDIA-Linux-x86_64-{version}.run"
    output = run("nix", "store", "prefetch-file", "--json", url)
    sha256 = json.loads(output)["hash"]

    FILE.write_text(f'version = "{version}"\nsha256 = "{sha256}"\n')
    print(f"Updated to NVIDIA {version}")


if __name__ == "__main__":
    main()
