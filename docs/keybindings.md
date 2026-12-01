[← Docs](./README.md) · [README](../README.md)

# Keybindings

The binds live in [`niri/local/binds.kdl`](../niri/local/binds.kdl), with Alt-Tab in [`niri/config.kdl`](../niri/config.kdl)'s `recent-windows` block. `Mod+Shift+/` shows niri's hotkey overlay with the full, current list. This page is the overview; the files are the source of truth.

## Apps and tools

| Bind | Opens |
| --- | --- |
| `Mod+Space` | fuzzel app launcher |
| `Mod+T` | Alacritty |
| `Mod+B` | Brave |
| `Mod+Z` | Zed |
| `Mod+Shift+N` | `~/notes.md` in Zed |
| `Mod+M`, `Ctrl+Alt+Delete` | `btm` (bottom) in Alacritty |
| `Mod+N` | Notification center (swaync) |
| `Mod+V` / `Mod+Ctrl+V` | [Clipboard](./clipboard.md) history / clear |
| `Mod+Y` | [Wallpaper](./wallpaper.md) picker |
| `Mod+X` | [Power menu](./powermenu.md) |
| `Ctrl+Shift+R` | [Rename workspace](./workspace-rename.md) |

## Session

| Bind | Does |
| --- | --- |
| `Mod+Alt+L` | Lock ([`lock`](./lock.md)) |
| `Mod+Shift+E` | Quit niri |
| `Mod+D`, `Mod+Tab` | Overview |
| `Alt+Tab` / `Alt+Shift+Tab` | Next / previous window on this output |
| `Alt+`` ` `` / `Alt+Shift+`` ` `` | Next / previous window of the same app |
| `Mod+Escape` | Toggle the keyboard-shortcuts inhibitor |
| `Mod+Shift+P` | Turn monitors off |

## Media, brightness, screenshots

Volume, mic, brightness and playback keys go through `swayosd-client`, so each shows an OSD; they also work while locked. `Ctrl` + volume keys change the playing app's volume via `playerctl` instead of the system's.

`Print` takes an interactive screenshot, `Ctrl+Print` the whole screen, `Alt+Print` the focused window (same with `XF86Launch1`). They're saved to `~/Pictures/Screenshots/`.

## Windows and workspaces

Movement follows one pattern, with arrows or `H`/`J`/`K`/`L`:

| Modifier | Arrows / `HJKL` | `U` / `I`, `Page_Down` / `Page_Up` |
| --- | --- | --- |
| `Mod` | Focus column/window | Focus workspace below/above |
| `Mod+Shift` | Move column/window | Move the workspace itself |
| `Mod+Ctrl` | Focus monitor | Move column to workspace below/above |
| `Mod+Shift+Ctrl` | Move column to monitor | — |

`Mod+1`–`9` focus a workspace and `Mod+Shift+1`–`9` move the column there. The mouse wheel with `Mod` does the same as `U`/`I`, and with `Mod+Shift` scrolls columns.

Window and layout: `Mod+Q` close, `Mod+F` maximize column, `Mod+Shift+F` fullscreen, `Mod+Shift+Q` float/tile, `Mod+Shift+V` switch focus between floating and tiling, `Mod+W` tabbed column, `Mod+[`/`]` and `Mod+.` move windows into/out of columns, `Mod+R`/`Mod+Shift+R` cycle preset widths/heights, `Mod+-`/`=` resize by 10%, `Mod+C` center column.
