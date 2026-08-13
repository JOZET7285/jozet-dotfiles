#!/bin/bash
if hyprctl clients -j | jq -e '.[] | select(.fullscreen == true)' > /dev/null; then
    exit 0
fi
if playerctl status 2>/dev/null | grep -q Playing; then
    exit 0
fi
exec "$@"
