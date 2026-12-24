#!/bin/bash
mkdir -p ~/Videos
PIDFILE="/tmp/wf-recorder.pid"
MODULES_FILE="/tmp/wf-recorder-modules.txt"

# Check if wf-recorder is actively running in the system
if pgrep -x "wf-recorder" >/dev/null; then
    # Stop recording cleanly so MP4 metadata finalizes
    pkill -INT -x "wf-recorder"
    for _ in {1..20}; do
        pgrep -x "wf-recorder" >/dev/null || break
        sleep 0.1
    done
    rm -f "$PIDFILE"

    # Clean up virtual audio loopbacks and sinks (reverse order)
    if [ -f "$MODULES_FILE" ]; then
        tac "$MODULES_FILE" | while read -r mod_id; do
            [ -n "$mod_id" ] && pactl unload-module "$mod_id" 2>/dev/null
        done
        rm -f "$MODULES_FILE"
    fi

    notify-send "Recording stopped" "Saved in ~/Videos"
else
    # Start recording
    rm -f "$PIDFILE"
    rm -f "$MODULES_FILE"

    # Get active default system sink and source (mic)
    DEFAULT_SINK=$(pactl get-default-sink)
    DEFAULT_SOURCE=$(pactl get-default-source)
    MIC_SOURCE="$DEFAULT_SOURCE"
    MIC_LABEL="Mic + Audio"

    # If default mic is a Bluetooth headset currently in A2DP (playback-only) profile,
    # fall back to the built-in laptop mic so A2DP audio quality stays high and voice records cleanly.
    if [[ "$DEFAULT_SOURCE" == bluez_input.* ]]; then
        BT_MAC="${DEFAULT_SOURCE#bluez_input.}"
        BT_CARD="bluez_card.${BT_MAC//:/_}"
        BT_PROFILE=$(pactl list cards | awk -v card="$BT_CARD" '
            $0 ~ "Name: " card "$" { found=1; next }
            found && /Active Profile:/ { print $3; exit }
        ')
        if [[ "$BT_PROFILE" == a2dp* ]]; then
            LOCAL_MIC=$(pactl list short sources | awk '$2 ~ /^alsa_input\./ && $2 !~ /\.monitor$/ { print $2; exit }')
            if [ -n "$LOCAL_MIC" ]; then
                MIC_SOURCE="$LOCAL_MIC"
                MIC_LABEL="Laptop Mic + Audio"
            fi
        fi
    fi

    # Warn if selected microphone is muted
    if [ "$(pactl get-source-mute "$MIC_SOURCE" 2>/dev/null)" = "Mute: yes" ]; then
        notify-send -u critical "Warning: Microphone Muted" "Unmute $MIC_SOURCE to capture voice"
    fi

    # 1. Create combined virtual sink on the fly
    SINK_ID=$(pactl load-module module-null-sink sink_name=Combined)
    echo "$SINK_ID" >> "$MODULES_FILE"

    # Loopback desktop audio to Combined sink
    LOOP1_ID=$(pactl load-module module-loopback sink=Combined source="${DEFAULT_SINK}.monitor")
    echo "$LOOP1_ID" >> "$MODULES_FILE"

    # Loopback microphone to Combined sink
    LOOP2_ID=$(pactl load-module module-loopback sink=Combined source="$MIC_SOURCE")
    echo "$LOOP2_ID" >> "$MODULES_FILE"

    # Give PipeWire a moment to wire up the loopback links before starting wf-recorder
    sleep 0.3

    # 2. Start wf-recorder capturing from Combined.monitor
    FILENAME=~/Videos/recording-mic-$(date +%Y%m%d-%H%M%S).mp4
    wf-recorder --audio=Combined.monitor -f "$FILENAME" &
    echo $! > "$PIDFILE"
    notify-send "Recording started ($MIC_LABEL)" "$FILENAME"
fi
