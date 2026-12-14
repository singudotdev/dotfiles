#!/bin/bash
# Moves an existing Arch clone to the layout where everything for Arch lives in
# arch/. Run it from inside the clone (see README.md). Safe to run again.
set -euo pipefail

# directories that used to be at the top of the repo
OLD_DIRS=(
    alacritty assets autostart bottom cliphist docs fetch fish fuzzel gtk-3.0
    gtk-4.0 gtklock matugen niri scripts starship swaync swayosd waybar zed
)

log()  { echo -e "\033[1;34m[INFO]\033[0m  $*"; }
warn() { echo -e "\033[1;33m[WARN]\033[0m  $*"; }
fail() { echo -e "\033[1;31m[ERR]\033[0m   $*" >&2; exit 1; }

# pull the new layout, keeping local changes (matugen rewrites tracked files)
update_repo() {
    local stashed=no
    git fetch --quiet
    git cat-file -e '@{upstream}:arch/init.sh' 2>/dev/null || fail "The upstream branch has no arch/ folder."
    if ! git diff --quiet HEAD; then
        git stash push --quiet -m "arch migration"
        stashed=yes
        log "Set local changes aside"
    fi
    if ! git merge --quiet --ff-only '@{upstream}'; then
        [ "$stashed" = no ] || git stash pop --quiet
        fail "This clone has its own commits. Rebase them onto the upstream branch first."
    fi
    if [ "$stashed" = yes ]; then
        if git stash pop --quiet; then
            log "Local changes restored in their new place"
            git diff --quiet HEAD -- common || warn "Some of them are in common/, which Fedora uses too: check before committing"
        else
            warn "Some local changes conflict: resolve them (git status), they are also kept in 'git stash list'"
        fi
    fi
}

# files git does not track (fish_variables, generated themes) stay behind
move_leftovers() {
    local dir file target
    for dir in "${OLD_DIRS[@]}"; do
        [ -d "$dir" ] && [ ! -L "$dir" ] || continue
        while IFS= read -r -d '' file; do
            target="arch/$file"
            if [ -e "$target" ] || [ -L "$target" ]; then
                warn "Left $file in place: $target already exists"
            else
                mkdir -p "$(dirname "$target")"
                mv "$file" "$target"
                log "Moved $file to $target"
            fi
        done < <(find "$dir" ! -type d -print0)
        find "$dir" -depth -type d -empty -delete
    done
}

# point the links in the home directory at their new source
relink() {
    local repo="$1" link resolved relative places=()
    for link in "$HOME/.config" "$HOME/.local/bin" "$HOME/Pictures"; do
        [ ! -d "$link" ] || places+=("$link")
    done
    [ "${#places[@]}" -gt 0 ] || return 0
    while IFS= read -r -d '' link; do
        resolved="$(readlink -m "$link")"
        [[ "$resolved" == "$repo"/* ]] || continue
        relative="${resolved#"$repo"/}"
        [[ "$relative" != arch/* && -e "$repo/arch/$relative" ]] || continue
        ln -sfn "$repo/arch/$relative" "$link"
        log "Relinked $link"
    done < <(find -H "${places[@]}" -maxdepth 3 -type l -print0)
}

main() {
    local repo
    repo="$(git rev-parse --show-toplevel 2>/dev/null)" || fail "Run this from inside the dotfiles clone."
    repo="$(readlink -f "$repo")"
    cd "$repo"
    update_repo
    [ -f arch/init.sh ] || fail "arch/ is missing after the update."
    move_leftovers
    relink "$repo"
    echo
    log "Done. Log out and back in so everything reloads."
}

main "$@"
