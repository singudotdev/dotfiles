[← Docs](./README.md) · [README](../README.md)

# Themes

[`fetch-themes.py`](../fetch-themes.py) downloads these from the KDE Store, and `init.sh` installs them:

| Name in the script | What it is |
| --- | --- |
| `colors` | [Dracula colour schemes](https://store.kde.org/p/1370679) |
| `plasma` | [Dracula Plasma style](https://store.kde.org/p/1370687) |
| `lookandfeel` | [Dracula global theme](https://store.kde.org/p/2177960) |
| `icons` | [Dracula circle icons](https://store.kde.org/p/1541561) |
| `cursors` | [Dracula cursors](https://store.kde.org/p/1669262) |
| `sddm` | [Dracula login screen](https://store.kde.org/p/2150918) |
| `karousel` | [Karousel](https://store.kde.org/p/2138856), the tiling script |
| `geometry` | [Geometry Change](https://store.kde.org/p/2136283), the animations |

The global theme asks for Kvantum and candy icons; `init.sh` sets Breeze widgets and the Dracula icons instead.

## Updating a version

Every download is pinned by file name and SHA-256, so an upload that changes on the store is refused, not installed. To move to a newer one, download it, check what is inside, and update its line in `DOWNLOADS`.

`init.sh` keeps a theme that is already installed. Delete its folder first to reinstall it.
