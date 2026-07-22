#!/bin/bash
mkdir -p ~/Videos
PIDFILE="/tmp/wf-recorder.pid"

# Check if wf-recorder is actively running in the system
if pgrep -x "wf-recorder" >/dev/null; then
    pkill -INT -x "wf-recorder"
    rm -f "$PIDFILE"
    notify-send "Recording stopped" "Saved in ~/Videos"
else
    rm -f "$PIDFILE"
    
    # Get the active system default output monitor
    DEFAULT_SINK=$(pactl get-default-sink)
    
    FILENAME=~/Videos/recording-$(date +%Y%m%d-%H%M%S).mp4
    wf-recorder --audio="${DEFAULT_SINK}.monitor" -f "$FILENAME" &
    echo $! > "$PIDFILE"
    notify-send "Recording started (Audio)" "$FILENAME"
fi
