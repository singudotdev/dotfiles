[← Docs](./README.md) · [README](../README.md)

# `scripts/wallpaper.sh`

Wallpaper daemon ([`swaybg`](https://github.com/swaywm/swaybg)) and picker ([`zenity`](https://gitlab.gnome.org/GNOME/zenity) with thumbnail previews) for niri. Applying an image also regenerates the desktop's color scheme with matugen — see [Theming](./theming.md).

Bound to `Mod+Y` (picker) in [`niri/local/binds.kdl`](../niri/local/binds.kdl), spawned with no arguments at startup by [`niri/local/autostart.kdl`](../niri/local/autostart.kdl).

## Usage

```bash
wallpaper        # reapply the last saved wallpaper (or a solid fallback color)
wallpaper pick    # choose a new wallpaper via a zenity file picker
```

## How it works

- **State**: the currently selected wallpaper's path is persisted to `~/.local/state/wallpaper`, a single line of plain text.

- **`pick`**: opens a zenity file selector rooted at `$WALLPAPER_DIR` (default `~/Pictures/Wallpapers`, falling back to `~/Pictures` if that doesn't exist), filtered to `*.jpg`/`*.jpeg`/`*.png`/`*.webp` (case-insensitive extensions). Cancelling the dialog exits with no changes. On a valid selection, the path is written to the state file and applied.

- **No args** (startup): reads the state file, if any, and applies it.

- **`apply()`**: kills any running `swaybg` (`pkill -x swaybg`), then either:
  - starts `swaybg -i <path> -m fill` (fill/crop-to-fit) for a real image, and regenerates the color scheme with `matugen image <path> -t scheme-tonal-spot -m smart -q`; or
  - starts `swaybg -c 131316` (a solid dark fallback color) if there's no valid path yet — e.g. first boot, before any wallpaper has ever been picked.

`matugen`'s regeneration failing (`|| true`) doesn't block the wallpaper itself from being applied.
