[← Docs](./README.md) · [README](../README.md)

# `init.sh`

Turns a new Fedora KDE install into a copy of my desktop. See the [quick start](../README.md#quick-start) to run it.

It asks for your password, asks for confirmation before uninstalling anything, and asks for your git email if none is set. Running it again is safe: it keeps themes and links that are already there. Anything a link replaces is moved to `~/.config/kde-init-backup-*/` first.

| Step | What it does |
| --- | --- |
| Repositories | Adds RPM Fusion, Brave's and GitHub CLI's |
| Packages | Installs the lists at the top of `init.sh`, codecs and Intel video drivers included, and uninstalls KDE PIM, games, LibreOffice and a few other apps |
| Flatpaks | Proton VPN, Mail and Pass, ONLYOFFICE, Stremio, ProtonPlus (Flathub) and GIMP (Fedora) |
| Outside dnf | Zed and starship with their official installers, Hack Nerd Font |
| Themes | [`fetch-themes.py`](./themes.md) downloads Dracula, Karousel and Geometry Change from the KDE Store and checks their SHA-256 |
| Login screen | SDDM with the Dracula theme and the [Plasma 6.8 workaround](./login-screen.md) |
| Dotfiles | Links [`config/`](../config) into `~/.config`, and the Konsole profile, as listed in `DOTFILE_LINKS` |
| Look and settings | Theme, icons, cursor, wallpaper, default browser, fish as your shell |
| Brave | Dracula theme and **Use system title bar and borders** |
| Small things | Natural scrolling on the touchpad, delete without confirmation, Proton VPN on login, git name and email, Claude Code |
| Behaviour | Enables Geometry Change and runs [`apply.py`](./apply.md) |

Not covered: monitor settings, git commit signing and your own tools under `~/.local/bin`. The panel is stock Plasma.

The links point into the clone, so keep it where it is. Editing a file under `~/.config` edits the repo, and `git pull` applies changes from other machines.

## Running one step again

The script can be sourced from bash to run a single function. From the `fedora` folder, for example:

```sh
bash -c 'source ./init.sh && setup_brave'
```
