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
source "$SCRIPT_LOCATION/ui/sparkline.sh"

# =========================
# NETWORK COLLECT STATE
# =========================
# OUTPUT:
#   rx total
#   tx total
#   timestamp
#   rx_rate
#   tx_rate
#
# region NETWORK_COLLECT_STATE

network::collect::state() {
    local rx
    local tx
    local now
    local prev_rx=0
    local prev_tx=0
    local prev_time=0

    read -r prev_rx prev_tx prev_time < "$NETWORK_STATE_FILE" 2>/dev/null || true
    read -r rx tx < <(
        awk -v iface="$IFACE" -F'[: ]+' '$1 == iface {print $2, $10}' /proc/net/dev
    )
    now=$(date +%s)

    if (( rx < prev_rx || tx < prev_tx )); then
        prev_rx=$rx
        prev_tx=$tx
        prev_time=$now
    fi

    local dt=$((now - prev_time))
    (( dt < 1 )) && dt=1

    local rx_rate=$(( (rx - prev_rx) / dt / 1024 ))
    local tx_rate=$(( (tx - prev_tx) / dt / 1024 ))

    printf "%s %s %s\n" "$rx" "$tx" "$now" > "$NETWORK_STATE_FILE"
    printf '%s\n%s\n%s\n%s\n%s\n' "$rx" "$tx" "$now" "$rx_rate" "$tx_rate"
}

# endregion
# =========================
# NETWORK COLLECT HISTORY
# =========================
# INPUT:
#   rx_rate
#   tx_rate
#
# OUTPUT:
#   history stream (RX + TX split marker)
#
# region NETWORK_COLLECT_HISTORY

network::collect::history() {
    local rx_rate=$1
    local tx_rate=$2

    mapfile -t rx_hist < "$NETWORK_RX_STATE_FILE" 2>/dev/null
    mapfile -t tx_hist < "$NETWORK_TX_STATE_FILE" 2>/dev/null

    rx_hist+=("$rx_rate")
    tx_hist+=("$tx_rate")

    while ((${#rx_hist[@]} > NETWORK_HISTORY_LENGTH)); do
        rx_hist=("${rx_hist[@]:1}")
        tx_hist=("${tx_hist[@]:1}")
    done

    printf "%s\n" "${rx_hist[@]}" > "$NETWORK_RX_STATE_FILE"
    printf "%s\n" "${tx_hist[@]}" > "$NETWORK_TX_STATE_FILE"

    printf "%s\n" "${rx_hist[@]}"
    printf "__SPLIT__\n"
    printf "%s\n" "${tx_hist[@]}"
}

# endregion
# =========================
# NETWORK COLLECT WAN
# =========================
# OUTPUT:
#   public IP
#
# region NETWORK_COLLECT_WAN

network::collect::wan() {
    local wan

    if cache::valid "$NETWORK_WAN_CACHE_FILE" "$NETWORK_WAN_CACHE_TTL"; then
        mapfile -t network_wan_cache < "$NETWORK_WAN_CACHE_FILE"

        wan="${network_wan_cache[1]}"

        printf '%s\n' "${wan:-0.0.0.0}"
        return
    fi

    wan=$(curl -s --max-time 1 https://api.ipify.org)
    [[ "$wan" =~ ^([0-9]{1,3}\.){3}[0-9]{1,3}$ ]] || wan="0.0.0.0"

    printf '%s\n' "${wan:-0.0.0.0}" | cache::write "$NETWORK_WAN_CACHE_FILE"
    printf '%s\n' "${wan:-0.0.0.0}"
}

# endregion
# =========================
# NETWORK COLLECT LAN
# =========================
# OUTPUT:
#   local IP
#
# region NETWORK_COLLECT_LAN

network::collect::lan() {
    ip -4 addr show "$IFACE" 2>/dev/null |
        awk '/inet / {print $2}' |
        cut -d/ -f1
}

# endregion
# =========================
# NETWORK FORMAT
# =========================
# INPUT:
#   host
#   wan
#   lan
#   rx_rate
#   tx_rate
#   history
#
# OUTPUT:
#   formatted UI string
#
# region NETWORK_FORMAT

network::format() {
    local host=$1
    local wan=$2
    local lan=$3
    local rx_rate=$4
    local tx_rate=$5
    local history=$6

    local rx_history=()
    local tx_history=()
    local mode="rx"

    while read -r line; do
        [[ "$line" == "__SPLIT__" ]] && mode="tx" && continue

        if [[ "$mode" == "rx" ]]; then
            rx_history+=("$line")
        else
            tx_history+=("$line")
        fi
    done <<< "$history"

    local rx_graph tx_graph
    rx_graph=$(ui::sparkline "${rx_history[@]}" "$(printf "%s/s" "$(ui::convert::from::kb "$rx_rate")")")
    tx_graph=$(ui::sparkline "${tx_history[@]}" "$(printf "%s/s" "$(ui::convert::from::kb "$tx_rate")")")

    local output=""

    output+=$(ui::title " [NETWORK] " "$(ui::decoration dropdown)")$'\n'
    output+=$(ui::row "" "$(ui::decoration vertical)")$'\n'
    output+=$(ui::row "[$host]" "HOST" "$(ui::decoration vertical horizontal empty)")$'\n'
    output+=$(ui::row "[$wan]" "WAN" "$(ui::decoration vertical horizontal horizontal empty)")$'\n'
    output+=$(ui::row "[$lan]" "LAN" "$(ui::decoration vertical horizontal horizontal empty)")$'\n'
    output+=$(ui::row "$rx_graph" "DOWNLOAD" "$(ui::decoration vertical horizontal empty)")$'\n'
    output+=$(ui::row "$tx_graph" "UPLOAD" "$(ui::decoration up horizontal horizontal horizontal empty)")$'\n'

    printf '%s' "$output"
}

# endregion
# =========================
# NETWORK WIDGET
# =========================
#
# region NETWORK_WIDGET

network::widget() {
    local host
    local wan
    local lan
    local rx
    local tx
    local now
    local rx_rate
    local tx_rate
    local history

    host=$(hostname)
    { read -r rx; read -r tx; read -r now; read -r rx_rate; read -r tx_rate; } < <(network::collect::state)
    wan=$(network::collect::wan)
    lan=$(network::collect::lan)
    history=$(network::collect::history "$rx_rate" "$tx_rate")

    network::format \
        "$host" \
        "$wan" \
        "$lan" \
        "$rx_rate" \
        "$tx_rate" \
        "$history"
}

# endregion