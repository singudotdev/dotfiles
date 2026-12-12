#!/bin/bash
set -euo pipefail

# ============================================================
# Fedora KDE Setup Script
# ============================================================
# Turns a fresh Fedora KDE install into a copy of my desktop. Run it as your
# normal user, inside a Plasma session. See docs/init.md.

KDE_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
STAMP="$(date +%Y%m%d-%H%M%S)"

# ============================================================
# Configuration - edit these to change what gets installed
# ============================================================

PACKAGES=(
    alacritty fish tmux                                  # terminal/shell
    eza bat fastfetch jq yq curl unzip                   # CLI utils
    git gh vim-enhanced                                  # dev tools
    brave-origin                                         # browser (Brave's repo)
    sddm                                                 # login screen
    python3-dbus kdialog qt6-qttools aurorae             # needed by apply.py
    flatpak
    plasma-workspace-wallpapers                          # the wallpaper set below
)

# From RPM Fusion: Steam, codecs and the Intel video drivers
RPMFUSION_PACKAGES=(
    steam
    libavcodec-freeworld libheif-freeworld
    gstreamer1-plugins-bad-freeworld gstreamer1-plugins-ugly vlc-plugins-freeworld
    intel-media-driver libva-intel-driver
)

# Apps that come with Fedora KDE and that I uninstall
REMOVE_PACKAGES=(
    kmines kpat kmouth kamoso dragon elisa-player kolourpaint
    kmail kmail-account-wizard kontact korganizer kaddressbook ktnef
    pim-sieve-editor pim-data-exporter akonadi-import-wizard kdepim-addons
    'libreoffice-*'
)

FLATHUB_APPS=(
    com.protonvpn.www me.proton.Mail me.proton.Pass
    org.onlyoffice.desktopeditors
    com.stremio.Stremio com.vysp3r.ProtonPlus
)

FEDORA_FLATPAKS=(
    org.gimp.GIMP
)

# Dotfiles to symlink, one per line: "path in this folder:target under $HOME"
DOTFILE_LINKS=(
    "config/alacritty:.config/alacritty"
    "config/bat:.config/bat"
    "config/eza:.config/eza"
    "config/fish:.config/fish"
    "config/tmux:.config/tmux"
    "config/zed:.config/zed"
    "config/starship.toml:.config/starship.toml"
    "config/autostart/com.protonvpn.www.desktop:.config/autostart/com.protonvpn.www.desktop"
    "konsole/Dracula.profile:.local/share/konsole/Dracula.profile"
    "konsole/Dracula.colorscheme:.local/share/konsole/Dracula.colorscheme"
)

# ============================================================
# Steps
# ============================================================

step() { printf '\n=== %s ===\n' "$1"; }

preflight() {
    [ "$EUID" -ne 0 ] || { echo "Run this as your normal user, not root."; exit 1; }
    grep -q '^ID=fedora$' /etc/os-release || { echo "This script is for Fedora only."; exit 1; }
    [[ "${XDG_CURRENT_DESKTOP:-}" == *KDE* ]] || { echo "Run this inside a Plasma session."; exit 1; }
    sudo -v
}

add_repos() {
    local release
    release="$(rpm -E %fedora)"
    if ! rpm -q rpmfusion-free-release rpmfusion-nonfree-release >/dev/null 2>&1; then
        sudo dnf install -y \
            "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${release}.noarch.rpm" \
            "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${release}.noarch.rpm"
    fi
    [ -f /etc/yum.repos.d/brave-browser.repo ] ||
        sudo dnf config-manager addrepo --from-repofile=https://brave-browser-rpm-release.s3.brave.com/brave-browser.repo
    [ -f /etc/yum.repos.d/gh-cli.repo ] ||
        sudo dnf config-manager addrepo --from-repofile=https://cli.github.com/packages/rpm/gh-cli.repo
}

install_packages() {
    sudo dnf install -y "${PACKAGES[@]}" "${RPMFUSION_PACKAGES[@]}"
}

remove_packages() {
    local installed
    mapfile -t installed < <(rpm -qa --qf '%{NAME}\n' "${REMOVE_PACKAGES[@]}")
    # no -y: dnf shows everything it is about to remove and asks first
    [ "${#installed[@]}" -eq 0 ] || sudo dnf remove "${installed[@]}" || echo "Nothing removed."
}

install_flatpaks() {
    sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
    sudo flatpak install -y --noninteractive flathub "${FLATHUB_APPS[@]}"
    sudo flatpak install -y --noninteractive fedora "${FEDORA_FLATPAKS[@]}"
}

# Zed, starship, Claude Code and the font are not packaged by Fedora
install_extras() {
    command -v claude >/dev/null || [ -x "$HOME/.local/bin/claude" ] ||
        curl -fsSL https://claude.ai/install.sh | bash
    [ -x "$HOME/.local/zed.app/bin/zed" ] || curl -fsSL https://zed.dev/install.sh | sh
    command -v starship >/dev/null || curl -fsSL https://starship.rs/install.sh | sh -s -- --yes
    if ! fc-list | grep -q 'Hack Nerd Font'; then
        local zip
        zip="$(mktemp --suffix=.zip)"
        curl -fsSL -o "$zip" https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Hack.zip
        mkdir -p "$HOME/.local/share/fonts/HackNerdFont"
        unzip -oq "$zip" -d "$HOME/.local/share/fonts/HackNerdFont"
        fc-cache -f
    fi
}

# copy_new SOURCE TARGET: copy a directory, unless it is already there
copy_new() {
    [ -e "$2" ] && return 0
    mkdir -p "$(dirname "$2")"
    cp -a "$1" "$2"
}

# install_themes DIRECTORY: everything that goes into the home directory
install_themes() {
    local from="$1" share="$HOME/.local/share"
    mkdir -p "$share/color-schemes"
    cp "$from"/colors/*.colors "$share/color-schemes/"
    copy_new "$from/plasma/Dracula" "$share/plasma/desktoptheme/Dracula"
    copy_new "$from/lookandfeel/Dracula" "$share/plasma/look-and-feel/Dracula"
    copy_new "$from/icons/dracula-icons-circle" "$share/icons/dracula-icons-circle"
    copy_new "$from/cursors/Dracula-cursors" "$HOME/.icons/Dracula-cursors"
    copy_new "$from/geometry/kwin4_effect_geometry_change" "$share/kwin/effects/kwin4_effect_geometry_change"
    copy_new "$from/karousel/karousel" "$share/kwin/scripts/karousel"
}

# install_login_screen DIRECTORY
install_login_screen() {
    local theme=/usr/share/sddm/themes/Dracula-Plasma6
    [ -d "$theme" ] || sudo cp -r --no-preserve=ownership "$1/sddm/Dracula-Plasma6" "$theme"
    # Plasma 6.8 removed a component the theme uses (see docs/login-screen.md)
    sudo install -m 644 "$KDE_DIR/sddm/VirtualKeyboardLoader.qml" "$theme/components/"
    printf '[General]\nshowClock=true\ntype=image\n' | sudo tee "$theme/theme.conf.user" >/dev/null
    sudo mkdir -p /etc/sddm.conf.d
    sudo kwriteconfig6 --file /etc/sddm.conf.d/kde_settings.conf --group Theme --key Current Dracula-Plasma6
    # newer Fedora releases use another login manager by default
    sudo systemctl enable --force sddm.service
}

# link_replace SOURCE TARGET: symlink it, keeping a backup of what was there
link_replace() {
    local source="$1" target="$2" backup
    [ "$(readlink -f "$target")" = "$(readlink -f "$source")" ] && return 0
    if [ -e "$target" ] || [ -L "$target" ]; then
        backup="$HOME/.config/kde-init-backup-$STAMP/${target#"$HOME"/}"
        mkdir -p "$(dirname "$backup")"
        mv "$target" "$backup"
    fi
    mkdir -p "$(dirname "$target")"
    ln -s "$source" "$target"
}

link_dotfiles() {
    local entry source_path target_path
    # fish keeps its universal variables next to its config: take them along
    local variables="$HOME/.config/fish/fish_variables"
    if [ -f "$variables" ] && [ ! -e "$KDE_DIR/config/fish/fish_variables" ]; then
        cp "$variables" "$KDE_DIR/config/fish/"
    fi
    for entry in "${DOTFILE_LINKS[@]}"; do
        IFS=':' read -r source_path target_path <<< "$entry"
        link_replace "$KDE_DIR/$source_path" "$HOME/$target_path"
    done
}

kde_set() { # FILE GROUP KEY VALUE
    kwriteconfig6 --file "$1" --group "$2" --key "$3" "$4"
}

apply_look() {
    plasma-apply-lookandfeel --apply Dracula
    # the global theme asks for things I do not use (Kvantum, candy icons)
    kde_set kdeglobals KDE widgetStyle Breeze
    plasma-apply-colorscheme DraculaPurple
    plasma-apply-desktoptheme Dracula
    plasma-apply-cursortheme Dracula-cursors
    /usr/libexec/plasma-changeicons dracula-icons-circle
    kde_set ksplashrc KSplash Theme Dracula
    plasma-apply-wallpaperimage /usr/share/wallpapers/Mountain/
}

# KWin saves this per device, so it works with any touchpad
natural_scrolling() {
    local device
    for device in $(busctl --user tree --list org.kde.KWin | grep '/InputDevice/event'); do
        [ "$(busctl --user get-property org.kde.KWin "$device" org.kde.KWin.InputDevice touchpad)" = "b true" ] ||
            continue
        busctl --user set-property org.kde.KWin "$device" org.kde.KWin.InputDevice naturalScroll b true
    done
}

setup_git() {
    local email
    git config --global user.name >/dev/null || git config --global user.name singudotdev
    git config --global user.email >/dev/null && return 0
    read -rp "Email for git commits (empty to skip): " email
    [ -z "$email" ] || git config --global user.email "$email"
}

apply_settings() {
    kde_set konsolerc "Desktop Entry" DefaultProfile Dracula.profile
    kde_set kdeglobals "KFileDialog Settings" "Show hidden files" true
    kde_set kdeglobals General BrowserApplication brave-origin.desktop
    xdg-settings set default-web-browser brave-origin.desktop
    kde_set kiorc Confirmations ConfirmDelete false
    natural_scrolling
    setup_git
    [ "$(getent passwd "$USER" | cut -d: -f7)" = /usr/bin/fish ] || sudo usermod -s /usr/bin/fish "$USER"
}

# Dracula theme, and the system's window frame so Brave gets the border.
# Brave installs the theme by itself the next time it starts.
setup_brave() {
    if pgrep -f /opt/brave.com/brave-origin/brave >/dev/null; then
        echo "Brave is open, skipped. Close it and run: bash -c 'source $KDE_DIR/init.sh && setup_brave'"
        return 0
    fi
    python3 -I - "$HOME/.config/BraveSoftware/Brave-Origin" <<'PYTHON'
import json, sys
from pathlib import Path

profile = Path(sys.argv[1])
theme = profile / "External Extensions/gfapcejdoghpoidkfodoiiffaaibpaem.json"
theme.parent.mkdir(parents=True, exist_ok=True)
theme.write_text(json.dumps({"external_update_url": "https://clients2.google.com/service/update2/crx"}))

preferences = profile / "Default/Preferences"
preferences.parent.mkdir(exist_ok=True)
data = json.loads(preferences.read_text()) if preferences.exists() else {}
data.setdefault("browser", {})["custom_chrome_frame"] = False  # "Use system title bar and borders"
preferences.write_text(json.dumps(data))
PYTHON
}

apply_niri_behaviour() {
    kde_set kwinrc Plugins kwin4_effect_geometry_changeEnabled true
    "$KDE_DIR/apply.py"
}

main() {
    preflight
    # downloads go here, removed even if a step fails
    TMPDIR="$(mktemp -d)"
    export TMPDIR
    trap 'rm -rf "$TMPDIR"' EXIT
    step "Repositories";   add_repos
    step "Packages";       install_packages
    step "Removing apps";  remove_packages
    step "Flatpak apps";   install_flatpaks
    step "Outside dnf";    install_extras

    step "Themes"
    local downloads
    downloads="$(mktemp -d)"
    python3 -I "$KDE_DIR/fetch-themes.py" "$downloads" ||
        { echo "Some downloads failed, see above. Fix fetch-themes.py and run again."; exit 1; }
    install_themes "$downloads"
    install_login_screen "$downloads"

    step "Linking dotfiles"; link_dotfiles
    step "Look";           apply_look
    step "Settings";       apply_settings
    step "Brave";          setup_brave
    step "Keys, desktops and tiling"; apply_niri_behaviour

    cat <<'MANUAL'

Done. Still to do by hand:
  1. Reboot
  2. Sign in: gh auth login, Zed (Copilot), Proton apps, Steam
MANUAL
}

# can be sourced to run single steps
[[ "${BASH_SOURCE[0]}" != "$0" ]] || main "$@"
