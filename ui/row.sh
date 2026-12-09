#!/usr/bin/env bash
export LANG=C.UTF-8
export LC_ALL=C.UTF-8

source "$SCRIPT_LOCATION/config.sh"

ui::row() {
    local value="$1"
    local label="$2"
    local decoration="$3"
    local padding=$((WIDTH - ${#value} - ${#label} - ${#decoration}))
    ((padding < 1)) && padding=1

    if [[ "$DIRECTION" == "left" ]]; then
        printf "%s%s%*s%s\n" "$decoration" "$label" "$padding" "" "$value"
    else
        printf "%s%*s%s%s\n" "$value" "$padding" "" "$label" "$decoration"
    fi
}