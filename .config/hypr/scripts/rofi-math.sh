#!/bin/bash
SYMBOLS_FILE="$HOME/.config/rofi/math-symbols.txt"

[ ! -f "$SYMBOLS_FILE" ] && exit 1

# Filter out comment lines and empty lines, then show in Rofi
SELECTED=$(grep -v '^[[:space:]]*#' "$SYMBOLS_FILE" | grep -v '^[[:space:]]*$' | rofi -dmenu -i -p "󰿈 Simbol" -theme-str 'listview { lines: 10; }')

[ -z "$SELECTED" ] && exit 0

# Extract the symbol (first column) and copy it to the clipboard
SYMBOL=$(echo "$SELECTED" | awk '{print $1}')

echo -n "$SYMBOL" | wl-copy
