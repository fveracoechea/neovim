#!/usr/bin/env bash
set -euo pipefail

repo=$(cd "$(dirname "$0")/.." && pwd)
test_home=$(mktemp -d "${TMPDIR:-/tmp}/neovim-lock-install.XXXXXX")
trap 'rm -rf "$test_home"' EXIT
export HOME="$test_home"
export XDG_DATA_HOME="$HOME/data"
export XDG_STATE_HOME="$HOME/state"
seed="$HOME/seed.json"
lock="$HOME/config/nvim-pack-lock.json"
plugins="$XDG_DATA_HOME/nvim/site/pack/core/opt"
printf '{"plugins":{"kept":{"rev":"original","src":"https://example.invalid/kept"}}}\n' >"$seed"
bash "$repo/scripts/install-lock.sh" "$seed" "$lock"

mkdir -p "$plugins/retired"
printf 'preserved plugin files\n' >"$plugins/retired/local-work"
jq '.plugins.retired = {rev: "retired", src: "https://example.invalid/retired"}' "$seed" >"$lock"
cp "$lock" "$HOME/drifted.json"
bash "$repo/scripts/install-lock.sh" --check "$seed" "$lock"
cmp "$HOME/drifted.json" "$lock"
test -d "$plugins/retired"
test ! -e "$XDG_STATE_HOME"

bash "$repo/scripts/install-lock.sh" "$seed" "$lock"
cmp "$seed" "$lock"
cmp "$seed" "$lock.base"
test ! -e "$plugins/retired"
backup=$(find "$XDG_STATE_HOME/nvim/lock-backups" -name nvim-pack-lock.json -print)
cmp "$HOME/drifted.json" "$backup"
test "$(cat "$(dirname "$backup")/plugins/retired/local-work")" = 'preserved plugin files'

jq '.plugins.kept.rev = "intentional-local-update"' "$seed" >"$lock"
cp "$lock" "$HOME/edited.json"
for mode in --check install; do
  args=()
  if [[ $mode == --check ]]; then
    args+=(--check)
  fi
  if bash "$repo/scripts/install-lock.sh" "${args[@]}" "$seed" "$lock" >"$HOME/conflict.log" 2>&1; then
    printf 'Installer accepted changed managed plugin revisions\n' >&2
    exit 1
  fi
  cmp "$HOME/edited.json" "$lock"
  cmp "$seed" "$lock.base"
done

cp "$seed" "$lock"
mkdir -p "$plugins/kept"
printf 'retired tracked plugin\n' >"$plugins/kept/local-work"
printf '{"plugins":{}}\n' >"$seed"
bash "$repo/scripts/install-lock.sh" "$seed" "$lock"
cmp "$seed" "$lock"
cmp "$seed" "$lock.base"
test ! -e "$plugins/kept"
saved=$(find "$XDG_STATE_HOME/nvim/lock-backups" -path '*/plugins/kept/local-work' -print)
test "$(cat "$saved")" = 'retired tracked plugin'

printf 'Plugin lock reconciliation checks passed\n'
