#!/usr/bin/env bash
export LANG=C.UTF-8
export LC_ALL=C.UTF-8

source "$SCRIPT_LOCATION/config.sh"

ui::convert::from::kb() {
    local kb=$1
    local kb_int=${kb%.*}

    if (( kb_int >= 1073741824 )); then
        awk "BEGIN { printf \"%6.1fTB\", $kb / 1073741824 }"
    elif (( kb_int >= 1048576 )); then
        awk "BEGIN { printf \"%6.1fGB\", $kb / 1048576 }"
    elif (( kb_int >= 1024 )); then
        awk "BEGIN { printf \"%6.1fMB\", $kb / 1024 }"
    else
        awk "BEGIN { printf \"%6.1fKB\", $kb }"
    fi
}

ui::convert::from::mb() {
    local mb=$1
    local mb_int=${mb%.*}

    if (( mb_int >= 1048576 )); then
        awk "BEGIN { printf \"%6.1fTB\", $mb / 1048576 }"
    elif (( mb_int >= 1024 )); then
        awk "BEGIN { printf \"%6.1fGB\", $mb / 1024 }"
    else
        awk "BEGIN { printf \"%6.1fMB\", $mb }"
    fi
}

ui::convert::from::gb() {
    local gb=$1
    local gb_int=${gb%.*}

    if (( gb_int >= 1024 )); then
        awk "BEGIN { printf \"%6.1fTB\", $gb / 1024 }"
    else
        awk "BEGIN { printf \"%6.1fGB\", $gb }"
    fi
}