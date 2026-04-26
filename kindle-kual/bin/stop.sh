#!/bin/sh

EXT_DIR=/mnt/us/extensions/filebrowser
CFG="$EXT_DIR/bin/config.json"
PID_FILE="$EXT_DIR/bin/filebrowser.pid"

get_json_number() {
    key="$1"
    default="$2"
    val=$(grep "\"$key\"" "$CFG" 2>/dev/null | sed 's/.*: *\([0-9][0-9]*\).*/\1/' | head -n1)
    [ -n "$val" ] && echo "$val" || echo "$default"
}

PORT=$(get_json_number "port" "8088")

if [ ! -f "$PID_FILE" ]; then
    /usr/sbin/eips 1 35 "File Browser not running"
else
    PID=$(cat "$PID_FILE")
    if kill -0 "$PID" 2>/dev/null; then
        kill "$PID"
        /usr/sbin/eips 1 35 "File Browser stopped (PID: $PID)"
    else
        /usr/sbin/eips 1 35 "Stale PID file cleaned"
    fi
    rm -f "$PID_FILE"
fi

iptables -D INPUT -p tcp --dport "$PORT" -j ACCEPT 2>/dev/null
