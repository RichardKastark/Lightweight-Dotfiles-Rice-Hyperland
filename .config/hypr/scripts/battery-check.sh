#!/bin/bash
# Battery Monitoring Script - Silent & Persistent Visual Notifications

STATE_FILE="/tmp/battery-notify-state"
BATTERY=$(upower -e | grep BAT | head -n 1)

if [ -z "$BATTERY" ]; then
    exit 0
fi

INFO=$(upower -i "$BATTERY")
PERCENT=$(echo "$INFO" | grep -oP 'percentage:\s*\K[0-9]+')
STATE=$(echo "$INFO" | grep -oP 'state:\s*\K\w+')
LAST_NOTIFIED=$(cat "$STATE_FILE" 2>/dev/null || echo 100)

if [[ "$STATE" == "discharging" ]]; then
    for threshold in 20 10 5; do
        if [[ "$PERCENT" -le "$threshold" && "$LAST_NOTIFIED" -gt "$threshold" ]]; then
            urgency="normal"
            [[ "$threshold" -le 10 ]] && urgency="critical"
            
            notify-send -u "$urgency" "🔋 Battery Low ($PERCENT%)" "Please connect your charger! (${PERCENT}% remaining)"
            echo "$threshold" > "$STATE_FILE"
        fi
    done
elif [[ "$STATE" == "charging" || "$STATE" == "fully-charged" ]]; then
    echo 100 > "$STATE_FILE"
fi
