#!/bin/bash
# Clipboard history picker: cliphist + fuzzel dmenu, with a "clear history"
# entry on top (the newest clip stays preselected).
set -euo pipefail

CLEAR="󰗩  Clear clipboard history"

history=$(cliphist list)
if [ -n "$history" ]; then
    choice=$(printf '%s\n%s\n' "$CLEAR" "$history" | fuzzel --dmenu --prompt "Clipboard: " --select-index 1) || exit 0
else
    choice=$(printf '%s\n' "$CLEAR" | fuzzel --dmenu --prompt "Clipboard: ") || exit 0
fi

if [ "$choice" = "$CLEAR" ]; then
    exec clipboard-clear
fi
printf '%s\n' "$choice" | cliphist decode | wl-copy
