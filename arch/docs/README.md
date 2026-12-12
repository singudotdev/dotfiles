[← README](../README.md)

# Docs

Everything for Arch, by topic. Each page covers one script or one part of the desktop; the code stays the source of truth for exact values (package lists, links, binds), so pages point at it instead of copying it.

## Install

- [`init.sh`](./init.md) — one-time bootstrap after a fresh archinstall: packages, configs, system tweaks, reboot.
- [`migrate.sh`](./migrate.md) — updates a clone made before everything moved into `arch/`.
- [`btrfs-optimize`](./btrfs-optimize.md) — compression, scrub, snapper and boot-menu snapshots on a btrfs root (run once after `init.sh`).
- [`mount-disk`](./mount-disk.md) — adds a storage device to `/etc/fstab` and links its folders into `$HOME`.

## Maintenance

- [Fish functions](./fish-functions.md) — shell aliases and `supgrade`, the one-command system upgrade.
- [`upgrade-aur`](./upgrade-aur.md) — rebuilds AUR packages installed with plain `makepkg`.
- [`clean-pkgs`](./clean-pkgs.md) — clears package caches and orphans after an upgrade.

## Desktop

- [Keybindings](./keybindings.md) — niri binds added on top of the defaults.
- [Theming](./theming.md) — how matugen turns the wallpaper into every tool's colors, and which files it writes.
- [Waybar](./waybar.md) — the bar's layout and modules:
  - [`cpu-status`](./cpu-status.md), [`gpu-status`](./gpu-status.md), [`bluetooth-status`](./bluetooth-status.md), [`network-status`](./network-status.md) — custom modules.
  - [`audio-switch`](./audio-switch.md) — output picker on the volume module.
- [`wallpaper`](./wallpaper.md) — swaybg daemon and picker (`Mod+Y`).
- [Clipboard](./clipboard.md) — history picker (`Mod+V`), clearing (`Mod+Ctrl+V`) and history limits.
- [`powermenu`](./powermenu.md) — lock/logout/suspend/reboot/shutdown (`Mod+X`).
- [`lock`](./lock.md) — gtklock with the repo's style and the current wallpaper (`Mod+Alt+L`).
- [`workspace-rename`](./workspace-rename.md) — names the focused workspace (`Ctrl+Shift+R`).

## App fixes

- [`element-desktop`](./element-desktop.md) — makes Element use the system keyring on niri.

## Conventions

- Every script in `scripts/` is linked by `init.sh` to `~/.local/bin/<name>`, without the `.sh`, so configs and the shell call them by bare name.
- Every config directory is linked into `~/.config` rather than copied, so editing a file under `~/.config` edits the repo. The full list is `DOTFILE_LINKS` in [`init.sh`](../init.sh).
- `Mod` is the Super key.
- Files shared with Fedora live in [`common/`](../../common/README.md) and are linked from here.
- Paths in these pages are relative to `arch/`. The other distro in this repo is [Fedora KDE](../../fedora/docs/README.md).
