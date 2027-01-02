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
	# mini.diff colors the line number, so a reversed group paints the whole number column.
	output=$("${NVIM_BIN:-nvim}" --headless -c 'lua
    local reversed = {}
    for _, group in ipairs { "MiniDiffSignAdd", "MiniDiffSignChange", "MiniDiffSignDelete" } do
      if vim.api.nvim_get_hl(0, { name = group, link = false }).reverse then
        table.insert(reversed, group)
      end
    end
    io.stdout:write(vim.g.colors_name .. "|" .. vim.v.errmsg .. "|" .. table.concat(reversed, ","))' -c 'qa!' 2>/dev/null)
	if [[ $output != "$colors||" ]]; then
		printf 'Theme folder "%s" loaded "%s", expected "%s"\n' "$folder" "$output" "$colors||" >&2
		exit 1
	fi
	jq -e --arg colors "$colors" '.colorscheme == $colors' \
		"${XDG_CACHE_HOME:-$HOME/.cache}/nvim/diffbandit/pager-theme-dark.json" >/dev/null
}

expect "" catppuccin-mocha
expect catppuccin catppuccin-mocha
expect nord nord
expect unknown catppuccin-mocha
printf 'Theme checks passed\n'
