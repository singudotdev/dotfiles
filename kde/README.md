# niri keybindings on KDE Plasma

Makes KDE Plasma 6 with [Karousel](https://github.com/peterfajdiga/karousel) (scrollable tiling) respond to the same keys as my niri setup ([`niri/local/binds.kdl`](../niri/local/binds.kdl)).

Tested on Fedora, Plasma 6.8.4 (Wayland), Karousel 0.19.

## Install

1. Install the dependencies:

   | Distro | Packages |
   | --- | --- |
   | Fedora | `python3-dbus kdialog qt6-qttools aurorae` |
   | Arch | `python-dbus kdialog qt6-tools aurorae` |

2. Install Karousel: **System Settings → Window Management → KWin Scripts → Get New…**, search for "Karousel".
3. Have the apps I always use: Alacritty, Brave Origin and Zed. Their keys are bound even if an app is not installed yet.
4. From this folder, inside a Plasma session and **without** `sudo`:

   ```sh
   ./apply.py
   ```

Keep the folder where it is afterwards: `Ctrl+Shift+R` runs `rename-desktop.sh` from here. If you move it, run `apply.py` again.

Running it again is safe. It ends with `N/N actions assigned`; anything that could not be set is listed as `FAILED`, and apps that are not installed yet as `WARNING`.

## Animations

Karousel moves windows without animating them. For animations, install [Geometry Change](https://github.com/peterfajdiga/kwin4_effect_geometry_change), a KWin effect by the author of Karousel. `apply.py` does not install it.

1. Open **System Settings → Window Management → Desktop Effects → Get New…**, search for "Geometry Change" and install it.
2. Back in the list, tick **Geometry Change** and press **Apply**. Installing it does not enable it.

The duration is 250 ms by default and can be changed in the effect's settings. Tested with version 1.5.

## Login screen: Dracula SDDM theme on Plasma 6.8

**Symptom:** SDDM ignores the theme and shows its built-in one. The log (`journalctl -b | grep sddm-greeter`) says:

```text
Main.qml:204:9: VirtualKeyboardLoader is not a type
```

**Cause:** Plasma 6.8 [removed that component](https://github.com/KDE/plasma-workspace/commit/f1c83d153768faf16a35993465957f3902534e3e) and `Dracula-Plasma6` still uses it. Upstream fix, not merged yet as of December 2026: [dracula/gtk#319](https://github.com/dracula/gtk/pull/319).

**Workaround:** add a stand-in component to the theme. It disables the on-screen keyboard on the login screen.

```sh
sudo tee /usr/share/sddm/themes/Dracula-Plasma6/components/VirtualKeyboardLoader.qml >/dev/null <<'EOF'
// Stand-in for the VirtualKeyboardLoader that newer Plasma no longer ships.
// It disables the on-screen keyboard (its button stays hidden).
import QtQuick 2.15

Item {
    property Item screenRoot
    property Item mainStack
    property Item mainBlock
    property Item passwordField
    readonly property bool keyboardActive: false
    readonly property int status: Loader.Null
    function showHide() {}
}
EOF
```

To check it without rebooting, run this and close the window afterwards:

```sh
sddm-greeter-qt6 --test-mode --theme /usr/share/sddm/themes/Dracula-Plasma6
```

Reinstalling or updating the theme may remove the file. Other themes fail with the same error, but may need different properties in the stand-in.

## Window border

Like niri's focus ring: 1 px in `#bd93f9` around the active window and `#6272a4` around the others. `apply.py` installs [`NiriRing`](./NiriRing), a window decoration theme that has no title bar, only that border. It uses KDE's own Aurorae engine.

KWin can only draw it around windows that let it decorate them:

- **Alacritty:** remove the `decorations = "None"` line from `alacritty.toml`. The copy in [`alacritty/`](../alacritty) has it, for niri.
- **Zed:** add `"window_decorations": "server"` to `settings.json`.
- **Brave:** in `brave://settings/appearance`, turn on **Use system title bar and borders**.

Without title bars, drag windows while holding `Mod`, and close them with `Mod+Q`. To change the colours edit `NiriRing/decoration.svg` and run `apply.py` again. To go back, pick another theme in **System Settings → Colors & Themes → Window Decorations**.

## What it changes

- **Shortcuts:** takes over the keys below from any other KDE action, and clears every Karousel shortcut that is not listed.
- **Virtual desktops:** adds desktops up to 9, stacked vertically like niri workspaces.
- **Karousel:** enables it, sets 8 px gaps and column widths of ⅓, ½ and ⅔. It also patches the installed script so that new windows take half the screen, like niri. Log out and back in after the first run, because KWin keeps the old script in memory. Updating Karousel removes the patch: run `apply.py` again.
- **Window decoration:** replaces yours with `NiriRing`.
- **Launchers:** creates `~/.local/share/applications/net.local.niri-*.desktop`.

## Keys

`Mod` is the Meta (Super) key.

### Windows and columns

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

### Desktops and monitors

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

### Apps and system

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

## Undo

```sh
./apply.py --restore
```

This restores the **shortcuts only**, as they were before the first run. The new desktops, the Karousel settings and the launcher files stay. Backups of `kglobalshortcutsrc` and `kwinrc` from every run are in `~/.config/niri-binds-backup/`.

## Changing a key

Edit the list near the top of `apply.py` and run it again. Shortcuts changed by hand in System Settings are overwritten on the next run if they are part of that list, belong to Karousel or use one of its keys.
