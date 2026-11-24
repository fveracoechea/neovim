#!/usr/bin/env bash
set -euo pipefail

check_only=false
if [[ ${1:-} == --check ]]; then
  check_only=true
  shift
fi
if (( $# < 2 || $# > 4 )); then
  printf 'Usage: install-lock.sh [--check] seed target [plugin-directory] [backup-directory]\n' >&2
  exit 2
fi

seed=$1
target=$2
baseline="$target.base"
plugins=${3:-"${XDG_DATA_HOME:-$HOME/.local/share}/nvim/site/pack/core/opt"}
backups=${4:-"${XDG_STATE_HOME:-$HOME/.local/state}/nvim/lock-backups"}

for file in "$target" "$baseline"; do
  if [[ -L $file || (-e $file && ! -f $file) ]]; then
    printf 'Refusing to replace plugin lock path: %s\n' "$file" >&2
    exit 1
  fi
done

if [[ -L $plugins || (-e $plugins && ! -d $plugins) ]]; then
  printf 'Refusing to reconcile plugin directory: %s\n' "$plugins" >&2
  exit 1
fi

jq -e 'type == "object" and (.plugins | type == "object")' "$seed" >/dev/null
archive_lock=false
if [[ -f $target ]] && ! cmp -s "$seed" "$target"; then
  if [[ ! -f $baseline ]] || ! cmp -s "$baseline" "$target"; then
    if [[ ! -f $baseline ]] || ! jq -e \
      --slurpfile baseline "$baseline" --slurpfile seed "$seed" '
        . as $current | $baseline[0] as $previous | $seed[0] as $next
        | if (.plugins | type) != "object" or ($previous.plugins | type) != "object" then false
          else
            (($current.plugins | keys) - ($previous.plugins | keys)) as $added
            | (($current | .plugins |= with_entries(
                select(.key as $name | $previous.plugins | has($name))
              )) == $previous)
              and all($added[]; . as $name |
                ($next.plugins | has($name) | not) or $current.plugins[$name] == $next.plugins[$name])
          end
      ' "$target" >/dev/null; then
      printf 'Plugin lockfile has local changes: %s\nUpdate plugins in the shared Neovim checkout instead.\n' "$target" >&2
      exit 1
    fi
    archive_lock=true
  fi
fi

retired=()
shopt -s nullglob dotglob
for plugin in "$plugins"/*; do
  name=${plugin##*/}
  if ! jq -e --arg name "$name" '.plugins | has($name)' "$seed" >/dev/null; then
    retired+=("$plugin")
  fi
done

if $check_only; then
  exit 0
fi

if $archive_lock || (( ${#retired[@]} > 0 )); then
  umask 077
  mkdir -p "$backups"
  backup=$(mktemp -d "$backups/retired.XXXXXX")
  if [[ -f $target ]]; then
    cp "$target" "$backup/nvim-pack-lock.json"
  fi
  if [[ -f $baseline ]]; then
    cp "$baseline" "$backup/nvim-pack-lock.json.base"
  fi
  mkdir -p "$backup/plugins"
  for plugin in "${retired[@]}"; do
    mv "$plugin" "$backup/plugins/"
  done
  printf 'Archived runtime plugin lock changes and retired plugins in %s\n' "$backup"
fi

mkdir -p "$(dirname "$target")"
install -m644 "$seed" "$target"
install -m644 "$seed" "$baseline"
