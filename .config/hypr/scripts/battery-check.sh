#!/bin/bash
# Battery Monitoring Script - Silent & Persistent Visual Notifications (sysfs, zero-fork)

STATE_FILE="/tmp/battery-notify-state"

BAT_DIR=""
for candidate in /sys/class/power_supply/BAT*; do
    if [[ -r "$candidate/capacity" && -r "$candidate/status" ]]; then
        BAT_DIR="$candidate"
        break
    fi
done

if [[ -z "$BAT_DIR" ]]; then
    exit 0
fi

read -r PERCENT < "$BAT_DIR/capacity"
read -r RAW_STATUS < "$BAT_DIR/status"
STATE="${RAW_STATUS,,}"

if [[ -r "$STATE_FILE" ]]; then
    read -r LAST_NOTIFIED < "$STATE_FILE"
else
    LAST_NOTIFIED=100
fi
[[ "$LAST_NOTIFIED" =~ ^[0-9]+$ ]] || LAST_NOTIFIED=100

if [[ "$STATE" == "discharging" ]]; then
    for threshold in 5 10 20; do
        if [[ "$PERCENT" -le "$threshold" && "$LAST_NOTIFIED" -gt "$threshold" ]]; then
            urgency="normal"
            [[ "$threshold" -le 10 ]] && urgency="critical"

            notify-send -u "$urgency" "🔋 Battery Low ($PERCENT%)" "Please connect your charger! (${PERCENT}% remaining)"
            printf '%s\n' "$threshold" > "$STATE_FILE"
            break
        fi
    done
elif [[ "$STATE" == "charging" || "$STATE" == "full" || "$STATE" == "not charging" ]]; then
    if [[ "$LAST_NOTIFIED" -ne 100 ]]; then
        printf '100\n' > "$STATE_FILE"
    fi
fi
