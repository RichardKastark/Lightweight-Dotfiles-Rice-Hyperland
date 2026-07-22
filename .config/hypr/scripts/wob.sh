#!/bin/bash

XDG_RUNTIME_DIR="${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
WOBSOCK="${XDG_RUNTIME_DIR}/wob.fifo"

# Run wob in a loop to allow hot-reloading when the process is killed
while true; do
    # Ensure the named pipe exists and is indeed a pipe
    if [ ! -p "$WOBSOCK" ]; then
        rm -f "$WOBSOCK"
        mkfifo "$WOBSOCK"
    fi

    if ! pgrep -x wob >/dev/null; then
        tail -f "$WOBSOCK" | wob
    fi
    sleep 1
done
