[← Docs](./README.md) · [README](../README.md)

# `scripts/lock.sh`

Locks the screen with [gtklock](https://github.com/jovanlanik/gtklock), using this repo's style, layout and the current wallpaper. Linked to `~/.local/bin/lock`. It's called by `Mod+Alt+L` in [`niri/local/binds.kdl`](../niri/local/binds.kdl) and by the Lock entry in [`powermenu`](./powermenu.md).

## How it works

gtklock reads `style`, `layout` and `background` from [`gtklock/config.ini`](../gtklock/config.ini) exactly as written: `~` and `$HOME` aren't expanded, and with no `layout` it uses its built-in one ([`gtklock(1)`](https://github.com/jovanlanik/gtklock/blob/master/man/gtklock.1.scd)). To keep machine-specific paths out of the repo, the script passes them on the command line instead, where the shell expands them:

- `-s` `$XDG_CONFIG_HOME/gtklock/style.css` and `-x` `$XDG_CONFIG_HOME/gtklock/gtklock.ui` (`~/.config/gtklock/` by default)
- `-b` the image saved in `~/.local/state/wallpaper` by [`wallpaper`](./wallpaper.md), if it still exists; otherwise `style.css`'s solid `@bg` color shows

Any extra arguments go straight to gtklock, e.g. `lock -p` for preview mode, where any password unlocks.

`config.ini` keeps only the clock and date formats. `style.css` imports `colors.css` (written by matugen) by relative path, which GTK resolves against the stylesheet's own directory.
