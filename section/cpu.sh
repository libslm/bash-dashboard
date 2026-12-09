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
# CPU COLLECT MODEL
# =========================
# OUTPUT:
#   model string
#
# region CPU_COLLECT_MODEL

cpu::collect::model() {
    local model

    if cache::valid "$CPU_MODEL_CACHE_FILE" "$CPU_MODEL_CACHE_TTL"; then
        mapfile -t cpu_information_cache < "$CPU_MODEL_CACHE_FILE"

        model="${cpu_information_cache[1]:-0}"

        printf '%s\n' "$model"
        return
    fi

    model=$(awk -F': ' '/model name/ {print $2; exit}' /proc/cpuinfo)

    printf '%s\n' "$model" | cache::write "$CPU_MODEL_CACHE_FILE"
    printf '%s\n' "$model"
}

# endregion
# =========================
# CPU COLLECT TEMPERATURE
# =========================
# OUTPUT:
#   temperature (°C)
#
# region CPU_COLLECT_TEMPERATURE

cpu::collect::temperature() {
    local temperature=0

    if cache::valid "$CPU_TEMPERATURE_CACHE_FILE" "$CPU_TEMPERATURE_CACHE_TTL"; then
        mapfile -t cpu_temperature_cache < "$CPU_TEMPERATURE_CACHE_FILE"

        temperature="${cpu_temperature_cache[1]:-0}"

        printf '%s\n' "$temperature"
        return
    fi

    temperature=$(
        sensors 2>/dev/null |
        awk '
            /Tctl:/ {gsub(/[+°C]/,"",$2); print int($2); exit}
            /Package id 0:/ {gsub(/[+°C]/,"",$4); print int($4); exit}
        '
    )

    if ! [[ "$temperature" =~ ^[0-9]+$ ]]; then
        for sensor in /sys/class/hwmon/hwmon*/temp1_input; do
            [[ -r "$sensor" ]] || continue
            temperature=$(( $(<"$sensor") / 1000 ))
            break
        done
    fi

    printf '%s\n' "$temperature" | cache::write "$CPU_TEMPERATURE_CACHE_FILE"
    printf '%s\n' "$temperature"
}

# endregion
# =========================
# CPU COLLECT STATS
# =========================
# OUTPUT:
#   cpu 123456 98765
#   cpu0 34567 23456
#   cpu1 45678 34567
#   ...
#
# region CPU_COLLECT_STATS

cpu::collect::stats() {
    awk '/^cpu([0-9]+)? / {
        user = $2
        nice = $3
        sys = $4
        idle = $5
        iowait = $6
        irq = $7
        softirq = $8
        steal = $9

        total = user + nice + sys + idle + iowait + irq + softirq + steal
        idle_total = idle + iowait

        print $1, total, idle_total
    }' /proc/stat
}

# endregion
# =========================
# CPU COLLECT FREQUENCIES
# =========================
# OUTPUT:
#   cpu0 4200
#   cpu1 4100
#   cpu2 3900
#   cpu3 4200
#   ...
#
# region CPU_COLLECT_FREQUENCIES

cpu::collect::frequencies() {
    local frequency_file
    local cpu_id
    local frequency

    for frequency_file in /sys/devices/system/cpu/cpu*/cpufreq/scaling_cur_freq; do
        [[ -r "$frequency_file" ]] || continue

        cpu_id=${frequency_file#/sys/devices/system/cpu/cpu}
        cpu_id=${cpu_id%%/*}

        frequency=$(( $(<"$frequency_file") / 1000 ))

        printf 'cpu%s %s\n' "$cpu_id" "$frequency"
    done
}

# endregion
# =========================
# CPU CALCULATE USAGE
# =========================
# OUTPUT:
#
# region CPU_CALCULATE_USAGE

cpu::calculate::usage() {
    local current_stats="$1"
    local previous_stats=""
    local cpu total idle

    local total_diff
    local idle_diff
    local percentage

    local -A previous_total_time
    local -A previous_idle_time

    # Load previous state
    if [[ -f "$CPU_STATE_FILE" ]]; then
        while read -r cpu total idle; do
            [[ -z "$cpu" ]] && continue

            previous_total_time["$cpu"]=$total
            previous_idle_time["$cpu"]=$idle
        done < "$CPU_STATE_FILE"
    fi

    # Calculate CPU usage
    while read -r cpu total idle; do
        [[ -z "$cpu" ]] && continue

        percentage=0

        if [[ -n "${previous_total_time[$cpu]+set}" ]]; then
            total_diff=$(( total - previous_total_time[$cpu] ))
            idle_diff=$(( idle - previous_idle_time[$cpu] ))

            if (( total_diff > 0 && idle_diff >= 0 )); then
                percentage=$(( 100 * (total_diff - idle_diff) / total_diff ))
            fi
        fi

        printf '%s %s\n' "$cpu" "$percentage"

        previous_stats+="$cpu $total $idle"$'\n'
    done <<< "$current_stats"

    # Update state
    printf '%s' "$previous_stats" > "$CPU_STATE_FILE"
}

# endregion
# =========================
# CPU FORMAT
# =========================
# INPUT:
#   model
#   temperature
#   usage
#   cores
#
# OUTPUT:
#   formatted UI string
#
# region CPU_FORMAT

cpu::format() {
    local model=$1
    local temperature=$2
    local usage=$3
    local cores=$4

    local output=""

    output+=$(ui::title " [CPU] " "$(ui::decoration dropdown)")$'\n'
    output+=$(ui::row "" "$(ui::decoration vertical)")$'\n'
    output+=$(ui::row "[$model]" "MODEL" "$(ui::decoration vertical horizontal empty)")$'\n'
    output+=$(ui::row "$(ui::process "$usage")" "USAGE" "$(ui::decoration vertical horizontal empty)")$'\n'
    output+=$(ui::row "$(printf "[%3d°C]" "$temperature")" "TEMPERATURE" "$(ui::decoration vertical horizontal empty)")$'\n'
    output+=$(ui::row "$(ui::table::header "*:left" "name" "7:right" "usage" "11:right" "frequency")" "CORES" "$(ui::decoration up horizontal empty)")$'\n'

    while read -r cpu usage freq; do
        [[ -z "$cpu" ]] && continue

        local id=${cpu#cpu}

        output+=$(ui::row "$(ui::table::row "*:left" "core $id" "7:right" "$(printf "%4d%%" "$usage")" "11:right" "$(printf "%6dMHz" "$freq")")" "" "")$'\n'
    done <<< "$cores"

    output+=$(ui::row "$(ui::table::footer)" "" "")$'\n'

    printf '%s' "$output"
}

# endregion
# =========================
# CPU WIDGET
# =========================
#
# region CPU_WIDGET

cpu::widget() {
    local model
    local temperature
    local stats
    local frequencies
    local usage
    local cores=""

    local cpu
    local percentage
    local frequency

    local -A cpu_usage
    local -A cpu_frequencies

    # Collect
    model=$(cpu::collect::model)
    temperature=$(cpu::collect::temperature)
    stats=$(cpu::collect::stats)
    frequencies=$(cpu::collect::frequencies)

    # Calculate
    usage=$(cpu::calculate::usage "$stats")

    # Index CPU usage
    while read -r cpu percentage; do
        [[ -z "$cpu" ]] && continue
        cpu_usage["$cpu"]=$percentage
    done <<< "$usage"

    # Index CPU frequencies
    while read -r cpu frequency; do
        [[ -z "$cpu" ]] && continue
        cpu_frequencies["$cpu"]=$frequency
    done <<< "$frequencies"

    # Combine core information
    for ((i = 0; i < ${#cpu_usage[@]}; i++)); do
        cpu="cpu$i"
        [[ -z "${cpu_usage[$cpu]+set}" ]] && continue
        cores+="$cpu ${cpu_usage[$cpu]} ${cpu_frequencies[$cpu]:-0}"$'\n'
    done

    cpu::format \
        "$model" \
        "$temperature" \
        "${cpu_usage[cpu]:-0}" \
        "$cores"
}

# endregion