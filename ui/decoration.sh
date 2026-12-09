#!/usr/bin/env bash
export LANG=C.UTF-8
export LC_ALL=C.UTF-8

source "$SCRIPT_LOCATION/config.sh"

# =========================
# UI DECORATION
# =========================
# Generate a UI decoration string from a sequence of layout points.
#
# INPUT:
#   decoration elements
#
# EXAMPLE:
#   ui::decoration up vertical down horizontal empty -> └┼┬─ / ─┬┼┘
#
# ELEMENTS:
#   horizontal  = ─
#   empty       = (space)
#   dropdown    = ▼
#
#   up:
#     non empty on left/right  = ┴
#     non empty on left        = ┘
#     non empty on right       = └
#     no non empty             = ╵
#
#   vertical:
#     non empty on left/right  = ┼
#     non empty on left        = ┤
#     non empty on right       = ├
#     no non empty             = │
#
#   down:
#     non empty on left/right  = ┬
#     non empty on left        = ┐
#     non empty on right       = ┌
#     no non empty             = ╷
#
# NOTE:
#   When DIRECTION is "right", the input sequence is reversed
#   before generating the decoration string.
#
# OUTPUT:
#   decoration string
ui::decoration() {
    local -a points=("$@")
    local output=""
    local count=${#points[@]}
    local i

    if [[ "$DIRECTION" == "right" ]]; then
        local -a reversed=()

        for ((i = ${#points[@]} - 1; i >= 0; i--)); do
            reversed+=("${points[$i]}")
        done

        points=("${reversed[@]}")
    fi

    for ((i = 0; i < count; i++)); do
        local previous=""
        local current="${points[$i]}"
        local next=""
        local contain_left=0
        local contain_right=0

        if (( i > 0 )); then
            previous="${points[$((i - 1))]}"
        fi

        if (( i + 1 < count )); then
            next="${points[$((i + 1))]}"
        fi

        if [[ -n "$previous" && "$previous" != "empty" ]]; then
            contain_left=1
        fi

        if [[ -n "$next" && "$next" != "empty" ]]; then
            contain_right=1
        fi

        case "$current" in
            horizontal)
                output+="$UI_SYMBOL_BOX_HORIZONTAL"
            ;;

            empty)
                output+=" "
            ;;

            dropdown)
                output+="$UI_SYMBOL_DROPDOWN"
            ;;

            down)
                if (( contain_right && contain_left )); then
                    output+="$UI_SYMBOL_BOX_DOWN_HORIZONTAL"
                elif (( contain_left )); then
                    output+="$UI_SYMBOL_BOX_DOWN_LEFT"
                elif (( contain_right )); then
                    output+="$UI_SYMBOL_BOX_DOWN_RIGHT"
                else
                    output+="$UI_SYMBOL_BOX_DOWN"
                fi
            ;;

            vertical)
                if (( contain_right && contain_left )); then
                    output+="$UI_SYMBOL_BOX_VERTICAL_HORIZONTAL"
                elif (( contain_left )); then
                    output+="$UI_SYMBOL_BOX_VERTICAL_LEFT"
                elif (( contain_right )); then
                    output+="$UI_SYMBOL_BOX_VERTICAL_RIGHT"
                else
                    output+="$UI_SYMBOL_BOX_VERTICAL"
                fi
            ;;

            up)
                if (( contain_right && contain_left )); then
                    output+="$UI_SYMBOL_BOX_UP_HORIZONTAL"
                elif (( contain_left )); then
                    output+="$UI_SYMBOL_BOX_UP_LEFT"
                elif (( contain_right )); then
                    output+="$UI_SYMBOL_BOX_UP_RIGHT"
                else
                    output+="$UI_SYMBOL_BOX_UP"
                fi
            ;;

            *)
                printf 'ui::decoration: unknown point: %s\n' "$current" >&2
                return 1
            ;;
        esac
    done

    printf '%s' "$output"
}