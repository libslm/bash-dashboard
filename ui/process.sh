#!/usr/bin/env bash
export LANG=C.UTF-8
export LC_ALL=C.UTF-8

source "$SCRIPT_LOCATION/config.sh"

ui::process() {
    local usage="$1"
    local bar_brackets_width=2
    local value_brackets_width=2
    local value_width=4
    local width=$((PROCESS_WIDTH - bar_brackets_width - value_width - value_brackets_width))
    local filled=$((usage * width / 100))

    local output=""
    local index

    for ((index=0; index<width; index++)); do
        (( index < filled )) && output+="$UI_SYMBOL_BAR_ON" || output+="$UI_SYMBOL_BAR_OFF"
    done

    printf "[%s][%3d%%]" "$output" "$usage"
}