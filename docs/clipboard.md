[← Docs](./README.md) · [README](../README.md)

# Clipboard

Clipboard history with [`cliphist`](https://github.com/sentriz/cliphist), picked through a [fuzzel](https://codeberg.org/dnkl/fuzzel) dmenu. History is kept per session and capped, so it stays short and doesn't fill up with screenshots.

| Bind | Does |
| --- | --- |
| `Mod+V` | Opens the history picker ([`scripts/clipboard-picker.sh`](../scripts/clipboard-picker.sh)) |
| `Mod+Ctrl+V` | Clears the history and the current selection ([`scripts/clipboard-clear.sh`](../scripts/clipboard-clear.sh)) |

## History

The watchers start from [`niri/local/autostart.kdl`](../niri/local/autostart.kdl), which runs `cliphist wipe` first, so every session starts with an empty history:

- **Text** — `wl-paste --type text --watch cliphist store`.
- **Images** — `wl-paste --type image --watch clipboard-store-image`. [`scripts/clipboard-store-image.sh`](../scripts/clipboard-store-image.sh) stores the image, then deletes all but the newest 10 (`MAX_IMAGES`).
- **Overall cap** — [`cliphist/config`](../cliphist/config), linked to `~/.config/cliphist/config`, sets `max-items 100`. cliphist reads it on every call and drops the oldest entries past that on each store.

## Picker

1. `cliphist list` prints the history as `<id>\t<preview>` lines, newest first.
2. fuzzel shows a `Clear clipboard history` entry, then those lines. `--select-index 1` preselects the newest clip rather than the clear entry, so `Mod+V`, `Enter` still pastes the last thing copied.
3. The clear entry runs `clipboard-clear`. A clip goes through `cliphist decode`, which turns the id back into the original text or image, and `wl-copy` puts it on the clipboard.

## Clearing

`clipboard-clear` runs `cliphist wipe` (history), `wl-copy --clear` (current selection) and a `notify-send` to confirm.
