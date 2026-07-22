#!/bin/bash

XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
WOBSOCK="${XDG_RUNTIME_DIR}/wob.fifo"

# Exit if the named pipe does not exist
if [ ! -p "$WOBSOCK" ]; then
    exit 1
fi

case "$1" in
    volume_up)
        pamixer -u # Unmute
        pamixer -i 5
        pamixer --get-volume > "$WOBSOCK"
        ;;
    volume_down)
        pamixer -u # Unmute
        pamixer -d 5
        pamixer --get-volume > "$WOBSOCK"
        ;;
    volume_mute)
        pamixer -t
        if pamixer --get-mute; then
            echo 0 > "$WOBSOCK"
        else
            pamixer --get-volume > "$WOBSOCK"
        fi
        ;;
    mic_mute)
        pamixer --default-source -t
        ;;
    brightness_up)
        brightnessctl set +5%
        brightnessctl -m | cut -d, -f4 | tr -d % > "$WOBSOCK"
        ;;
    brightness_down)
        brightnessctl set 5%-
        brightnessctl -m | cut -d, -f4 | tr -d % > "$WOBSOCK"
        ;;
esac
