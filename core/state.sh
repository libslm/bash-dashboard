#!/usr/bin/env bash
export LANG=C.UTF-8
export LC_ALL=C.UTF-8

source "$SCRIPT_LOCATION/config.sh"

mkdir -p "$TMP_DIR"
touch \
    "$CPU_STATE_FILE" \
    "$NETWORK_STATE_FILE" \
    "$NETWORK_RX_STATE_FILE" \
    "$NETWORK_TX_STATE_FILE"

state::write() {
    local file="$1"
    local temporary="${file}.tmp"

    cat > "$temporary" &&
        mv -f "$temporary" "$file"
}