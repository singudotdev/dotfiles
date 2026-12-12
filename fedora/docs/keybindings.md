[← Docs](./README.md) · [README](../README.md)

# Keybindings

The niri keys on KDE. This page is the overview; the list in [`apply.py`](../apply.py) is the source of truth.

`Mod` is the Meta (Super) key.

## Windows and columns

| Keys | Action |
| --- | --- |
| `Mod` + `H` `J` `K` `L` / arrows | Focus left, down, up, right |
| `Mod+Shift` + `H` `L` / `←` `→` | Move column left, right |
| `Mod+Shift` + `J` `K` / `↓` `↑` | Move window down, up |
| `Mod+Home` / `Mod+End` | Focus first / last column |
| `Mod+Ctrl+Home` / `Mod+Ctrl+End` | Move column to start / end |
| `Mod+[` | Move window into the column on the left, or out to its own |
| `Mod+]` / `Mod+.` | Same, to the right |
| `Mod+Q` / `Alt+F4` | Close window |
| `Mod+F` | Maximize |
| `Mod+Shift+F` | Fullscreen |
| `Mod+Shift+Q` | Toggle floating |
| `Mod+W` | Toggle stacked column |
| `Mod+C` | Center focused window |
| `Mod+R` | Cycle column width |
| `Mod+-` / `Mod+=` | Narrower / wider column |
| `Mod+Shift+=` | Taller window |

## Desktops and monitors

| Keys | Action |
| --- | --- |
| `Mod+1`…`9` | Go to desktop |
| `Mod+Shift+1`…`9` | Send column to desktop |
| `Mod+U` / `Mod+PgDown` | Desktop below |
| `Mod+I` / `Mod+PgUp` | Desktop above |
| `Mod+Ctrl` + `U` / `↓` | Send column to the desktop below |
| `Mod+Ctrl` + `I` / `↑` | Send column to the desktop above |
| `Mod+Ctrl` + `H` `L` / `←` `→` | Focus monitor left, right |
| `Mod+Ctrl` + `J` `K` | Focus monitor below, above |
| `Mod+Ctrl+Shift` + `H` `J` `K` `L` / arrows | Move window to that monitor |
| `Mod+Ctrl+Enter` | Bring the tiling grid to the current monitor |
| `Mod+D` / `Mod+Tab` | Overview |
| `Ctrl+Shift+R` | Rename desktop |

## Apps and system

| Keys | Action |
| --- | --- |
| `Mod+Space` / `Alt+Space` | KRunner |
| `Mod+T` | Alacritty |
| `Mod+B` | Brave |
| `Mod+Z` | Zed |
| `Mod+Shift+N` | Open `~/notes.md` in Zed |
| `Mod+M` / `Ctrl+Alt+Del` | System Monitor |
| `Mod+V` / `Mod+Ctrl+V` | Clipboard history / clear it |
| `Mod+Alt+L` | Lock screen |
| `Mod+X` / `Mod+Shift+E` | Logout screen |
| `Mod+Shift+P` | Turn off screens |
| `Print` | Screenshot of a region |
| `Ctrl+Print` / `Alt+Print` | Screenshot of everything / active window |

## Differences from niri

- Karousel tiles on **one monitor at a time**.
- Sending a column to another desktop does not follow it.
- `Mod+-` / `Mod+=` step between widths instead of changing by 10 %.
- System Monitor replaces `btm`, and KRunner replaces fuzzel.
- Not ported: notification center (`Mod+N`), wallpaper picker (`Mod+Y`), floating/tiling focus switch (`Mod+Shift+V`), preset and reset window height, expand column, center visible columns, moving whole workspaces, `Mod` + mouse wheel, shortcut help, shortcut inhibit and `Ctrl` + volume keys.
- Symbol keys (`[` `]` `-` `=` `.`) can be awkward or unreachable on some keyboard layouts.
