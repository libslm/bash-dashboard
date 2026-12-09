#!/usr/bin/env bash
export LANG=C.UTF-8
export LC_ALL=C.UTF-8

# =========================
# GLOBALS
# =========================
# region GLOBALS

SHOW_HELP="false"
SHOW_BANNER="true"
MIN_WIDTH=80
DEFAULT_SECTIONS="all"
DEFAULT_WIDTH=$MIN_WIDTH
DEFAULT_DIRECTION="left"
DEFAULT_SHOW_BANNER="true"
AVAILABLE_SECTIONS="system,cpu,gpu,memory,disk,processes,network"
AVAILABLE_DIRECTIONS="left,right"
AVAILABLE_BOOLEAN="true,false"

# endregion

# =========================
# LOCATION GLOBALS
# =========================
# region LOCATION_GLOBALS

SCRIPT_LOCATION="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
TMP_DIR="/tmp/sysmon"

# endregion

# endregion
# =========================
# UI GLOBALS
# =========================
# region UI_GLOBALS

SECTIONS=$DEFAULT_SECTIONS
DIRECTION=$DEFAULT_DIRECTION
WIDTH=$DEFAULT_WIDTH
TABLE_WIDTH=$((WIDTH / 2))
PROCESS_WIDTH=$((WIDTH / 2))
SPARKLINE_WIDTH=$((WIDTH / 2))
UI_SYMBOL_BOX_HORIZONTAL="─"
UI_SYMBOL_BOX_VERTICAL="│"
UI_SYMBOL_BOX_VERTICAL_LEFT="┤"
UI_SYMBOL_BOX_VERTICAL_RIGHT="├"
UI_SYMBOL_BOX_VERTICAL_HORIZONTAL="┼"
UI_SYMBOL_BOX_UP="╵"
UI_SYMBOL_BOX_UP_LEFT="┘"
UI_SYMBOL_BOX_UP_RIGHT="└"
UI_SYMBOL_BOX_UP_HORIZONTAL="┴"
UI_SYMBOL_BOX_DOWN="╷"
UI_SYMBOL_BOX_DOWN_LEFT="┐"
UI_SYMBOL_BOX_DOWN_RIGHT="┌"
UI_SYMBOL_BOX_DOWN_HORIZONTAL="┬"
UI_SYMBOL_BOX_LEFT="╴"
UI_SYMBOL_BOX_RIGHT="╶"
UI_SYMBOL_BAR_OFF="░"
UI_SYMBOL_BAR_ON="█"
UI_SYMBOL_PERCENT="▁▂▃▄▅▆▇█"
UI_SYMBOL_DROPDOWN="▼"

# endregion

# =========================
# SYSTEM GLOBALS
# =========================
# region SYSTEM_GLOBALS

SYSTEM_DISTRO_ARCH_KERNEL_CACHE_TTL=86400
SYSTEM_UPTIME_CACHE_TTL=60
SYSTEM_PACKAGES_CACHE_TTL=3600
SYSTEM_UPDATES_CACHE_TTL=1800
SYSTEM_DISTRO_ARCH_KERNEL_CACHE_FILE="$TMP_DIR/system.distro_arch_kernel.cache"
SYSTEM_UPTIME_CACHE_FILE="$TMP_DIR/system.uptime.cache"
SYSTEM_PACKAGES_CACHE_FILE="$TMP_DIR/system.packages.cache"
SYSTEM_UPDATES_CACHE_FILE="$TMP_DIR/system.updates.cache"

# endregion

# =========================
# CPU GLOBALS
# =========================
# region CPU_GLOBALS

CPU_MODEL_CACHE_TTL=86400
CPU_TEMPERATURE_CACHE_TTL=5
CPU_MODEL_CACHE_FILE="$TMP_DIR/cpu.model.cache"
CPU_TEMPERATURE_CACHE_FILE="$TMP_DIR/cpu.temperature.cache"
CPU_STATE_FILE="$TMP_DIR/cpu.state"

# endregion

# =========================
# GPU GLOBALS
# =========================
# region GPU_GLOBALS

NVIDIA_SMI_CACHE_TTL=2
NVIDIA_SMI_CACHE_FILE="$TMP_DIR/nvidia.smi.cache"

# endregion

# =========================
# MEMORY GLOBALS
# =========================
# region MEMORY_GLOBALS

MEMORY_TOTAL_CACHE_TTL=86400
MEMORY_TOTAL_CACHE_FILE="$TMP_DIR/memory.total.cache"

# endregion

# =========================
# DISK GLOBALS
# =========================
# region DISK_GLOBALS

DISK_TOTAL_CACHE_TTL=86400
DISK_TOTAL_CACHE_FILE="$TMP_DIR/disk.total.cache"

# endregion

# =========================
# NETWORK GLOBALS
# =========================
# region NETWORK_GLOBALS

IFACE="enp0s20f0u7"
NETWORK_WAN_CACHE_TTL=1800
NETWORK_WAN_CACHE_FILE="$TMP_DIR/network.wan.cache"
NETWORK_HISTORY_LENGTH=120
NETWORK_STATE_FILE="$TMP_DIR/network.state"
NETWORK_RX_STATE_FILE="$TMP_DIR/network.rx.history"
NETWORK_TX_STATE_FILE="$TMP_DIR/network.tx.history"

# endregion

# =========================
# CONFIGURATION
# =========================
source "$SCRIPT_LOCATION/config.sh"

# =========================
# CORE MODULES
# =========================
source "$SCRIPT_LOCATION/core/arguments.sh"
source "$SCRIPT_LOCATION/core/banner.sh"
source "$SCRIPT_LOCATION/core/cache.sh"
source "$SCRIPT_LOCATION/core/help.sh"
source "$SCRIPT_LOCATION/core/setup.sh"
source "$SCRIPT_LOCATION/core/state.sh"

# =========================
# SECTION MODULES
# =========================
source "$SCRIPT_LOCATION/section/system.sh"
source "$SCRIPT_LOCATION/section/cpu.sh"
source "$SCRIPT_LOCATION/section/gpu.sh"
source "$SCRIPT_LOCATION/section/memory.sh"
source "$SCRIPT_LOCATION/section/disk.sh"
source "$SCRIPT_LOCATION/section/processes.sh"
source "$SCRIPT_LOCATION/section/network.sh"

# =========================
# MAIN
# =========================
# region MAIN

main() {
    local section
    local output=""

    IFS=',' read -ra requested_sections <<< "$SECTIONS"

    for section in "${requested_sections[@]}"; do
        case "$section" in
            system)
                output+="$(system::widget)"$'\n\n'
            ;;

            cpu)
                output+="$(cpu::widget)"$'\n\n'
            ;;

            gpu)
                output+="$(gpu::widget)"$'\n\n'
            ;;

            memory)
                output+="$(memory::widget)"$'\n\n'
            ;;

            disk)
                output+="$(disk::widget)"$'\n\n'
            ;;

            processes)
                output+="$(processes::widget)"$'\n\n'
            ;;

            network)
                output+="$(network::widget)"$'\n\n'
            ;;

            all)
                output+="$(system::widget)"$'\n\n'
                output+="$(cpu::widget)"$'\n\n'
                output+="$(gpu::widget)"$'\n\n'
                output+="$(memory::widget)"$'\n\n'
                output+="$(disk::widget)"$'\n\n'
                output+="$(processes::widget)"$'\n\n'
                output+="$(network::widget)"$'\n\n'
            ;;
        esac
    done

    printf '%s' "$output"
}

core::arguments "$@"
core::setup
core::banner
core::help
main

# endregion