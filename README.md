<div align="center">

<img src="https://capsule-render.vercel.app/api?type=waving&color=0:0D1B2A,100:1B263B&height=180&section=header&text=dotfiles&fontSize=44&fontColor=64FFDA&fontAlignY=35&fontFamily=Courier%20New&desc=Arch%20%C2%B7%20niri%20%7C%20Fedora%20%C2%B7%20KDE%20Plasma&descAlignY=58&descSize=16&descColor=8892B0&animation=fadeIn" width="100%"/>

![Arch Linux](https://img.shields.io/badge/Arch_Linux-0D1B2A?style=for-the-badge)
![Fedora](https://img.shields.io/badge/Fedora-0D1B2A?style=for-the-badge)
![niri](https://img.shields.io/badge/niri-0D1B2A?style=for-the-badge)
![KDE Plasma](https://img.shields.io/badge/KDE_Plasma-0D1B2A?style=for-the-badge)
![fish](https://img.shields.io/badge/fish-0D1B2A?style=for-the-badge)
![alacritty](https://img.shields.io/badge/alacritty-0D1B2A?style=for-the-badge)
![zed](https://img.shields.io/badge/zed-0D1B2A?style=for-the-badge)

</div>

My desktop on two Linux distributions. Both use the same apps and, as far as each compositor allows, the same keys: a scrollable-tiling workflow with [niri](https://github.com/YaLTeR/niri) on Arch and [Karousel](https://github.com/peterfajdiga/karousel) on Fedora KDE.

## Pick your distro

| | [**Arch Linux**](./arch/README.md) | [**Fedora KDE**](./fedora/README.md) |
| --- | --- | --- |
| Desktop | niri | KDE Plasma 6 with Karousel |
| Bar, launcher | Waybar, fuzzel | Plasma panel, KRunner |
| Notifications, lock screen | swaync, gtklock | Plasma |
| Colours | [matugen](https://github.com/InioX/matugen), from the wallpaper | [Dracula](https://draculatheme.com) |
| Packages | Arch repos, AUR (Brave), Flathub | Fedora, RPM Fusion, Brave's and GitHub's repos, Flathub |
| Graphics | Needs an NVIDIA driver | Installs Intel video drivers |
| Setup | [`arch/init.sh`](./arch/docs/init.md) | [`fedora/init.sh`](./fedora/docs/init.md) |
| Docs | [arch/docs](./arch/docs/README.md) | [fedora/docs](./fedora/docs/README.md) |

On both: Alacritty, Zed, Brave Origin, fish and Starship. Configs are linked into `$HOME`, so editing them edits the repo.

## Quick start

Both scripts change the whole system, so read the setup page linked above first. Run them as your normal user, not root.

**Arch**, on a fresh `archinstall` with niri:

```bash
sudo pacman -S git
git clone https://github.com/singudotdev/dotfiles.git
./dotfiles/arch/init.sh
```

**Fedora KDE**, on a fresh install, inside a Plasma session:

```bash
sudo dnf install git
git clone https://github.com/singudotdev/dotfiles.git
./dotfiles/fedora/init.sh
```

## Shared keys

| Keys | Action |
| --- | --- |
| `Mod+T` / `Mod+B` / `Mod+Z` | Terminal / browser / editor |
| `Mod+Space` | App launcher |
| `Mod` + `H` `J` `K` `L` / arrows | Focus |
| `Mod+Shift` + `H` `J` `K` `L` / arrows | Move |
| `Mod+1`…`9` | Go to workspace |
| `Mod+Q` | Close window |
| `Mod+D` | Overview |
| `Mod+Alt+L` | Lock screen |

Full lists: [Arch](./arch/docs/keybindings.md), [Fedora](./fedora/docs/keybindings.md).

## Layout

```text
common/    configs shared by both, linked from each distro
arch/      init.sh, docs/ and one folder per tool
fedora/    init.sh, apply.py, docs/ and config/
.github/   CI: shellcheck and a Python syntax check
```

Files that are the same on both live in [`common/`](./common/README.md). Everything else belongs to one distro, and changing it never affects the other. Cloned before these folders existed? On Arch, [migrate](./arch/docs/migrate.md); on Fedora, run `fedora/apply.py` again.

## License

[MIT](./LICENSE)

<div align="center">
<img src="https://capsule-render.vercel.app/api?type=waving&color=0:1B263B,100:0D1B2A&height=100&section=footer"/>
</div>
