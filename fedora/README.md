[← dotfiles](../README.md)

<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&color=0:0D1B2A,100:1B263B&height=180&section=header&text=Fedora%20KDE&fontSize=44&fontColor=64FFDA&fontAlignY=35&fontFamily=Courier%20New&desc=KDE%20Plasma%20%C2%B7%20Karousel&descAlignY=58&descSize=16&descColor=8892B0&animation=fadeIn" width="100%"/>

![KDE Plasma](https://img.shields.io/badge/KDE_Plasma-0D1B2A?style=for-the-badge)
![Karousel](https://img.shields.io/badge/Karousel-0D1B2A?style=for-the-badge)
![Dracula](https://img.shields.io/badge/Dracula-0D1B2A?style=for-the-badge)
![fish](https://img.shields.io/badge/fish-0D1B2A?style=for-the-badge)
![alacritty](https://img.shields.io/badge/alacritty-0D1B2A?style=for-the-badge)
![starship](https://img.shields.io/badge/starship-0D1B2A?style=for-the-badge)
![zed](https://img.shields.io/badge/zed-0D1B2A?style=for-the-badge)

</div>

My Fedora KDE Plasma desktop: [Karousel](https://github.com/peterfajdiga/karousel) for scrollable tiling, driven from the keyboard, and the Dracula theme everywhere.

Tested on Fedora, Plasma 6.8.4 (Wayland), Karousel 0.19.

## Quick start

On a fresh install, update the system and reboot first. Then, inside a Plasma session and as your normal user:

```sh
sudo dnf install git   # not included in Fedora KDE
git clone https://github.com/singudotdev/dotfiles.git
./dotfiles/fedora/init.sh
```

> [!WARNING]
> `init.sh` installs and uninstalls packages, changes the login screen and your shell, and replaces configs. Read [docs/init.md](./docs/init.md) first.

To get only the keybindings and tiling, without the rest, run [`apply.py`](./docs/apply.md).

## What's inside

| Path | Description |
| --- | --- |
| [`init.sh`](./init.sh) | Sets up the whole desktop — [docs/init.md](./docs/init.md) |
| [`apply.py`](./apply.py) | Keys, desktops, Karousel and window border — [docs/apply.md](./docs/apply.md) |
| [`fetch-themes.py`](./fetch-themes.py) | Downloads the themes — [docs/themes.md](./docs/themes.md) |
| [`config`](./config) | Configs linked into `~/.config` |
| [`konsole`](./konsole) | Konsole profile and colour scheme |
| [`FocusRing`](./FocusRing) | Window decoration: a 1 px ring — [docs/window-border.md](./docs/window-border.md) |
| [`sddm`](./sddm) | Login screen fix — [docs/login-screen.md](./docs/login-screen.md) |
| [`rename-desktop.sh`](./rename-desktop.sh) | Dialog behind `Ctrl+Shift+R` |

## Docs

[**docs/**](./docs/README.md) is the wiki: setup, keybindings, themes and fixes.

## License

[MIT](../LICENSE)

<div align="center">
<img src="https://capsule-render.vercel.app/api?type=waving&color=0:1B263B,100:0D1B2A&height=100&section=footer"/>
</div>
