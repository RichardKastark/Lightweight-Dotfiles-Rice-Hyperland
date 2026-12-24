#!/bin/bash
TARGET_DIR="$HOME/Videos/Voice_record"
mkdir -p "$TARGET_DIR"
PIDFILE="/tmp/voicerecord.pid"

# Check if recording is actively running
if [ -f "$PIDFILE" ] && kill -0 "$(cat "$PIDFILE")" 2>/dev/null; then
    kill -INT "$(cat "$PIDFILE")"
    rm -f "$PIDFILE"
    notify-send "Voice recording stopped" "Saved in ~/Videos/Voice_record"
else
    rm -f "$PIDFILE"
    FILENAME="$TARGET_DIR/voice-$(date +%Y%m%d-%H%M%S).mp3"
    
    # Check if microphone is muted
    if [ "$(pactl get-source-mute @DEFAULT_SOURCE@ 2>/dev/null)" = "Mute: yes" ]; then
        notify-send -u critical "Warning: Microphone Muted" "Unmute to capture voice"
    fi

    ffmpeg -nostdin -f pulse -i @DEFAULT_SOURCE@ -c:a libmp3lame -b:a 128k "$FILENAME" >/dev/null 2>&1 &
    echo $! > "$PIDFILE"
    notify-send "Voice recording started" "$FILENAME"
fi
