#!/bin/bash
# Lock the screen with gtklock, using this repo's style, layout and the
# current wallpaper. gtklock reads paths from config.ini verbatim (no `~` or
# $HOME expansion) and falls back to its built-in layout when none is given,
# so they're passed here, where the shell expands them, instead of being
# hardcoded per machine in gtklock/config.ini.
set -euo pipefail

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/gtklock"
STATE_FILE="$HOME/.local/state/wallpaper"

args=(-s "$CONFIG_DIR/style.css" -x "$CONFIG_DIR/gtklock.ui")

# Same state file scripts/wallpaper.sh writes; without it the background is
# style.css's solid @bg color.
wallpaper="$(cat "$STATE_FILE" 2>/dev/null || true)"
if [ -n "$wallpaper" ] && [ -f "$wallpaper" ]; then
    args+=(-b "$wallpaper")
fi

exec gtklock "${args[@]}" "$@"
