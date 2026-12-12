[← dotfiles](../README.md)

# Common files

Configs that are the same on [Arch](../arch/README.md) and [Fedora](../fedora/README.md). Change them here and both get the change.

| File | What it is |
| --- | --- |
| [`alacritty/base.toml`](./alacritty/base.toml) | Font, window, cursor and key bindings. Each distro's `alacritty.toml` imports it and adds its colours |
| [`fish/config.fish`](./fish/config.fish) | Shell startup |
| [`fish/functions/cat.fish`](./fish/functions/cat.fish), [`lcat.fish`](./fish/functions/lcat.fish) | `cat` as `bat`, and the plain one |
| [`fish/functions/ll.fish`](./fish/functions/ll.fish) | `ll` as a detailed, git-aware `eza` listing |
| [`zed/keymap.json`](./zed/keymap.json) | Zed key bindings |

## How sharing works

Each distro folder has, where the file would be, a **relative link** to the one here:

```text
arch/zed/keymap.json          -> ../../common/zed/keymap.json
fedora/config/zed/keymap.json -> ../../../common/zed/keymap.json
```

So the setup scripts link their own folders into `$HOME` and never need to know what is shared.

To share another file, move it here and put the links back:

```bash
git mv arch/path/to/file common/path/to/file
ln -sr common/path/to/file arch/path/to/file
ln -sr common/path/to/file fedora/config/path/to/file
```

To make a shared file differ on one distro, replace its link with a real copy. If an app does that by itself when saving, `git status` shows it as a type change.
