#!/bin/sh

EXT_DIR=/mnt/us/extensions/filebrowser
CFG="$EXT_DIR/bin/config.json"
CFG_DEFAULT="$EXT_DIR/bin/config.default.json"
PID_FILE="$EXT_DIR/bin/filebrowser.pid"
LOG_DIR="$EXT_DIR/bin/logs"
LOG_FILE="$LOG_DIR/filebrowser.log"
BIN_HF="$EXT_DIR/bin/filebrowser-kindle-hf"
BIN_SF="$EXT_DIR/bin/filebrowser-kindle-sf"

if [ ! -f "$CFG" ] && [ -f "$CFG_DEFAULT" ]; then
    cp "$CFG_DEFAULT" "$CFG"
fi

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

if [ -e /lib/ld-linux-armhf.so.3 ]; then
    BIN="$BIN_HF"
else
    BIN="$BIN_SF"
fi

if [ ! -x "$BIN" ]; then
    /usr/sbin/eips 1 35 "filebrowser binary not found"
    exit 1
fi

mkdir -p "$LOG_DIR"
: > "$LOG_FILE"

if [ -f "$PID_FILE" ] && kill -0 "$(cat "$PID_FILE")" 2>/dev/null; then
    /usr/sbin/eips 1 35 "File Browser already running"
    exit 0
fi

ADDR=$(get_json_string "address" "0.0.0.0")
PORT=$(get_json_number "port" "8088")
ROOT=$(get_json_string "root" "/mnt/us")
DB=$(get_json_string "database" "/mnt/us/extensions/filebrowser/bin/filebrowser.db")
NOAUTH=$(get_json_bool "noauth" "true")
USER=$(get_json_string "username" "admin")
PASS_HASH=$(get_json_string "password_hash" "")

iptables -I INPUT -p tcp --dport "$PORT" -j ACCEPT 2>/dev/null

if [ "$NOAUTH" = "true" ]; then
    "$BIN" -a "$ADDR" -p "$PORT" -r "$ROOT" -d "$DB" -l "$LOG_FILE" --noauth >>"$LOG_FILE" 2>&1 &
else
    if [ -n "$PASS_HASH" ]; then
        "$BIN" -a "$ADDR" -p "$PORT" -r "$ROOT" -d "$DB" -l "$LOG_FILE" --username "$USER" --password "$PASS_HASH" >>"$LOG_FILE" 2>&1 &
    else
        "$BIN" -a "$ADDR" -p "$PORT" -r "$ROOT" -d "$DB" -l "$LOG_FILE" --username "$USER" >>"$LOG_FILE" 2>&1 &
    fi
fi

echo $! > "$PID_FILE"
IP_ADDR=$(get_ip_addr)
URL="http://${IP_ADDR}:${PORT}"
print_line "File Browser started"
print_line "PID : $!"
print_line "URL : $URL"
if [ "$NOAUTH" = "true" ]; then
    print_line "Auth: disabled (noauth=true)"
else
    print_line "User: $USER"
fi
