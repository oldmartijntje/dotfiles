#!/usr/bin/env bash
# Rofi help menu: lists markdown files in ~/.config/docs/help and opens the selected one.
help_dir="$HOME/.config/docs/help"

selected=$(find "$help_dir" -maxdepth 1 -type f -name '*.md' -printf '%f\n' \
    | sed 's/\.md$//' | sort | rofi -dmenu -i -p "Help")

[[ -z "$selected" ]] && exit 0
file="$help_dir/$selected.md"
[[ -f "$file" ]] || exit 1

if command -v glow >/dev/null 2>&1; then
    kitty --title "Help: $selected" glow -p "$file"
else
    kitty --title "Help: $selected" vim -R -c 'set mouse=' "$file"
fi
