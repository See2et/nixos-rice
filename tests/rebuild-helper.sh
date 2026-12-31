#!/usr/bin/env bash
set -euo pipefail

helper=$(cd "$(dirname "$0")/.." && pwd)/home/common/rebuild.py
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp" PATH="$tmp/bin:$PATH" GIT_CONFIG_NOSYSTEM=1
mkdir "$tmp/bin" "$tmp/repo"
ln -s repo "$tmp/etc-link"
cd "$tmp/etc-link"
repo=$(pwd -P)
echo "#!$BASH" > "$tmp/bin/stub"
cat >> "$tmp/bin/stub" <<'STUB'
set -eu
case ${0##*/} in
  nixos-version|darwin-version)
    [[ $1 == --configuration-revision ]]
    echo "$REV" ;;
  *) echo "${0##*/} $*" >> "$HOME/calls" ;;
esac
STUB
chmod +x "$tmp/bin/stub"
for tool in nixos-version darwin-version sudo home-manager nixos-rebuild darwin-rebuild; do
  ln -s stub "$tmp/bin/$tool"
done

git init -q
patch=home/desktop/vr/patches/ffmpeg-8.0-vulkan-cuda-packed-format.patch
mkdir -p "${patch%/*}"
echo base > "$patch"
echo base > system.nix
echo '{"root":"root","nodes":{"root":{"inputs":{"skills":"skills","nixpkgs":"shared"}},"skills":{"inputs":{"dep":"dep","common":"shared"}},"dep":{"rev":"a"},"shared":{"rev":"b"}}}' > flake.lock
git add .
git -c user.name=test -c user.email=test@example.org commit -qm base
export REV
REV=$(git rev-parse HEAD)

check() {
  local expected=$1 host=$2
  shift 2
  : > "$tmp/calls"
  python3 -I "$helper" "$host" "$tmp/bin/home-manager" "$@" > "$tmp/out"
  if [[ $(cat "$tmp/calls") != "$expected" ]]; then
    cat "$tmp/out" "$tmp/calls" >&2
    exit 1
  fi
}

echo changed > "$patch"
check '' desktop
grep -Fq "$patch" "$tmp/out"
git restore "$patch"

touch home/new
sed 's/"a"/"changed"/' flake.lock > updated && mv updated flake.lock
check '' desktop status
grep -q 're home' "$tmp/out"
check "home-manager switch -b hm-backup --flake path:$repo#desktop" desktop

sed 's/"b"/"changed"/' flake.lock > updated && mv updated flake.lock
check '' desktop
grep -q flake.lock "$tmp/out"
git restore flake.lock
touch untracked.nix
check '' wsl
grep -q untracked.nix "$tmp/out"
rm untracked.nix
git mv system.nix home/moved
git -c user.name=test -c user.email=test@example.org commit -qm move
check '' wsl status
grep -q system.nix "$tmp/out"
check '' wsl
grep -qi 'commit' "$tmp/out"
for step in dry-activate test switch; do
  grep -Fxq "sudo nixos-rebuild $step --flake $repo#wsl" "$tmp/out"
done
check "home-manager switch -b hm-backup --flake path:$repo#wsl" wsl home
check "sudo nixos-rebuild dry-activate --flake path:$repo#wsl" wsl os
check "home-manager switch -b hm-backup --flake path:$repo#darwin" darwin home
check "sudo darwin-rebuild build --flake path:$repo#darwin" darwin os

REV=unknown
check '' darwin
grep -q 'Unknown OS revision' "$tmp/out"
grep -Fxq "sudo darwin-rebuild switch --flake path:$repo#darwin" "$tmp/out"
check '' desktop
grep -q 'Unknown OS revision' "$tmp/out"
