[← Docs](./README.md) · [README](../README.md)

# Window border

Like niri's focus ring: 1 px in `#bd93f9` around the active window and `#6272a4` around the others. `apply.py` installs [`NiriRing`](../NiriRing), a window decoration theme that has no title bar, only that border. It uses KDE's own Aurorae engine.

KWin can only draw it around windows that let it decorate them:

- **Alacritty:** no `decorations = "None"`. Only the [Arch `alacritty.toml`](../../arch/alacritty/alacritty.toml) sets it, for niri.
- **Zed:** `"window_decorations": "server"` in `settings.json`.
- **Brave:** **Use system title bar and borders** in `brave://settings/appearance`.

`init.sh` sets all three.

Without title bars, drag windows while holding `Mod`, and close them with `Mod+Q`. To change the colours edit `NiriRing/decoration.svg` and run `apply.py` again. To go back, pick another theme in **System Settings → Colors & Themes → Window Decorations**.
