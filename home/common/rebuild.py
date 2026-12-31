import json
import os
import re
import subprocess
import sys
from pathlib import Path

# Also used by the nvidia-vaapi-driver overlay in modules/nixos/desktop/steam.nix.
OS_PATCH = "home/desktop/vr/patches/ffmpeg-8.0-vulkan-cuda-packed-format.patch"
HOME_PATHS = ("home/", "skills/", "codex-plugins/", "pi-extensions/", "docs/", "tests/")
HOME_INPUTS = {
    "agent-skills-nix", "ax", "bb-factory", "codex-cli-nix", "codex-plugins",
    "dms", "herdr", "home-manager", "nixpkgs-unstable", "noctalia", "opencode",
    "pi-extensions", "pi-nix", "skills", "voxtype", "zen-browser",
}


def os_lock(data):
    lock = json.loads(data)
    nodes = lock["nodes"]
    root = nodes[lock["root"]]
    inputs = root["inputs"]

    def reachable(refs):
        seen = set()
        pending = list(refs)
        while pending:
            ref = pending.pop()
            # A follows path depends on the corresponding root input's graph.
            if isinstance(ref, list):
                ref = inputs[ref[0]]
            if ref not in seen:
                seen.add(ref)
                pending.extend(nodes[ref].get("inputs", {}).values())
        return seen

    home = reachable(v for k, v in inputs.items() if k in HOME_INPUTS)
    root["inputs"] = {k: v for k, v in inputs.items() if k not in HOME_INPUTS}
    for key in home - reachable(root["inputs"].values()):
        del nodes[key]
    return lock


def git(*args):
    return subprocess.check_output(["git", *args])


def deployed(host):
    try:
        tool = "darwin-version" if host == "darwin" else "nixos-version"
        rev = subprocess.check_output([tool, "--configuration-revision"], text=True).strip()
        if re.fullmatch("[0-9a-f]{40}", rev):
            git("cat-file", "-e", rev + "^{commit}")
            return rev
    except (OSError, subprocess.CalledProcessError, ValueError):
        pass
    return None


def os_changes(base):
    tracked = git("diff", "--no-renames", "--name-only", "-z", base, "--")
    others = git("ls-files", "--others", "--exclude-standard", "-z")
    for path in os.fsdecode(tracked + others).split("\0"):
        if path == OS_PATCH:
            yield path
            continue
        if not path or path == "README.md" or path.startswith(HOME_PATHS):
            continue
        if path == "flake.lock":
            try:
                if os_lock(git("show", base + ":flake.lock")) == os_lock(Path(path).read_bytes()):
                    continue
            except (OSError, subprocess.CalledProcessError, ValueError, KeyError, TypeError, IndexError, AttributeError):
                pass
        yield path


def main(host, hm, *args):
    if args not in ((), ("home",), ("os",), ("status",)):
        sys.exit("usage: re [status|home|os]")
    # The wrapper enters /etc/nixos. Nix path: inputs reject symlink ancestors on macOS.
    target = f"{Path.cwd()}#{host}"
    flake = ["--flake", "path:" + target]
    home = [hm, "switch", "-b", "hm-backup", *flake]
    if host == "darwin":
        rebuild, steps = "darwin-rebuild", ["build", "switch"]
    else:
        rebuild, steps = "nixos-rebuild", ["dry-activate", "test", "switch"]
    if args == ("os",):
        os.execvp("sudo", ["sudo", rebuild, steps[0], *flake])
    if args == ("home",):
        os.execv(hm, home)

    rev = deployed(host)
    try:
        changes = sorted(os_changes(rev or "HEAD"))
    except (OSError, subprocess.CalledProcessError):
        rev, changes = None, []
    if rev and not changes:
        if not args:
            os.execv(hm, home)
        print("Home Manager only: re home")
        return

    if not rev:
        print("Unknown OS revision or unavailable diff. Local changes only:")
    print("OS review required:")
    for path in changes:
        print(" ", repr(path))
    if host != "darwin":
        print("Commit changes first so NixOS records the Git revision for re.")
        flake = ["--flake", target]
    print("Review each step manually:")
    for step in steps:
        print("sudo", rebuild, step, *flake)


main(*sys.argv[1:])
