#!/bin/bash
set -euo pipefail

BAT=/sys/class/power_supply/BAT0

case "${1:-}" in
    custom)
        max="${2:-80}"
        start=$(cat "$BAT/charge_control_start_threshold")
        if ! [[ "$max" =~ ^[0-9]+$ ]] || (( max <= start || max > 100 )); then
            echo "Expected a max between $((start + 1)) and 100; Received: '$max'" >&2
            exit 1
        fi
        echo "$max" | sudo tee "$BAT/charge_control_end_threshold" > /dev/null
        echo Custom | sudo tee "$BAT/charge_types" > /dev/null
        echo "Switched to 'custom' mode with max battery $max%"
    ;;

    stand)
        echo Standard | sudo tee "$BAT/charge_types" > /dev/null
        echo "Switched to 'standard' mode"
    ;;

    status)
        echo "Mode:    $(grep -o '\[[A-Za-z]*\]' "$BAT/charge_types" | tr -d '[]')"
        echo "Limits:  $(cat "$BAT/charge_control_start_threshold")% → $(cat "$BAT/charge_control_end_threshold")%"
        echo "Battery: $(cat "$BAT/capacity")% ($(cat "$BAT/status"))"
    ;;

    *)
        echo "Expected 'custom [max]', 'stand' or 'status'; Received: '${1:-}'" >&2
        exit 1
    ;;
esac
