#!/usr/bin/env bash
export LANG=C.UTF-8
export LC_ALL=C.UTF-8

source "$SCRIPT_LOCATION/config.sh"

mkdir -p "$TMP_DIR"

cache::valid() {
    local file="$1"
    local ttl="$2"

    [[ -f "$file" ]] || return 1

    local timestamp
    read -r timestamp < "$file"

    [[ "$timestamp" =~ ^[0-9]+$ ]] || return 1

    local now
    printf -v now '%(%s)T' -1

    (( now - timestamp < ttl ))
}

cache::write() {
    local file="$1"
    
    {
        printf '%(%s)T\n' -1
        cat
    } > "$file"
}