#!/bin/bash
WALLPAPER_DIR="$HOME/Pictures/Wallpapers"
THUMB_DIR="$HOME/.cache/wallpaper-thumbs"
SYMLINK_PATH="$HOME/.config/hypr/current_wallpaper"

mkdir -p "$THUMB_DIR"

# Handle session startup initialization
if [ "$1" = "--init" ]; then
    if [ -h "$SYMLINK_PATH" ]; then
        SELECTED_PATH=$(readlink -f "$SYMLINK_PATH")
        awww img "$SELECTED_PATH"
        exit 0
    else
        cd "$WALLPAPER_DIR" || exit 1
        first_wall=$(ls *.jpg *.png *.jpeg 2>/dev/null | head -n 1)
        if [ -n "$first_wall" ]; then
            SELECTED_PATH="$WALLPAPER_DIR/$first_wall"
            awww img "$SELECTED_PATH"
            ln -sf "$SELECTED_PATH" "$SYMLINK_PATH"
            matugen image "$SELECTED_PATH" -t scheme-smart
        fi
        exit 0
    fi
fi

cd "$WALLPAPER_DIR" || exit 1

# Generate thumbnails only if they do not exist or if the original changed
for img in *.jpg *.png *.jpeg; do
    [ -e "$img" ] || continue
    thumb="$THUMB_DIR/$img"
    if [ ! -f "$thumb" ] || [ "$img" -nt "$thumb" ]; then
        magick "$img" -resize 300x300 "$thumb"
    fi
done

# Selector using Rofi in a grid
SELECTED_WALL=$(for img in *.jpg *.png *.jpeg; do
    [ -e "$img" ] || continue
    echo -en "$img\0icon\x1f$THUMB_DIR/$img\n"
    done | rofi -dmenu -show-icons -p "Wallpaper" \
    -theme-str '
        window { width: 900px; }
        listview { columns: 3; lines: 3; }
        element { orientation: vertical; padding: 15px; }
        element-icon { size: 180px; horizontal-align: 0.5; }
        element-text { horizontal-align: 0.5; }
    ')

[ -z "$SELECTED_WALL" ] && exit 1
SELECTED_PATH="$WALLPAPER_DIR/$SELECTED_WALL"

# Apply background and regenerate palette
awww img "$SELECTED_PATH" --transition-type wipe --transition-fps 60 --transition-duration 3
matugen image "$SELECTED_PATH" -t scheme-smart

mkdir -p "$(dirname "$SYMLINK_PATH")"
ln -sf "$SELECTED_PATH" "$SYMLINK_PATH"
