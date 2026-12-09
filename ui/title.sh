#!/usr/bin/env bash
export LANG=C.UTF-8
export LC_ALL=C.UTF-8

source "$SCRIPT_LOCATION/config.sh"

ui::title() {
    local label="$1"
    local decoration="$2"
    local padding=$((WIDTH - ${#decoration} - ${#label}))
    ((padding < 1)) && padding=1

    printf -v line '%*s' "$padding" ''

    if [[ "$DIRECTION" == "left" ]]; then
        line=${line// /$UI_SYMBOL_BOX_LEFT}
        printf '%s%s%s\n' "$decoration" "$label" "$line"
    else
        line=${line// /$UI_SYMBOL_BOX_RIGHT}
        printf '%s%s%s\n' "$line" "$label" "$decoration"
    fi
}