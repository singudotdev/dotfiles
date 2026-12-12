#!/bin/bash
set -euo pipefail

# ============================================================
# Fedora KDE Setup Script
# ============================================================
# Turns a fresh Fedora KDE install into a copy of my desktop. Run it as your
# normal user, inside a Plasma session. Safe to run again.

echo "=== Fedora KDE Setup Script ==="

# ============================================================
# Configuration - edit these to change what gets installed/linked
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
    neochat                                              # Element instead
    'libreoffice-*'
)

# Flatpak applications (Flathub app IDs)
FLATPAKS=(
    com.protonvpn.www me.proton.Mail me.proton.Pass
    org.onlyoffice.desktopeditors
    im.riot.Riot                                         # Element (Matrix)
    com.stremio.Stremio com.vysp3r.ProtonPlus
)

# Flatpak applications from Fedora's own remote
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

GIT_NAME="singudotdev"   # the email is asked for, if none is set

# ============================================================
# Pre-flight checks
# ============================================================
if [[ $EUID -eq 0 ]]; then
    echo "ERROR: Do not run this script as root. Run as your normal user."
    exit 1
fi

if ! grep -q '^ID=fedora$' /etc/os-release; then
    echo "ERROR: This script is intended for Fedora only."
    exit 1
fi

if [[ "${XDG_CURRENT_DESKTOP:-}" != *KDE* ]]; then
    echo "ERROR: Run this inside a Plasma session."
    exit 1
fi

read -rp "This script will install and remove packages, change the look and login screen, link dotfiles and reboot. Continue? (y/n): " confirm
[[ "$confirm" =~ ^[yY]$ ]] || { echo "Cancelled."; exit 0; }

# ============================================================
# Helpers
# ============================================================
log()  { echo -e "\033[1;34m[INFO]\033[0m  $*"; }
ok()   { echo -e "\033[1;32m[OK]\033[0m    $*"; }
warn() { echo -e "\033[1;33m[WARN]\033[0m  $*"; }
fail() { echo -e "\033[1;31m[ERR]\033[0m   $*" >&2; exit 1; }
step() { echo ""; log "── $1 ──"; }

# kde_set FILE GROUP KEY VALUE
kde_set() { kwriteconfig6 --file "$1" --group "$2" --key "$3" "$4"; }

# copy_new SOURCE TARGET: copy a directory, unless it is already there
copy_new() {
    [ -e "$2" ] && return 0
    mkdir -p "$(dirname "$2")"
    cp -a "$1" "$2"
}

# link_replace SOURCE TARGET: symlink it, keeping a backup of what was there
link_replace() {
    local source="$1" target="$2"

    [ "$(readlink -f "$target")" = "$(readlink -f "$source")" ] && return 0

    if [ -e "$target" ] || [ -L "$target" ]; then
        mv "$target" "${target}.bak.$(date +%Y%m%d_%H%M%S)"
        log "Backed up existing $target"
    fi

    mkdir -p "$(dirname "$target")"
    ln -s "$source" "$target"
    ok "Linked $target -> $source"
}

USER_HOME="$HOME"
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SHARE="${USER_HOME}/.local/share"

# downloads go here, removed even if a step fails
TMPDIR="$(mktemp -d)"
export TMPDIR
trap 'rm -rf "$TMPDIR"' EXIT

sudo -v

# ============================================================
# 1. Repositories
# ============================================================
step "Adding repositories"
FEDORA_RELEASE="$(rpm -E %fedora)"
if ! rpm -q rpmfusion-free-release rpmfusion-nonfree-release >/dev/null 2>&1; then
    sudo dnf install -y \
        "https://mirrors.rpmfusion.org/free/fedora/rpmfusion-free-release-${FEDORA_RELEASE}.noarch.rpm" \
        "https://mirrors.rpmfusion.org/nonfree/fedora/rpmfusion-nonfree-release-${FEDORA_RELEASE}.noarch.rpm" \
        || fail "Could not add RPM Fusion"
fi
if [ ! -f /etc/yum.repos.d/brave-browser.repo ]; then
    sudo dnf config-manager addrepo --from-repofile=https://brave-browser-rpm-release.s3.brave.com/brave-browser.repo \
        || fail "Could not add Brave's repository"
fi
if [ ! -f /etc/yum.repos.d/gh-cli.repo ]; then
    sudo dnf config-manager addrepo --from-repofile=https://cli.github.com/packages/rpm/gh-cli.repo \
        || fail "Could not add GitHub CLI's repository"
fi
ok "Repositories added"

# ============================================================
# 2. Package install
# ============================================================
step "Installing packages"
sudo dnf install -y "${PACKAGES[@]}" "${RPMFUSION_PACKAGES[@]}" || fail "Package installation failed"
ok "Packages installed"

# ============================================================
# 3. Remove unwanted packages
# ============================================================
step "Removing unwanted packages"
mapfile -t installed < <(rpm -qa --qf '%{NAME}\n' "${REMOVE_PACKAGES[@]}")
if [ "${#installed[@]}" -gt 0 ]; then
    # no -y: dnf shows everything it is about to remove and asks first
    sudo dnf remove "${installed[@]}" || warn "Nothing removed"
else
    ok "No unwanted packages installed"
fi

# ============================================================
# 4. Flatpaks
# ============================================================
step "Installing Flatpak applications"
sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
sudo flatpak install -y --noninteractive flathub "${FLATPAKS[@]}" || warn "Failed to install some Flathub apps"
sudo flatpak install -y --noninteractive fedora "${FEDORA_FLATPAKS[@]}" || warn "Failed to install some Fedora flatpaks"
# Element keeps its encryption key in KWallet, which its sandbox cannot reach
flatpak override --user --talk-name=org.kde.kwalletd6 im.riot.Riot || warn "Element will not reach KWallet"
ok "Flatpaks processed"

# ============================================================
# 5. Claude Code, Zed, Starship and font (not packaged by Fedora)
# ============================================================
step "Installing Claude Code"
if command -v claude >/dev/null || [ -x "${USER_HOME}/.local/bin/claude" ]; then
    log "Claude Code already installed, skipping"
else
    curl -fsSL https://claude.ai/install.sh | bash || warn "Claude Code install failed"
fi

step "Installing Zed"
if [ -x "${USER_HOME}/.local/zed.app/bin/zed" ]; then
    log "Zed already installed, skipping"
else
    curl -fsSL https://zed.dev/install.sh | sh || warn "Zed install failed"
fi

step "Installing Starship"
if command -v starship >/dev/null; then
    log "Starship already installed, skipping"
else
    curl -fsSL https://starship.rs/install.sh | sh -s -- --yes || warn "Starship install failed"
fi

step "Installing Hack Nerd Font"
if fc-list | grep -q 'Hack Nerd Font'; then
    log "Hack Nerd Font already installed, skipping"
else
    font_zip="$(mktemp --suffix=.zip)"
    if curl -fsSL -o "$font_zip" https://github.com/ryanoasis/nerd-fonts/releases/latest/download/Hack.zip; then
        mkdir -p "$SHARE/fonts/HackNerdFont"
        unzip -oq "$font_zip" -d "$SHARE/fonts/HackNerdFont"
        fc-cache -f
        ok "Font installed"
    else
        warn "Font download failed"
    fi
fi

# ============================================================
# 6. Themes and KWin add-ons (KDE Store)
# ============================================================
step "Installing themes"
downloads="$(mktemp -d)"
python3 -I "$DOTFILES_DIR/fetch-themes.py" "$downloads" \
    || fail "Some downloads failed, see above. Fix fetch-themes.py and run again."

mkdir -p "$SHARE/color-schemes"
cp "$downloads"/colors/*.colors "$SHARE/color-schemes/"
copy_new "$downloads/plasma/Dracula" "$SHARE/plasma/desktoptheme/Dracula"
copy_new "$downloads/lookandfeel/Dracula" "$SHARE/plasma/look-and-feel/Dracula"
copy_new "$downloads/icons/dracula-icons-circle" "$SHARE/icons/dracula-icons-circle"
copy_new "$downloads/cursors/Dracula-cursors" "${USER_HOME}/.icons/Dracula-cursors"
copy_new "$downloads/geometry/kwin4_effect_geometry_change" "$SHARE/kwin/effects/kwin4_effect_geometry_change"
copy_new "$downloads/karousel/karousel" "$SHARE/kwin/scripts/karousel"
ok "Themes installed"

# ============================================================
# 7. Login screen
# ============================================================
step "Configuring the login screen"
SDDM_THEME=/usr/share/sddm/themes/Dracula-Plasma6
[ -d "$SDDM_THEME" ] || sudo cp -r --no-preserve=ownership "$downloads/sddm/Dracula-Plasma6" "$SDDM_THEME"
# Plasma 6.8 removed a component the theme uses (see docs/login-screen.md)
sudo install -m 644 "$DOTFILES_DIR/sddm/VirtualKeyboardLoader.qml" "$SDDM_THEME/components/"
printf '[General]\nshowClock=true\ntype=image\n' | sudo tee "$SDDM_THEME/theme.conf.user" >/dev/null
sudo mkdir -p /etc/sddm.conf.d
sudo kwriteconfig6 --file /etc/sddm.conf.d/kde_settings.conf --group Theme --key Current Dracula-Plasma6
# newer Fedora releases use another login manager by default
sudo systemctl enable --force sddm.service
ok "Login screen configured"

# ============================================================
# 8. Dotfile symlinks
# ============================================================
step "Linking dotfiles"
# fish keeps its universal variables next to its config: take them along
if [ -f "${USER_HOME}/.config/fish/fish_variables" ] && [ ! -e "$DOTFILES_DIR/config/fish/fish_variables" ]; then
    cp "${USER_HOME}/.config/fish/fish_variables" "$DOTFILES_DIR/config/fish/"
fi

for entry in "${DOTFILE_LINKS[@]}"; do
    IFS=':' read -r source_path target_path <<< "$entry"
    link_replace "${DOTFILES_DIR}/${source_path}" "${USER_HOME}/${target_path}"
done

# ============================================================
# 9. Look
# ============================================================
step "Applying the Dracula look"
plasma-apply-lookandfeel --apply Dracula
# the global theme asks for things I do not use (Kvantum, candy icons)
kde_set kdeglobals KDE widgetStyle Breeze
plasma-apply-colorscheme DraculaPurple
plasma-apply-desktoptheme Dracula
plasma-apply-cursortheme Dracula-cursors
/usr/libexec/plasma-changeicons dracula-icons-circle
kde_set ksplashrc KSplash Theme Dracula
plasma-apply-wallpaperimage /usr/share/wallpapers/Mountain/
ok "Look applied"

# ============================================================
# 10. Settings
# ============================================================
step "Applying settings"
kde_set konsolerc "Desktop Entry" DefaultProfile Dracula.profile
kde_set kdeglobals "KFileDialog Settings" "Show hidden files" true
kde_set kdeglobals General BrowserApplication brave-origin.desktop
xdg-settings set default-web-browser brave-origin.desktop
kde_set kiorc Confirmations ConfirmDelete false

# natural scrolling: KWin saves it per device, so it works with any touchpad
for device in $(busctl --user tree --list org.kde.KWin | grep '/InputDevice/event'); do
    [ "$(busctl --user get-property org.kde.KWin "$device" org.kde.KWin.InputDevice touchpad)" = "b true" ] || continue
    busctl --user set-property org.kde.KWin "$device" org.kde.KWin.InputDevice naturalScroll b true
done

[ "$(getent passwd "$USER" | cut -d: -f7)" = /usr/bin/fish ] || sudo usermod -s /usr/bin/fish "$USER"
ok "Settings applied"

# ============================================================
# 11. Git config
# ============================================================
step "Configuring Git"
git config --global user.name >/dev/null || git config --global user.name "$GIT_NAME"
if ! git config --global user.email >/dev/null; then
    read -rp "Email for git commits (empty to skip): " git_email || git_email=""
    [ -z "$git_email" ] || git config --global user.email "$git_email"
fi
ok "Git configured"

# ============================================================
# 12. Brave
# ============================================================
step "Configuring Brave"
# Dracula theme, and the system's window frame so Brave gets the border.
# Brave installs the theme by itself the next time it starts.
if pgrep -f /opt/brave.com/brave-origin/brave >/dev/null; then
    warn "Brave is open, skipped. Close it and run this script again."
else
    python3 -I - "${USER_HOME}/.config/BraveSoftware/Brave-Origin" <<'PYTHON'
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
    ok "Brave configured"
fi

# ============================================================
# 13. Keys, desktops and tiling
# ============================================================
step "Setting up keys, desktops and tiling"
kde_set kwinrc Plugins kwin4_effect_geometry_changeEnabled true
"$DOTFILES_DIR/apply.py" || fail "apply.py failed"
ok "Keys and tiling set up"

# ============================================================
# Done
# ============================================================
echo ""
ok "Setup complete!"
log "After rebooting, sign in: claude, gh auth login, Zed (Copilot), Proton apps, Steam."

echo ""
warn "Rebooting in 5 seconds... (Ctrl+C to cancel)"
sleep 5
sudo reboot
