[← Docs](./README.md) · [README](../README.md)

# Theming

[matugen](https://github.com/InioX/matugen) builds one Material color scheme from the current wallpaper and writes it into every tool's config, so the whole desktop follows the wallpaper. GTK apps use the [Tela circle Dracula](https://github.com/vinceliuice/Tela-circle-icon-theme) icons and prefer dark mode.

## How a wallpaper change flows

1. [`wallpaper`](./wallpaper.md) (`Mod+Y`, or at login) applies the image and runs `matugen image <path> -t scheme-tonal-spot -m smart -q`. `-m smart` picks light or dark from the image.
2. matugen renders each `[templates.*]` entry of [`matugen/config.toml`](../matugen/config.toml) from [`matugen/templates/`](../matugen/templates) to its file under `~/.config`. Those paths are links into this repo, so the generated files land in the repo.
3. `post_hook`s restart what can't reload itself (table below).

## Generated files

| Template | Writes | Picked up by |
| --- | --- | --- |
| `niri-colors.kdl` | `niri/local/colors.kdl` | niri's live config reload |
| `waybar-colors.css`, `waybar-config.jsonc` | `waybar/colors.css`, `waybar/config.jsonc` | waybar restart (GTK hook) |
| `swaync-colors.css` | `swaync/colors.css` | swaync restart (GTK hook) |
| `gtk-colors.css` | `gtk-3.0/gtk.css`, `gtk-4.0/gtk.css` | GTK hook, see below |
| `gtklock-config.ini`, `gtklock-colors.css` | `gtklock/config.ini`, `gtklock/colors.css` | next lock |
| `fuzzel.ini` | `fuzzel/fuzzel.ini` | next launch |
| `starship.toml` | `starship/starship.toml` | next prompt |
| `fish-colors.fish` | `fish/conf.d/matugen-colors.fish` | new shells |
| `alacritty-colors.toml` | `alacritty/matugen.toml` | Alacritty's live reload of imports |
| `swayosd-style.css` | `swayosd/style.css` | its own hook restarts `swayosd-server` |
| `zed-theme.json` | `zed/themes/matugen-theme.json` | Zed's `matugen` theme |

> [!IMPORTANT]
> These files are overwritten on every wallpaper change. To change one, edit its template in `matugen/templates/`, not the file itself — that includes `waybar/config.jsonc`, `fuzzel/fuzzel.ini`, `starship/starship.toml` and `gtklock/config.ini`, which hold settings besides colors.

Templates only read matugen's own roles (`primary`, `secondary`, `tertiary`, `error` and their containers), with no custom colors or adjustments. The one exception is the `syntax` block of `zed-theme.json`, which pins a Monokai-style hue per token type so code stays readable on any wallpaper.

## GTK apps

GTK reads `gtk.css` only at startup, so the `gtk4` template's `post_hook` restarts waybar, swaync (through `systemctl --user`), nautilus and `protonvpn-app` after each change. ProtonVPN also needs it because it doesn't reliably re-register its tray icon after waybar restarts; it comes back with `--start-minimized` so its window doesn't open.

## Committing a new theme

Since the generated files live in the repo, a wallpaper change shows up in `git status` as a batch of modified color files. Commit them together, e.g. `style(matugen): regenerate color scheme for new wallpaper`.

One file needs a fix first: `gtklock/config.ini`'s `background=` is the absolute path of the picked image (`{{image}}`), which a fresh install won't have. Copy the image to [`assets/wallpaper.jpg`](../assets) if it's the new default, and point `background=` at `~/Projects/dotfiles/assets/wallpaper.jpg` (written out as an absolute path) before committing.
