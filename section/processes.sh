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

# =========================
# PROCESSES COLLECT TOTAL
# =========================
# OUTPUT:
#   total processes
#
# region PROCESSES_COLLECT_TOTAL

processes::collect::total() {
    ps -e --no-headers | wc -l
}

# endregion
# =========================
# PROCESSES COLLECT RUNNING
# =========================
# OUTPUT:
#   running processes
#
# region PROCESSES_COLLECT_RUNNING

processes::collect::running() {
    ps -eo state --no-headers | awk '$1 ~ /^R/ {c++} END {print c+0}'
}

# endregion
# =========================
# PROCESSES COLLECT TOP
# =========================
# OUTPUT:
#   lines: comm cpu mem
#
# region PROCESSES_COLLECT_TOP

processes::collect::top() {
    ps -eo comm,%cpu,%mem --sort=-%cpu --no-headers | head -n 10
}

# endregion
# =========================
# PROCESSES FORMAT
# =========================
# INPUT:
#   total
#   running
#   top list
#
# OUTPUT:
#   formatted UI string
#
# region PROCESSES_FORAMT

processes::format() {
    local total=$1
    local running=$2
    local top=$3

    local output=""

    output+=$(ui::title " [PROCESSES] " "$(ui::decoration dropdown)")$'\n'
    output+=$(ui::row "" "$(ui::decoration vertical)")$'\n'
    output+=$(ui::row "[$total]" "TOTAL" "$(ui::decoration vertical horizontal empty)")$'\n'
    output+=$(ui::row "[$running]" "RUNNING" "$(ui::decoration vertical horizontal empty)")$'\n'
    output+=$(ui::row "$(ui::table::header "*:left" "name" "6:right" "cpu" "8:right" "memory")" "PROCESSES" "$(ui::decoration up horizontal empty)")$'\n'

    while read -r name cpu mem; do
        [[ -z "$name" ]] && continue
        output+=$(ui::row "$(ui::table::row "*:left" "$name" "6:right" "$(printf "%3.0f%%" "$cpu")" "8:right" "$(printf "%3.0f%%" "$mem")")" "" "")$'\n'
    done <<< "$top"

    output+=$(ui::row "$(ui::table::footer)" "" "")$'\n'

    printf '%s' "$output"
}

# endregion
# =========================
# PROCESSES FORMAT
# =========================
#
# region PROCESSES_WIDGET

processes::widget() {
    local total
    local running
    local top

    { read -r total; } < <(processes::collect::total)
    { read -r running; } < <(processes::collect::running)
    top=$(processes::collect::top)

    processes::format \
        "$total" \
        "$running" \
        "$top"
}

# endregion