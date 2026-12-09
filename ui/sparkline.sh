#!/usr/bin/env bash
export LANG=C.UTF-8
export LC_ALL=C.UTF-8

source "$SCRIPT_LOCATION/config.sh"

# =========================
# SPARKLINE
# =========================
# Generate sparkline graph from dataset

ui::sparkline() {
    local -a data=("$@")
    local value="${data[-1]}"
    unset 'data[-1]'
    local bar_brackets_width=2
    local value_brackets_width=2
    local value_width=8
    local width=$((SPARKLINE_WIDTH - bar_brackets_width - value_width - value_brackets_width))
    local length=${#data[@]}
    local bars=$UI_SYMBOL_PROCENT

    ((length == 0)) && length=1

    # Only use the newest values that fit in the graph
    if (( length > width )); then
        data=("${data[@]: -width}")
        length=$width
    fi

    local max="${data[0]}"
    local min="${data[0]}"
    local x

    for x in "${data[@]:1}"; do
        ((x > max)) && max=$x
        ((x < min)) && min=$x
    done

    local range=$((max - min))
    ((range == 0)) && range=1

    local out=""
    local i

    for ((i = 0; i < width; i++)); do
        local idx=$((i * (length - 1) / (width - 1)))
        local v=${data[$idx]}

        local level=$(((v - min) * 7 / range))
        out+="${bars:level:1}"
    done

    printf "[%s][%${value_width}s]" "$out" "$value"
}