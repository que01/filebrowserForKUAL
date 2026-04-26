#!/bin/sh

EXT_DIR=/mnt/us/extensions/filebrowser
CFG="$EXT_DIR/bin/config.json"
PID_FILE="$EXT_DIR/bin/filebrowser.pid"

R=35
print_line() {
    /usr/sbin/eips 1 "$R" "$1"
    R=$((R + 1))
}

get_json_string() {
    key="$1"
    default="$2"
    val=$(grep "\"$key\"" "$CFG" 2>/dev/null | sed 's/.*: *"\(.*\)".*/\1/' | head -n1)
    [ -n "$val" ] && echo "$val" || echo "$default"
}

get_json_number() {
    key="$1"
    default="$2"
    val=$(grep "\"$key\"" "$CFG" 2>/dev/null | sed 's/.*: *\([0-9][0-9]*\).*/\1/' | head -n1)
    [ -n "$val" ] && echo "$val" || echo "$default"
}

get_json_bool() {
    key="$1"
    default="$2"
    val=$(grep "\"$key\"" "$CFG" 2>/dev/null | sed 's/.*: *\(true\|false\).*/\1/' | head -n1)
    [ -n "$val" ] && echo "$val" || echo "$default"
}

print_line "=============================="
print_line " File Browser Status"
print_line "=============================="

if [ -f "$PID_FILE" ]; then
    PID=$(cat "$PID_FILE")
    if kill -0 "$PID" 2>/dev/null; then
        print_line "Status : Running"
        print_line "PID    : $PID"
    else
        print_line "Status : Not running (stale PID)"
    fi
else
    print_line "Status : Not running"
fi

print_line "------------------------------"
print_line "Address : $(get_json_string address 0.0.0.0)"
print_line "Port    : $(get_json_number port 8088)"
print_line "Root    : $(get_json_string root /mnt/us)"
print_line "NoAuth  : $(get_json_bool noauth true)"
print_line "DB      : $(get_json_string database /mnt/us/extensions/filebrowser/bin/filebrowser.db)"
print_line "URL     : http://$(hostname -i 2>/dev/null | awk '{print $1}'):$(get_json_number port 8088)"
