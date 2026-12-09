#!/usr/bin/env bash
export LANG=C.UTF-8
export LC_ALL=C.UTF-8

source "$SCRIPT_LOCATION/config.sh"

source "$SCRIPT_LOCATION/core/cache.sh"

source "$SCRIPT_LOCATION/ui/title.sh"
source "$SCRIPT_LOCATION/ui/row.sh"
source "$SCRIPT_LOCATION/ui/decoration.sh"

# =========================
# SYSTEM COLLECT DISTRO+ARCH+KERNEL
# =========================
# OUTPUT: 
#   distro
#   arch
#   kernel
#
# region SYSTEM_COLLECT_DISTRO+ARCH+KERNEL

system::collect::distro_arch_kernel() {
    local distro arch kernel

    if cache::valid "$SYSTEM_DISTRO_ARCH_KERNEL_CACHE_FILE" "$SYSTEM_DISTRO_ARCH_KERNEL_CACHE_TTL"; then
        mapfile -t system_information_cache < "$SYSTEM_DISTRO_ARCH_KERNEL_CACHE_FILE"

        distro="${system_information_cache[1]:-UNKNOWN}"
        arch="${system_information_cache[2]:-UNKNOWN}"
        kernel="${system_information_cache[3]:-UNKNOWN}"

        printf '%s\n%s\n%s\n' "$distro" "$arch" "$kernel"
        return
    fi

    distro=$(lsb_release -si 2>/dev/null | tr '[:lower:]' '[:upper:]')
    arch=$(uname -m | tr '[:lower:]' '[:upper:]')
    kernel=$(uname -r | tr '[:lower:]' '[:upper:]')

    printf '%s\n%s\n%s\n' "$distro" "$arch" "$kernel" | cache::write "$SYSTEM_DISTRO_ARCH_KERNEL_CACHE_FILE"
    printf '%s\n%s\n%s\n' "$distro" "$arch" "$kernel"
}

# endregion
# =========================
# SYSTEM COLLECT UPTIME
# =========================
# OUTPUT:
#   uptime string
#
# region SYSTEM_COLLECT_UPTIME

system::collect::uptime() {
    local uptime

    if cache::valid "$SYSTEM_UPTIME_CACHE_FILE" "$SYSTEM_UPTIME_CACHE_TTL"; then
        mapfile -t system_uptime_cache < "$SYSTEM_UPTIME_CACHE_FILE"

        uptime="${system_uptime_cache[1]:-unknown uptime}"

        printf '%s\n' "$uptime"
        return
    fi

    uptime=$(uptime -p 2>/dev/null)

    printf '%s\n' "$uptime" | cache::write "$SYSTEM_UPTIME_CACHE_FILE"
    printf '%s\n' "$uptime"
}

# endregion
# =========================
# SYSTEM COLLECT PACKAGES
# =========================
# OUTPUT:
#   packages
#
# region SYSTEM_COLLECT_PACKAGES

system::collect::packages() {
    local packages

    if cache::valid "$SYSTEM_PACKAGES_CACHE_FILE" "$SYSTEM_PACKAGES_CACHE_TTL"; then
        mapfile -t system_packages_cache < "$SYSTEM_PACKAGES_CACHE_FILE"

        packages="${system_packages_cache[1]:-0}"

        printf '%s\n' "$packages"
        return
    fi

    packages=$(pacman -Q 2>/dev/null | wc -l)

    printf '%s\n' "$packages" | cache::write "$SYSTEM_PACKAGES_CACHE_FILE"
    printf '%s\n' "$packages"
}

# endregion
# =========================
# SYSTEM COLLECT UPDATES
# =========================
# OUTPUT:
#   updates
#
# region SYSTEM_COLLECT_UPDATES

system::collect::updates() {
    local updates

    if cache::valid "$SYSTEM_UPDATES_CACHE_FILE" "$SYSTEM_UPDATES_CACHE_TTL"; then
        mapfile -t system_updates_cache < "$SYSTEM_UPDATES_CACHE_FILE"

        updates="${system_updates_cache[1]:-0}"

        printf '%s\n' "$updates"
        return
    fi

    updates=$(pacman -Qu 2>/dev/null | wc -l)

    printf '%s\n' "$updates" | cache::write "$SYSTEM_UPDATES_CACHE_FILE"
    printf '%s\n' "$updates"
}

# endregion
# =========================
# SYSTEM FORMAT
# =========================
# INPUT:
#   distro
#   arch
#   kernel
#   uptime
#   packages
#   updates
#
# OUTPUT:
#   formatted UI string
#
# region SYSTEM_FORMAT

system::format() {
    local distro=$1
    local arch=$2
    local kernel=$3
    local uptime=$4
    local packages=$5
    local updates=$6

    local output=""

    output+=$(ui::title " [SYSTEM] " "$(ui::decoration dropdown)")$'\n'
    output+=$(ui::row "" "" "$(ui::decoration vertical)")$'\n'
    output+=$(ui::row "[$distro]" "DISTRO" "$(ui::decoration vertical horizontal empty)")$'\n'
    output+=$(ui::row "[$arch]" "ARCH" "$(ui::decoration vertical horizontal empty)")$'\n'
    output+=$(ui::row "[$kernel]" "KERNEL" "$(ui::decoration vertical horizontal empty)")$'\n'
    output+=$(ui::row "[$uptime]" "UPTIME" "$(ui::decoration vertical horizontal empty)")$'\n'
    output+=$(ui::row "[$packages]" "PACKAGES" "$(ui::decoration vertical horizontal empty)")$'\n'
    output+=$(ui::row "[$updates]" "UPDATES" "$(ui::decoration up horizontal empty)")$'\n'

    printf '%s' "$output"
}

# endregion
# =========================
# SYSTEM WIDGET
# =========================
#
# region SYSTEM_WIDGET

system::widget() {
    local distro
    local arch
    local kernel
    local uptime
    local packages
    local updates

    { read -r distro; read -r arch; read -r kernel; } < <(system::collect::distro_arch_kernel)
    { read -r uptime; } < <(system::collect::uptime)
    { read -r packages; } < <(system::collect::packages)
    { read -r updates; } < <(system::collect::updates)

    system::format \
        "$distro" \
        "$arch" \
        "$kernel" \
        "$uptime" \
        "$packages" \
        "$updates"
}

# endregion