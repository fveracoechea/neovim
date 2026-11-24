#!/usr/bin/env bash
set -euo pipefail

repo=$(cd "$(dirname "$0")/.." && pwd)
test_home=$(mktemp -d "${TMPDIR:-/tmp}/neovim-lock-runtime.XXXXXX")
trap 'rm -rf "$test_home"' EXIT
export HOME="$test_home"
export XDG_CONFIG_HOME="$HOME/config"
export XDG_DATA_HOME="$HOME/data"
export XDG_STATE_HOME="$HOME/state"
export XDG_CACHE_HOME="$HOME/cache"
export NVIM_APPNAME=nvim
lock="$XDG_CONFIG_HOME/nvim/nvim-pack-lock.json"
plugin="$XDG_DATA_HOME/nvim/site/pack/core/opt/retired-plugin"
seed="$HOME/seed.json"
printf '{"plugins":{}}\n' >"$seed"
bash "$repo/scripts/install-lock.sh" "$seed" "$lock"

mkdir -p "$plugin"
git init --quiet "$plugin"
git -C "$plugin" remote add origin https://example.invalid/retired-plugin
git -C "$plugin" -c user.name=Test -c user.email=test@example.invalid \
  -c commit.gpgsign=false commit --quiet --allow-empty -m Fixture
printf 'local plugin work\n' >"$plugin/local-work"

"${NVIM_BIN:-nvim}" --headless -u NONE -i NONE \
  -c 'lua vim.pack.add({}, { confirm = false })' -c 'qa!'
jq -e '.plugins | has("retired-plugin")' "$lock" >/dev/null
cp "$lock" "$HOME/drifted-lock.json"

bash "$repo/scripts/install-lock.sh" "$seed" "$lock"
cmp "$seed" "$lock"
test ! -e "$plugin"
backup=$(find "$XDG_STATE_HOME/nvim/lock-backups" -name nvim-pack-lock.json -print)
test -n "$backup"
cmp "$HOME/drifted-lock.json" "$backup"
test "$(cat "$(dirname "$backup")/plugins/retired-plugin/local-work")" = 'local plugin work'

"${NVIM_BIN:-nvim}" --headless -u NONE -i NONE \
  -c 'lua vim.pack.add({}, { confirm = false })' -c 'qa!'
cmp "$seed" "$lock"
bash "$repo/scripts/install-lock.sh" "$seed" "$lock"
test "$(find "$XDG_STATE_HOME/nvim/lock-backups" -name nvim-pack-lock.json | wc -l)" -eq 1
printf 'Retired plugins no longer cause recurring lockfile conflicts\n'
