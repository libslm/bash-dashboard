#!/usr/bin/env bash
export LANG=C.UTF-8
export LC_ALL=C.UTF-8

source "$SCRIPT_LOCATION/config.sh"

source "$SCRIPT_LOCATION/core/cache.sh"
source "$SCRIPT_LOCATION/core/state.sh"

source "$SCRIPT_LOCATION/ui/title.sh"
source "$SCRIPT_LOCATION/ui/row.sh"
source "$SCRIPT_LOCATION/ui/decoration.sh"
source "$SCRIPT_LOCATION/ui/process.sh"
source "$SCRIPT_LOCATION/ui/table.sh"
source "$SCRIPT_LOCATION/ui/convert.sh"

# =========================
# MEMORY COLLECT USED
# =========================
# OUTPUT:
#   used
#
# region MEMORY_COLLECT_USED

memory::collect::used() {
    local used

    used=$(free -m | awk '/Mem:/ {print $3}')

    printf '%s\n' "${used:-0}"
}

# endregion
# =========================
# MEMORY COLLECT TOTAL
# =========================
# OUTPUT:
#   total
#
# region MEMORY_COLLECT_TOTAL

memory::collect::total() {
    local total

    if cache::valid "$MEMORY_TOTAL_CACHE_FILE" "$MEMORY_TOTAL_CACHE_TTL"; then
        mapfile -t memory_total_cache < "$MEMORY_TOTAL_CACHE_FILE"

        total="${memory_total_cache[1]}"

        printf '%s\n' "${total:-0}"
        return
    fi

    total=$(free -m | awk '/Mem:/ {print $2}')

    printf '%s\n' "${total:-0}" | cache::write "$MEMORY_TOTAL_CACHE_FILE"
    printf '%s\n' "${total:-0}"
}

# endregion
# =========================
# MEMORY FORMAT
# =========================
# INPUT:
#   usage
#   used
#   total
#
# OUTPUT:
#   formatted UI string
#
# region MEMORY_FORMAT

memory::format() {
    local usage=$1
    local used=$2
    local total=$3

    local output=""

    output+=$(ui::title " [MEMORY] " "$(ui::decoration dropdown)")$'\n'
    output+=$(ui::row "" "$(ui::decoration vertical)")$'\n'
    output+=$(ui::row "$(ui::process "$usage")" "USAGE" "$(ui::decoration up horizontal empty)")$'\n'
    output+=$(ui::row "$(printf "[%s]" "$(ui::convert::from::mb "$used")")" "USED" "$(ui::decoration empty empty vertical horizontal horizontal empty)")$'\n'
    output+=$(ui::row "$(printf "[%s]" "$(ui::convert::from::mb "$total")")" "TOTAL" "$(ui::decoration empty empty up horizontal empty)")$'\n'

    printf '%s' "$output"
}

# endregion
# =========================
# MEMORY WIDGET
# =========================
#
# region MEMORY_WIDGET

memory::widget() {
    local used
    local total

    local usage=0

    { read -r used; } < <(memory::collect::used)
    { read -r total; } < <(memory::collect::total)

    if (( total > 0 )); then
        usage=$(( 100 * used / total ))
    fi

    memory::format \
        "$usage" \
        "$used" \
        "$total"
}

# endregion