[← Docs](./README.md) · [README](../README.md)

# Docs

Everything for Fedora KDE, by topic. The code stays the source of truth for exact values (package lists, binds, checksums).

## Install

- [`init.sh`](./init.md) — sets up a fresh Fedora KDE like my machine.
- [Themes](./themes.md) — what `fetch-themes.py` downloads and how to update it.

## Desktop

- [`apply.py`](./apply.md) — keys, virtual desktops, Karousel, animations and how to undo it.
- [Keybindings](./keybindings.md) — the keys, and where they differ from niri.
- [Window border](./window-border.md) — niri's focus ring on KWin.

## Fixes

- [Login screen](./login-screen.md) — the Dracula SDDM theme on Plasma 6.8.

## Conventions

- Files shared with Arch live in [`common/`](../../common/README.md) and are linked from here.
- Paths in these pages are relative to `fedora/`. The other distro in this repo is [Arch](../../arch/docs/README.md).
- Configs are **linked** into the home directory, as on Arch, so editing a file under `~/.config` edits the repo. The full list is `DOTFILE_LINKS` in [`init.sh`](../init.sh).
- [`config/`](../config) mirrors `~/.config`.
- [`niri/local/binds.kdl`](../../arch/niri/local/binds.kdl) is the reference for keys: change both together.
