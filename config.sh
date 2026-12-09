#!/usr/bin/env bash
export LANG=C.UTF-8
export LC_ALL=C.UTF-8

# =========================
# DEFAULTS
# =========================
# region DEFAULTS

DEFAULT_SECTIONS="all"
DEFAULT_WIDTH=80
DEFAULT_DIRECTION="left"
DEFAULT_SHOW_BANNER="true"

# endregion

# =========================
# ARGUMENT SETTINGS
# =========================
# region ARGUMENT_SETTINGS

AVAILABLE_SECTIONS="system,cpu,gpu,memory,disk,processes,network"
AVAILABLE_DIRECTIONS="left,right"
AVAILABLE_BOOLEAN="true,false"

MIN_WIDTH=80

# endregion

# =========================
# FOLDER LOCATION
# =========================
# region FOLDER_LOCATIONS

TMP_DIR="/tmp/sysmon"

# endregion

# =========================
# SYSTEM CONFIGURATIONS
# =========================
# region SYSTEM_CONFIGURATION

SYSTEM_DISTRO_ARCH_KERNEL_CACHE_TTL=86400
SYSTEM_DISTRO_ARCH_KERNEL_CACHE_FILE="$TMP_DIR/system.distro_arch_kernel.cache"

SYSTEM_UPTIME_CACHE_TTL=60
SYSTEM_UPTIME_CACHE_FILE="$TMP_DIR/system.uptime.cache"

SYSTEM_PACKAGES_CACHE_TTL=3600
SYSTEM_PACKAGES_CACHE_FILE="$TMP_DIR/system.packages.cache"

SYSTEM_UPDATES_CACHE_TTL=1800
SYSTEM_UPDATES_CACHE_FILE="$TMP_DIR/system.updates.cache"

# endregion

# =========================
# CPU CONFIGURATIONS
# =========================
# region CPU_CONFIGURATION

CPU_MODEL_CACHE_TTL=86400
CPU_MODEL_CACHE_FILE="$TMP_DIR/cpu.model.cache"

CPU_TEMPERATURE_CACHE_TTL=5
CPU_TEMPERATURE_CACHE_FILE="$TMP_DIR/cpu.temperature.cache"

CPU_STATE_FILE="$TMP_DIR/cpu.state"

# endregion

# =========================
# GPU CONFIGURATIONS
# =========================
# region GPU_CONFIGURATION

NVIDIA_SMI_CACHE_TTL=2
NVIDIA_SMI_CACHE_FILE="$TMP_DIR/nvidia.smi.cache"

# endregion

# =========================
# MEMORY CONFIGURATIONS
# =========================
# region MEMORY_CONFIGURATION

MEMORY_TOTAL_CACHE_TTL=86400
MEMORY_TOTAL_CACHE_FILE="$TMP_DIR/memory.total.cache"

# endregion

# =========================
# DISK CONFIGURATIONS
# =========================
# region DISK_CONFIGURATION

DISK_TOTAL_CACHE_TTL=86400
DISK_TOTAL_CACHE_FILE="$TMP_DIR/disk.total.cache"

# endregion

# =========================
# NETWORK CONFIGURATIONS
# =========================
# region NETWORK_CONFIGURATION

IFACE="REPLACE_WITH_INTERFACE"

NETWORK_WAN_CACHE_TTL=1800
NETWORK_WAN_CACHE_FILE="$TMP_DIR/network.wan.cache"

NETWORK_HISTORY_LENGTH=120
NETWORK_STATE_FILE="$TMP_DIR/network.state"
NETWORK_RX_STATE_FILE="$TMP_DIR/network.rx.history"
NETWORK_TX_STATE_FILE="$TMP_DIR/network.tx.history"

# endregion

# =========================
# UI SYMBOL BOX
# =========================
# region UI_SYMBOL_BOX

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

# endregion

# =========================
# UI SYMBOL BAR
# =========================
# region UI_SYMBOL_BAR

UI_SYMBOL_BAR_OFF="░"
UI_SYMBOL_BAR_ON="█"

# endregion

# =========================
# UI SYMBOL PROCENT
# =========================
# region UI_SYMBOL_PROCENT

UI_SYMBOL_PROCENT="▁▂▃▄▅▆▇█"

# endregion

# =========================
# UI SYMBOL DROPDOWN
# =========================
# region UI_SYMBOL_DROPDOWN

UI_SYMBOL_DROPDOWN="▼"

# endregion
