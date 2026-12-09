#!/usr/bin/env bash
export LANG=C.UTF-8
export LC_ALL=C.UTF-8

source "$SCRIPT_LOCATION/config.sh"

# =========================
# CORE ARGUMENTS
# =========================
# region CORE_ARGUMENTS

core::arguments() {
    while [[ $# -gt 0 ]]; do
        case "$1" in
            -d|--direction)
                [[ -n "${2:-}" ]] || {
                    printf 'dashboard: missing value for --direction\n' >&2
                    return 1
                }

                core::arguments::direction "$2" || return
                shift 2
            ;;

            -w|--width)
                [[ -n "${2:-}" ]] || {
                    printf 'dashboard: missing value for --width\n' >&2
                    return 1
                }

                core::arguments::width "$2" || return
                shift 2
            ;;

            -b|--banner)
                [[ -n "${2:-}" ]] || {
                    printf 'dashboard: missing value for --direction\n' >&2
                    return 1
                }

                core::arguments::banner "$2" || return
                shift 2
            ;;

            -h|--help)
                core::arguments::help
                shift
            ;;

            -*)
                printf 'dashboard: unknown option: %s\n' "$1" >&2
                return 1
            ;;

            *)
                core::arguments::sections "$1" || return
                shift
            ;;
        esac
    done
}

# endregion

# =========================
# CORE ARGUMENTS HELP
# =========================
# region CORE_ARGUMENTS_HELP

core::arguments::help() {
    SHOW_HELP="true"
}

# endregion

# =========================
# CORE ARGUMENTS DIRECTION
# =========================
# region CORE_ARGUMENTS_DIRECTION

core::arguments::direction() {
    local direction="$1"

    if [[ ",$AVAILABLE_DIRECTIONS," != *",$direction,"* ]]; then
        printf 'dashboard: invalid direction: %s\n' "$direction" >&2
        return 1
    fi

    DIRECTION="$direction"
}

# endregion

# =========================
# CORE ARGUMENTS WIDTH
# =========================
# region CORE_ARGUMENTS_WIDTH

core::arguments::width() {
    local width="$1"

    if ! [[ "$width" =~ ^[0-9]+$ ]]; then
        printf 'dashboard: invalid width: %s\n' "$width" >&2
        return 1
    fi

    if ((width < MIN_WIDTH)); then
        printf 'dashboard: minimum width is %d\n' "$MIN_WIDTH" >&2
        return 1
    fi

    WIDTH="$width"
}

# endregion

# =========================
# CORE ARGUMENTS SECTIONS
# =========================
# region CORE_ARGUMENTS_SECTIONS

core::arguments::sections() {
    local sections="$1"
    local section

    IFS=',' read -ra requested_sections <<< "$sections"

    for section in "${requested_sections[@]}"; do
        if [[ ",$AVAILABLE_SECTIONS," != *",$section,"* ]]; then
            printf 'dashboard: invalid section: %s\n' "$section" >&2
            return 1
        fi
    done

    SECTIONS="$sections"
}

# endregion

# =========================
# CORE ARGUMENTS SECTIONS
# =========================
# region CORE_ARGUMENTS_SECTIONS

core::arguments::banner() {
    local boolean="$1"

    if [[ ",$AVAILABLE_BOOLEAN," != *",$boolean,"* ]]; then
        printf 'dashboard: invalid banner option: %s\n' "$boolean" >&2
        return 1
    fi

    SHOW_BANNER="$boolean"
}

# endregion