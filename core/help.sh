#!/usr/bin/env bash
export LANG=C.UTF-8
export LC_ALL=C.UTF-8

source "$SCRIPT_LOCATION/config.sh"
source "$SCRIPT_LOCATION/ui/title.sh"

core::help() {
    [[ "$SHOW_HELP" != "true" ]] && return 0

    local command=$(basename "$0")
    IFS=',' read -ra sections <<< "$AVAILABLE_SECTIONS"

    ui::title "" ""

    printf 'NAME:\n'
    printf '\t%s\n\n' 'libslm-bash-dashboard - Life is boring so let'\''s make | Bash Dashboard'

    printf 'SYNOPSIS:\n'
    printf '\t%s\n\n' "$command [section,...] [options]"

    printf 'SECTIONS:\n'
    printf '\t%s\n' "${sections[@]}"

    printf '\nOPTIONS:\n'
    printf '\t%s\n' \
        "-d, --direction <left|right>  Output direction" \
        "-w, --width <width>           Output width (minimum $MIN_WIDTH)" \
        "-b, --banner <true|false>     Show banner in output" \
        "-h, --help                    Show this help"

    printf '\nEXAMPLES:\n'
    printf '\t%s\n' \
        "$command" \
        "$command cpu" \
        "$command network --direction right" \
        "$command cpu,gpu,disk --width 120"

    exit 0
}
