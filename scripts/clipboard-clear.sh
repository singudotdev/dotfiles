#!/bin/bash
# Clears the clipboard: cliphist's history and the current selection.
set -euo pipefail

cliphist wipe
wl-copy --clear
notify-send -i edit-clear-symbolic "Clipboard" "History cleared"
