# Invoked by writeShellApplication.
set -euo pipefail
umask 077

state_dir="${XDG_STATE_HOME:-$HOME/.local/state}/desktop-rust-target-cleanup"
mkdir -p "$state_dir"
exec 9>"$state_dir/lock"
flock -n 9 || exit 0

ghq_root="${GHQ_ROOT:-$HOME/ghq}"
if [[ ! -d "$ghq_root" ]]; then
  exit 0
fi

# 1. Remove stale target/ directories inside .git/bb-factory-{tasks,integrations} worktrees.
#    cargo-sweep skips hidden directories such as .git/, so clean them explicitly
#    only when nothing inside target/ has been modified in the last 2 hours.
while IFS= read -r -d '' target_dir; do
  worktree_dir="${target_dir%/target}"
  if [[ ! -f "$worktree_dir/Cargo.toml" ]]; then
    continue
  fi
  if [[ -n "$(find "$target_dir" -mmin -120 -print -quit 2>/dev/null)" ]]; then
    continue
  fi
  rm -rf -- "$target_dir"
done < <(
  find "$ghq_root" -maxdepth 9 -type d \
    \( -path '*/.git/bb-factory-tasks/*/*/target' -o -path '*/.git/bb-factory-integrations/*/target' \) \
    -prune -print0 2>/dev/null
)

# 2. Sweep stale build artifacts in regular Rust projects (older than 2 days).
cargo-sweep sweep --recursive --time 2 "$ghq_root"
