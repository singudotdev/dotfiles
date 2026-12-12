<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&color=0:0D1B2A,100:1B263B&height=180&section=header&text=dotfiles&fontSize=44&fontColor=64FFDA&fontAlignY=35&fontFamily=Courier%20New&desc=Arch%20Linux%20%C2%B7%20niri&descAlignY=58&descSize=16&descColor=8892B0&animation=fadeIn" width="100%"/>

![niri](https://img.shields.io/badge/niri-0D1B2A?style=for-the-badge)
![waybar](https://img.shields.io/badge/waybar-0D1B2A?style=for-the-badge)
![matugen](https://img.shields.io/badge/matugen-0D1B2A?style=for-the-badge)
![fish](https://img.shields.io/badge/fish-0D1B2A?style=for-the-badge)
![alacritty](https://img.shields.io/badge/alacritty-0D1B2A?style=for-the-badge)
![starship](https://img.shields.io/badge/starship-0D1B2A?style=for-the-badge)
![zed](https://img.shields.io/badge/zed-0D1B2A?style=for-the-badge)
![AI](https://img.shields.io/badge/AI-0D1B2A?style=for-the-badge)

</div>

Personal dotfiles for an Arch Linux desktop running [niri](https://github.com/YaLTeR/niri) as the Wayland compositor. No bundled third-party shell — the bar, launcher, notifications, lock screen, OSDs, and clipboard are separate, official-Arch-repo-only tools wired together directly, with [matugen](https://github.com/InioX/matugen) generating a matching color scheme for all of them (plus fish, GTK, Alacritty, Zed, and Starship) from the current wallpaper.

## What's inside

| Directory | Description |
| --- | --- |
| [`niri`](./niri) | Config for the [niri](https://github.com/YaLTeR/niri) scrollable-tiling Wayland compositor (`local/` holds the split-out fragments included from `config.kdl`) — binds in [docs/keybindings.md](./docs/keybindings.md) |
| [`kde`](./kde) | Makes KDE Plasma 6 with [Karousel](https://github.com/peterfajdiga/karousel) use the niri keybindings, applied with `kde/apply.py` — see [kde/README.md](./kde/README.md) |
| [`waybar`](./waybar) | Config for [Waybar](https://github.com/Alexays/Waybar), the top bar — see [docs/waybar.md](./docs/waybar.md) |
| [`autostart`](./autostart) | XDG autostart overrides (`~/.config/autostart`) that hide `blueman-applet`/`nm-applet` — see [docs/waybar.md](./docs/waybar.md#tray-applets) |
| [`cliphist`](./cliphist) | [cliphist](https://github.com/sentriz/cliphist) config: clipboard history limits — see [docs/clipboard.md](./docs/clipboard.md) |
| [`assets`](./assets) | Personal images symlinked by `init.sh`: waybar's taskbar logo (color + grey variants) and the default wallpaper, so a fresh install has them without the originals already being on disk |
| [`fuzzel`](./fuzzel) | Config for [fuzzel](https://codeberg.org/dnkl/fuzzel), the app launcher and dmenu prompts (power menu, workspace rename, clipboard picker) |
| [`swaync`](./swaync) | Config for [SwayNotificationCenter](https://github.com/ErikReider/SwayNotificationCenter), notifications + history panel |
| [`gtklock`](./gtklock) | Config for [gtklock](https://github.com/jovanlanik/gtklock), the lock screen |
| [`swayosd`](./swayosd) | Config for [SwayOSD](https://github.com/ErikReider/SwayOSD), the volume/brightness/mic on-screen display |
| [`matugen`](./matugen) | [matugen](https://github.com/InioX/matugen) config and templates that generate every tool's colors from the wallpaper — see [docs/theming.md](./docs/theming.md) |
| [`gtk-3.0`](./gtk-3.0), [`gtk-4.0`](./gtk-4.0) | `settings.ini` for GTK's icon theme ([Tela circle Dracula](https://github.com/vinceliuice/Tela-circle-icon-theme)) and dark preference; `gtk.css` overrides the default Adwaita blue accent/selection color with matugen's primary color |
| [`bottom`](./bottom) | Config for [bottom](https://github.com/ClementTsang/bottom), a terminal system monitor |
| [`fetch`](./fetch) | Config for the system info fetch tool ([fastfetch](https://github.com/fastfetch-cli/fastfetch)) |
| [`fish`](./fish) | Config for the [fish](https://fishshell.com/) shell |
| [`alacritty`](./alacritty) | Config for the [Alacritty](https://alacritty.org/) terminal emulator |
| [`starship`](./starship) | Config for the [Starship](https://starship.rs/) shell prompt |
| [`zed`](./zed) | Config for the [Zed](https://zed.dev/) editor |
| [`scripts`](./scripts) | Desktop helpers (waybar modules, pickers, menus) and maintenance scripts — each one documented in [docs](./docs/README.md) |

## Quick start

```bash
git clone https://github.com/singudotdev/dotfiles.git
cd dotfiles

./init.sh   # as your normal user, not root
```

> [!WARNING]
> `init.sh` is for a **fresh** install right after `archinstall`: it installs packages, writes sudoers files, replaces configs and reboots. Read [docs/init.md](./docs/init.md) first, including the btrfs follow-up step.

## Docs

[**docs/**](./docs/README.md) is the wiki: install and maintenance scripts, keybindings, theming, waybar modules, clipboard, and every helper script, grouped by topic.

## License
[MIT](./LICENSE)

<div align="center">
<img src="https://capsule-render.vercel.app/api?type=waving&color=0:1B263B,100:0D1B2A&height=100&section=footer"/>
</div>
