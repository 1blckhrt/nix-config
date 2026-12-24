"""Helper script to update nixpkgs and record the time of update."""

import argparse
import subprocess
import time
from pathlib import Path

FLAKE_DIR = Path.home() / "nix-config"
STATE_DIR = Path.home() / ".local/state/nix-config"


def run(*args) -> None:  # noqa: ANN002
    """Run a subprocess command."""
    result = subprocess.run(args, cwd=FLAKE_DIR)  # noqa: PLW1510, S603
    if result.returncode != 0:
        raise SystemExit(result.returncode)


def main() -> None:
    """Entry point."""
    parser = argparse.ArgumentParser()
    parser.add_argument("host")
    args = parser.parse_args()
    host = args.host

    STATE_DIR.mkdir(parents=True, exist_ok=True)
    pending = STATE_DIR / "switch-pending"

    run("git", "pull", "--ff-only")
    run("sudo", "nala", "upgrade")

    if host == "pc":
        run("nvidia-update")

    if not pending.exists():
        run("tack", "update", "nixpkgs")
        run("tack", "update", "nixpkgs-unstable")
        (STATE_DIR / "last-update").write_text(f"{int(time.time())}\n")
        pending.touch()

    run("nh", "home", "switch", str(FLAKE_DIR), "-c", host)
    pending.unlink()

    answer = input("Commit changes? [y/N] ")
    if answer.lower() == "y":
        run("git", "add", "-A")
        run("git", "commit", "-m", "chore: update pins")


if __name__ == "__main__":
    main()
