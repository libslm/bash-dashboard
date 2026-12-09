#!/usr/bin/env bash
export LANG=C.UTF-8
export LC_ALL=C.UTF-8

source "$SCRIPT_LOCATION/config.sh"
source "$SCRIPT_LOCATION/ui/title.sh"

core::banner() {
    local output=""

    if [[ "$SHOW_BANNER" == "true" ]]; then
        output+=$(ui::title "" "")$'\n'
        output+="▖ ▄▖▄ ▄▖▖ ▖  ▖  ▄     ▌   ▄     ▌ ▌        ▌"$'\n'
        output+="▌ ▐ ▙▘▚ ▌ ▛▖▞▌  ▙▘▀▌▛▘▛▌  ▌▌▀▌▛▘▛▌▛▌▛▌▀▌▛▘▛▌"$'\n'
        output+="▙▖▟▖▙▘▄▌▙▖▌▝ ▌  ▙▘█▌▄▌▌▌  ▙▘█▌▄▌▌▌▙▌▙▌█▌▌ ▙▌"$'\n'
        output+=$(ui::title "" "")$'\n'

        printf '%s\n' "$output"
    fi
}
