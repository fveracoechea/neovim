#!/usr/bin/env bash
set -euo pipefail

state="${XDG_STATE_HOME:-$HOME/.local/state}/theme"
folders=$(mktemp -d "${TMPDIR:-/tmp}/neovim-themes.XXXXXX")
saved=""
if [[ -L $state ]]; then
  saved=$(readlink "$state")
elif [[ -e $state ]]; then
  printf '%s is not a link\n' "$state" >&2
  exit 1
fi
restore() {
  rm -f "$state"
  [[ -z $saved ]] || ln -s "$saved" "$state"
  rm -rf "$folders"
}
trap restore EXIT
mkdir -p "$(dirname "$state")"

expect() {
  local folder="$1" colors="$2" output
  rm -f "$state"
  if [[ -n $folder ]]; then
    mkdir -p "$folders/$folder"
    ln -s "$folders/$folder" "$state"
  fi
  output=$("${NVIM_BIN:-nvim}" --headless -c 'lua io.stdout:write(vim.g.colors_name .. "|" .. vim.v.errmsg)' -c 'qa!' 2>/dev/null)
  if [[ $output != "$colors|" ]]; then
    printf 'Theme folder "%s" loaded "%s", expected "%s"\n' "$folder" "$output" "$colors|" >&2
    exit 1
  fi
}

expect "" catppuccin-mocha
expect catppuccin catppuccin-mocha
expect nord nord
expect unknown catppuccin-mocha
printf 'Theme checks passed\n'
