#!/bin/bash
mkdir -p ~/Videos
PIDFILE="/tmp/wf-recorder.pid"
MODULES_FILE="/tmp/wf-recorder-modules.txt"

# Check if wf-recorder is actively running in the system
if pgrep -x "wf-recorder" >/dev/null; then
    # Stop recording
    pkill -INT -x "wf-recorder"
    rm -f "$PIDFILE"
    
    # Clean up virtual audio loopbacks and sinks
    if [ -f "$MODULES_FILE" ]; then
        while read -r mod_id; do
            pactl unload-module "$mod_id" 2>/dev/null
        done < "$MODULES_FILE"
        rm -f "$MODULES_FILE"
    fi
    
    notify-send "Recording stopped" "Saved in ~/Videos"
else
    # Start recording
    rm -f "$PIDFILE"
    rm -f "$MODULES_FILE"
    
    # 1. Create combined virtual device on the fly
    SINK_ID=$(pactl load-module module-null-sink sink_name=Combined)
    echo "$SINK_ID" >> "$MODULES_FILE"
    
    # Get active default system sink and source (mic)
    DEFAULT_SINK=$(pactl get-default-sink)
    DEFAULT_SOURCE=$(pactl get-default-source)
    
    # Loopback desktop audio to Combined sink
    LOOP1_ID=$(pactl load-module module-loopback sink=Combined source="${DEFAULT_SINK}.monitor")
    echo "$LOOP1_ID" >> "$MODULES_FILE"
    
    # Loopback microphone to Combined sink
    LOOP2_ID=$(pactl load-module module-loopback sink=Combined source="${DEFAULT_SOURCE}")
    echo "$LOOP2_ID" >> "$MODULES_FILE"
    
    # 2. Start wf-recorder capturing from Combined.monitor
    FILENAME=~/Videos/recording-mic-$(date +%Y%m%d-%H%M%S).mp4
    wf-recorder --audio=Combined.monitor -f "$FILENAME" &
    echo $! > "$PIDFILE"
    notify-send "Recording started (Mic + Audio)" "$FILENAME"
fi
