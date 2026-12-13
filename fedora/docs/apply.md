[← Docs](./README.md) · [README](../README.md)

# `apply.py`

Makes KDE Plasma 6 with [Karousel](https://github.com/peterfajdiga/karousel) work the way I use it: keyboard-driven scrollable tiling. `init.sh` runs it; it can also be used on its own.

## Usage

1. Install the dependencies:

   ```sh
   sudo dnf install python3-dbus kdialog qt6-qttools aurorae
   ```

2. Install Karousel: **System Settings → Window Management → KWin Scripts → Get New…**, search for "Karousel".
3. Have the apps I always use: Alacritty, Brave Origin and Zed. Their keys are bound even if an app is not installed yet.
4. From the `fedora` folder, inside a Plasma session and **without** `sudo`:

   ```sh
   ./apply.py
   ```

Keep the `fedora` folder where it is afterwards: `Ctrl+Shift+R` runs `rename-desktop.sh` from there. If you move it, run `apply.py` again.

Running it again is safe. It ends with `N/N actions assigned`; anything that could not be set is listed as `FAILED`, and apps that are not installed yet as `WARNING`.

## What it changes

- **Shortcuts:** takes over [these keys](./keybindings.md) from any other KDE action, and clears every Karousel shortcut that is not listed.
- **Virtual desktops:** adds desktops up to 9, stacked vertically.
- **Karousel:** enables it, sets 8 px gaps (18 px at the bottom, so the floating panel keeps its rounded corners) and column widths of ⅓, ½ and ⅔. It also patches the installed script so that new windows take half the screen. Log out and back in after the first run, because KWin keeps the old script in memory. Updating Karousel removes the patch: run `apply.py` again.
- **Window decoration:** replaces yours with [`FocusRing`](./window-border.md).
- **Launchers:** creates `~/.local/share/applications/net.local.dotfiles-*.desktop`.

## Animations

Karousel moves windows without animating them. For animations, install [Geometry Change](https://github.com/peterfajdiga/kwin4_effect_geometry_change), a KWin effect by the author of Karousel. `init.sh` installs and enables it; `apply.py` alone does not.

To install it by hand:

1. Open **System Settings → Window Management → Desktop Effects → Get New…**, search for "Geometry Change" and install it.
2. Back in the list, tick **Geometry Change** and press **Apply**. Installing it does not enable it.

The duration is 250 ms by default and can be changed in the effect's settings. Tested with version 1.5.

## Undo

```sh
./apply.py --restore
```

This restores the **shortcuts only**, as they were before the first run. The new desktops, the Karousel settings and the launcher files stay. Backups of `kglobalshortcutsrc` and `kwinrc` from every run are in `~/.config/kde-keys-backup/`.

## Changing a key

Edit the list near the top of [`apply.py`](../apply.py) and run it again. Shortcuts changed by hand in System Settings are overwritten on the next run if they are part of that list, belong to Karousel or use one of its keys.
