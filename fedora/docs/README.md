[← Docs](./README.md) · [README](../README.md)

# Docs

Everything for Fedora KDE, by topic. The code stays the source of truth for exact values (package lists, binds, checksums).

## Install

- [`init.sh`](./init.md) — sets up a fresh Fedora KDE like my machine.
- [Themes](./themes.md) — what `fetch-themes.py` downloads and how to update it.

## Desktop

- [`apply.py`](./apply.md) — keys, virtual desktops, Karousel, animations and how to undo it.
- [Keybindings](./keybindings.md) — the keys, and their limitations.
- [Window border](./window-border.md) — a focus ring on KWin.

## Fixes

- [Element](./element.md) — encryption with KWallet in the Flatpak.
- [Login screen](./login-screen.md) — the Dracula SDDM theme on Plasma 6.8.

## Conventions

- Files shared with Arch live in [`common/`](../../common/README.md) and are linked from here.
- Paths in these pages are relative to `fedora/`.
- Configs are **linked** into the home directory, so editing a file under `~/.config` edits the repo. The full list is `DOTFILE_LINKS` in [`init.sh`](../init.sh).
- [`config/`](../config) mirrors `~/.config`.
- [`apply.py`](../apply.py) is the source of truth for keys.
