[← Docs](./README.md) · [README](../README.md)

# `migrate.sh`

For machines set up before everything for Arch moved into `arch/`. Run it once from inside the clone, instead of `git pull`:

```bash
git fetch
git show origin/main:arch/migrate.sh | bash
```

Then log out and back in.

## What it does

1. **Updates the clone**, fast-forward only. Local changes, such as the colours matugen regenerates, are stashed first and restored in their new place. A change to a file that is now shared lands in [`common/`](../../common/README.md), which Fedora uses too: check `git status` before committing it.
2. **Moves untracked files** (`fish_variables` and the like) from the old folders into `arch/`, without overwriting anything.
3. **Repoints the links** to the repo under `~/.config`, `~/.local/bin` and `~/Pictures`.

A plain `git pull` would refuse to run with local changes, and would leave the links broken.

If the clone has its own commits, the script stops without changing anything: rebase them first. Running it again is safe.
