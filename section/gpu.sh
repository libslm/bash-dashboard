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
# GPU COLLECT NVIDIA-SMI
# =========================
# OUTPUT:
#   model
#   driver
#   temperature
#   usage
#   vram_used
#   vram_total
#
# region GPU_COLLECT_NVIDIA-SMI

gpu::collect::nvidia_smi() {
    local model
    local driver
    local temperature
    local usage
    local used 
    local total

    if cache::valid "$NVIDIA_SMI_CACHE_FILE" "$NVIDIA_SMI_CACHE_TTL"; then
        mapfile -t gpu_nvidia_smi_cache < "$NVIDIA_SMI_CACHE_FILE"

        model="${gpu_nvidia_smi_cache[1]:-UNKNOWN}"
        driver="${gpu_nvidia_smi_cache[2]:-UNKNOWN}"
        temperature="${gpu_nvidia_smi_cache[3]:-0}"
        usage="${gpu_nvidia_smi_cache[4]:-0}"
        used="${gpu_nvidia_smi_cache[5]:-0}"
        total="${gpu_nvidia_smi_cache[6]:-0}"

        printf '%s\n%s\n' "$model" "$driver" "$temperature" "$usage" "$used" "$total"
        return
    fi

    nvidia="$(nvidia-smi --query-gpu=name,driver_version,temperature.gpu,utilization.gpu,memory.used,memory.total --format=csv,noheader,nounits 2>/dev/null)"
    IFS=',' read -r model driver temperature usage used total <<< "$nvidia"

    printf '%s\n%s\n' "$model" "$driver" "$temperature" "$usage" "$used" "$total" | cache::write "$NVIDIA_SMI_CACHE_FILE"
    printf '%s\n%s\n' "$model" "$driver" "$temperature" "$usage" "$used" "$total"
}

# endregion
# =========================
# GPU FORMAT
# =========================
# INPUT:
#   model
#   driver
#   usage
#   vram_usage
#   vram_used
#   vram_total
#   temperature
#
# OUTPUT:
#   formatted UI string
#
# region GPU_FORMAT

gpu::format() {
    local model=$1
    local driver=$2
    local usage=$3
    local vram_usage=$4
    local vram_used=$5
    local vram_total=$6
    local temperature=$7

    local output=""

    output+=$(ui::title " [GPU] " "$(ui::decoration dropdown)")$'\n'
    output+=$(ui::row "" "$(ui::decoration vertical)")$'\n'
    output+=$(ui::row "[$model]" "MODEL" "$(ui::decoration vertical horizontal horizontal empty)")$'\n'
    output+=$(ui::row "[$driver]" "DRIVER" "$(ui::decoration vertical horizontal empty)")$'\n'
    output+=$(ui::row "$(ui::process "$usage")" "USAGE" "$(ui::decoration vertical horizontal horizontal empty)")$'\n'
    output+=$(ui::row "$(ui::process "$vram_usage")" "VRAM" "$(ui::decoration vertical horizontal horizontal horizontal empty)")$'\n'
    output+=$(ui::row "$(printf "[%s]" "$(ui::convert::from::mb "$vram_used")")" "USED" "$(ui::decoration vertical empty empty empty vertical horizontal horizontal empty)")$'\n'
    output+=$(ui::row "$(printf "[%s]" "$(ui::convert::from::mb "$vram_total")")" "TOTAL" "$(ui::decoration vertical empty empty empty up horizontal empty)")$'\n'
    output+=$(ui::row "$(printf "[%3d°C]" "$temperature")" "TEMPERATURE" "$(ui::decoration up horizontal empty)")$'\n'

    printf '%s' "$output"
}

# endregion
# =========================
# GPU COLLECT NVIDIA-SMI
# =========================
#
# region gpu::widget

gpu::widget() {
    local model
    local driver
    local usage
    local vram_used
    local vram_total
    local temperature

    local vram_usage=0

    { read -r model; read -r driver; read -r temperature; read -r usage; read -r vram_used; read -r vram_total; } < <(gpu::collect::nvidia_smi)

    if [[ "$vram_total" -gt 0 ]]; then
        vram_usage=$((100 * vram_used / vram_total))
    fi

    gpu::format \
        "$model" \
        "$driver" \
        "$usage" \
        "$vram_usage" \
        "$vram_used" \
        "$vram_total" \
        "$temperature"
}

# endregion
