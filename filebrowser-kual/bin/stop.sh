#!/bin/sh

EXT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
CFG="$EXT_DIR/bin/config.json"
PID_FILE="$EXT_DIR/bin/filebrowser.pid"

get_json_number() {
    key="$1"
    default="$2"
    val=$(grep "\"$key\"" "$CFG" 2>/dev/null | sed 's/.*: *\([0-9][0-9]*\).*/\1/' | head -n1)
    [ -n "$val" ] && echo "$val" || echo "$default"
}

get_ip_addr() {
    ip_addr=""
    if command -v ip >/dev/null 2>&1; then
        ip_addr=$(ip -4 addr show scope global 2>/dev/null | awk '/inet / {sub(/\/.*/, "", $2); print $2; exit}')
    fi
    if [ -z "$ip_addr" ] && command -v ifconfig >/dev/null 2>&1; then
        ip_addr=$(ifconfig 2>/dev/null | awk '/inet addr:/ {gsub("addr:", "", $2); if ($2 !~ /^127\./) {print $2; exit}} /inet / {if ($2 !~ /^127\./) {print $2; exit}}')
    fi
    if [ -z "$ip_addr" ]; then
        ip_addr=$(hostname -i 2>/dev/null | awk '{print $1}')
    fi
    [ -n "$ip_addr" ] && echo "$ip_addr" || echo "kindle-ip"
}

R=35
print_line() {
    /usr/sbin/eips 1 "$R" "$1"
    R=$((R + 1))
}

PORT=$(get_json_number "port" "8088")
IP_ADDR=$(get_ip_addr)

if [ ! -f "$PID_FILE" ]; then
    print_line "File Browser not running"
else
    PID=$(cat "$PID_FILE")
    if kill -0 "$PID" 2>/dev/null; then
        kill "$PID"
        print_line "File Browser stopped"
        print_line "PID : $PID"
    else
        print_line "Stale PID file cleaned"
    fi
    rm -f "$PID_FILE"
fi

iptables -D INPUT -p tcp --dport "$PORT" -j ACCEPT 2>/dev/null
print_line "URL : http://${IP_ADDR}:${PORT}"
