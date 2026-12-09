#!/usr/bin/env bash
export LANG=C.UTF-8
export LC_ALL=C.UTF-8

core::setup() {
    TABLE_WIDTH=$((WIDTH / 2))
    PROCESS_WIDTH=$((WIDTH / 2))
    SPARKLINE_WIDTH=$((WIDTH / 2))

    if [[ "$SECTIONS" == "all" ]]; then
        SECTIONS=$AVAILABLE_SECTIONS
    fi
}