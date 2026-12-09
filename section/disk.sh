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
# DISK COLLECT USED
# =========================
# OUTPUT:
#   used
#
# region DISK_COLLECT_USED

disk::collect::used() {
    local used

    used=$(df -BG / | awk 'NR==2 {gsub(/G/, "", $3); print $3}')

    printf '%s\n' "${used:-0}"
}

# endregion
# =========================
# DISK COLLECT TOTAL
# =========================
# OUTPUT:
#   total
#
# region DISK_COLLECT_TOTAL

disk::collect::total() {
    local total

    if cache::valid "$DISK_TOTAL_CACHE_FILE" "$DISK_TOTAL_CACHE_TTL"; then
        mapfile -t disk_total_cache < "$DISK_TOTAL_CACHE_FILE"

        total="${disk_total_cache[1]}"

        printf '%s\n' "${total:-0}"
        return
    fi

    total=$(df -BG / | awk 'NR==2 {gsub(/G/, "", $2); print $2}')

    printf '%s\n' "${total:-0}" | cache::write "$DISK_TOTAL_CACHE_FILE"
    printf '%s\n' "${total:-0}"
}

# endregion
# =========================
# DISK COLLECT SPEED
# =========================
# OUTPUT:
#   read MB/s
#   write MB/s
#
# region DISK_COLLECT_SPEED

disk::collect::speed() {
    local read
    local write

    read=$(iostat -d 1 1 nvme0n1 2>/dev/null | awk '/nvme0n1/ {print $3}' | tr ',' '.')
    write=$(iostat -d 1 1 nvme0n1 2>/dev/null | awk '/nvme0n1/ {print $4}' | tr ',' '.')

    printf '%s\n%s\n' "${read:-0}" "${write:-0}"
}

# endregion
# =========================
# DISK FORMAT
# =========================
# INPUT:
#   usage
#   used
#   total
#   read
#   write
#
# OUTPUT:
#   formatted UI string
#
# region DISK_FORMAT

disk::format() {
    local usage=$1
    local used=$2
    local total=$3
    local read=$4
    local write=$5

    local output=""

    output+=$(ui::title " [DISK] " "$(ui::decoration dropdown)")$'\n'
    output+=$(ui::row "" "$(ui::decoration vertical)")$'\n'
    output+=$(ui::row "$(ui::process "$usage")" "USAGE" "$(ui::decoration vertical horizontal empty)")$'\n'
    output+=$(ui::row "$(printf "[%s]" "$(ui::convert::from::gb "$used")")" "USED" "$(ui::decoration vertical empty vertical horizontal horizontal empty)")$'\n'
    output+=$(ui::row "$(printf "[%s]" "$(ui::convert::from::gb "$total")")" "TOTAL" "$(ui::decoration vertical empty up horizontal empty)")$'\n'
    output+=$(ui::row "$(printf "[%s/s]" "$(ui::convert::from::mb "$read")")" "READ" "$(ui::decoration vertical horizontal horizontal empty)")$'\n'
    output+=$(ui::row "$(printf "[%s/s]" "$(ui::convert::from::mb "$write")")" "WRITE" "$(ui::decoration up horizontal empty)")$'\n'

    printf '%s' "$output"
}

# endregion
# =========================
# DISK WIDGET
# =========================
#
# region DISK_WIDGET

disk::widget() {
    local used
    local total
    local read
    local write

    local usage=0

    { read -r used; } < <(disk::collect::used)
    { read -r total; } < <(disk::collect::total)
    { read -r read; read -r write; } < <(disk::collect::speed)

    if (( total > 0 )); then
        usage=$(( 100 * used / total ))
    fi

    disk::format \
        "$usage" \
        "$used" \
        "$total" \
        "$read" \
        "$write"
}

# endregion