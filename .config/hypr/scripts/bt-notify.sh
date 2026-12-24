#!/bin/bash
# Kill previous instances of bt-notify.sh to avoid duplicate notifications
for pid in $(pgrep -f "bt-notify.sh"); do
    if [ "$pid" != "$$" ] && [ "$pid" != "$PPID" ]; then
        kill "$pid" 2>/dev/null
    fi
done

dbus-monitor --system "type='signal',interface='org.freedesktop.DBus.Properties',member='PropertiesChanged',path_namespace='/org/bluez'" 2>/dev/null | \
while read -r line; do
    if [[ "$line" == *'"Connected"'* ]]; then
        read -r value_line
        if [[ "$value_line" == *"true"* ]]; then
            notify-send -i bluetooth "Bluetooth" "Device connected"
        elif [[ "$value_line" == *"false"* ]]; then
            notify-send -i bluetooth "Bluetooth" "Device disconnected"
        fi
    fi
done
