#!/bin/bash
set -euo pipefail

# ============================================================
# Arch Linux Setup Script
# ============================================================
# Run once, right after a fresh archinstall. Not meant to be re-run.

echo "=== Arch Linux Setup Script ==="

# ============================================================
# Configuration - edit these to change what gets installed/linked
# ============================================================

PACKAGES=(
    base-devel man-db                                    # build tooling, man pages
    eza bat bottom fastfetch jq yq cloudflare-speed-cli  # CLI utils
    alacritty starship fish                              # terminal/shell
    git vim zed shellcheck                               # dev tools
    rustup                                               # Rust toolchain manager
    element-desktop telegram-desktop                     # Matrix / Telegram clients
    flatpak                                              # Flatseal comes from Flathub below
    lib32-nvidia-utils steam                             # gaming
    podman                                               # containers
    gnome-keyring proton-vpn-gtk-app                     # secrets, VPN
    ttf-hack-nerd ttf-input-nerd                         # fonts
    tela-circle-icon-theme-dracula                       # icon theme
    waybar fuzzel cliphist swaync gtklock swaybg zenity  # niri desktop shell pieces
    xwayland-satellite                                   # XWayland Support
    polkit-gnome                                         # polkit authentication agent (GUI prompts)
    swayosd playerctl wl-clipboard                       # OSD, media keys, clipboard
    pavucontrol                                          # PulseAudio/PipeWire mixer GUI
    matugen                                              # wallpaper-driven color scheme generation
    bluez-utils blueman                                  # bluetoothctl, GUI bluetooth manager
)

# Packages archinstall/niri pull in that duplicate what's above; removed at the end
REDUNDANT_PACKAGES=(
    mako                                                 # superseded by swaync
    swaylock                                             # superseded by gtklock
    nano                                                 # EDITOR is zed, vim as fallback
    htop                                                 # superseded by bottom (btm)
)

# Flatpak applications (Flathub app IDs)
FLATPAKS=(
    com.github.tchx84.Flatseal
    org.kde.kalk
    com.vysp3r.ProtonPlus
)

# AUR packages to build and install with makepkg (no AUR helper required)
AUR_PACKAGES=(
    brave-origin-bin
)

# Crates to install with `cargo install` once rustup is set up
CARGO_PACKAGES=(
    cargo-binstall
    cargo-clean-recursive
)

# Dotfiles to symlink, one per line: "path in this folder:target under $HOME"
DOTFILE_LINKS=(
    "bottom/bottom.toml:.config/bottom/bottom.toml"
    "fish:.config/fish"
    "alacritty:.config/alacritty"
    "niri:.config/niri"
    "waybar:.config/waybar"
    "fuzzel:.config/fuzzel"
    "swaync:.config/swaync"
    "swayosd:.config/swayosd"
    "gtklock:.config/gtklock"
    "gtk-3.0/settings.ini:.config/gtk-3.0/settings.ini"
    "gtk-3.0/gtk.css:.config/gtk-3.0/gtk.css"
    "gtk-4.0/settings.ini:.config/gtk-4.0/settings.ini"
    "gtk-4.0/gtk.css:.config/gtk-4.0/gtk.css"
    "matugen:.config/matugen"
    "zed:.config/zed"
    "starship/starship.toml:.config/starship.toml"
    "fetch:.config/fetch"
    "autostart:.config/autostart"
    "cliphist/config:.config/cliphist/config"
    "assets/taskbar-icon.png:Pictures/logos/taskbar-icon.png"
    "assets/taskbar-icon-grey.png:Pictures/logos/taskbar-icon-grey.png"
    "assets/wallpaper.jpg:Pictures/wallpaper.jpg"
    "scripts/upgrade-aur.sh:.local/bin/upgrade-aur"
    "scripts/clean-pkgs.sh:.local/bin/clean-pkgs"
    "scripts/powermenu.sh:.local/bin/powermenu"
    "scripts/lock.sh:.local/bin/lock"
    "scripts/clipboard-picker.sh:.local/bin/clipboard-picker"
    "scripts/clipboard-clear.sh:.local/bin/clipboard-clear"
    "scripts/clipboard-store-image.sh:.local/bin/clipboard-store-image"
    "scripts/workspace-rename.sh:.local/bin/workspace-rename"
    "scripts/wallpaper.sh:.local/bin/wallpaper"
    "scripts/gpu-status.sh:.local/bin/gpu-status"
    "scripts/cpu-status.sh:.local/bin/cpu-status"
    "scripts/element-desktop.sh:.local/bin/element-desktop"
    "scripts/audio-switch.sh:.local/bin/audio-switch"
    "scripts/bluetooth-status.sh:.local/bin/bluetooth-status"
    "scripts/network-status.sh:.local/bin/network-status"
    "scripts/btrfs-optimize.sh:.local/bin/btrfs-optimize"
    "scripts/mount-disk.sh:.local/bin/mount-disk"
)

GIT_EMAIL="contact@singu.dev"
GIT_NAME="singudotdev"

SUDO_TIMESTAMP_TIMEOUT=5   # minutes sudo remembers your password

# ============================================================
# Pre-flight checks
# ============================================================
if [[ $EUID -eq 0 ]]; then
    echo "ERROR: Do not run this script as root. Run as your normal user."
    exit 1
fi

if ! command -v pacman &>/dev/null; then
    echo "ERROR: This script is intended for Arch Linux only."
    exit 1
fi

# archinstall is expected to have already set these up.
missing=()
for pkg in niri polkit; do
    pacman -Qi "$pkg" &>/dev/null || missing+=("package '$pkg' is not installed")
done

nvidia_found="no"
for drv in nvidia nvidia-lts nvidia-open nvidia-open-lts nvidia-dkms nvidia-open-dkms; do
    pacman -Qi "$drv" &>/dev/null && nvidia_found="yes"
done
[ "$nvidia_found" = "yes" ] || missing+=("no nvidia driver package installed")

pacman-conf --repo-list 2>/dev/null | grep -qx multilib \
    || missing+=("multilib repo is not enabled in /etc/pacman.conf")

if [ "${#missing[@]}" -gt 0 ]; then
    echo "ERROR: Missing prerequisites (expected from archinstall):" >&2
    printf '  - %s\n' "${missing[@]}" >&2
    exit 1
fi

read -rp "This script will update the system, install packages, configure dotfiles, and set up services. Continue? (y/n): " confirm
[[ "$confirm" =~ ^[yY]$ ]] || { echo "Cancelled."; exit 0; }

# ============================================================
# Helpers
# ============================================================
log()  { echo -e "\033[1;34m[INFO]\033[0m  $*"; }
ok()   { echo -e "\033[1;32m[OK]\033[0m    $*"; }
warn() { echo -e "\033[1;33m[WARN]\033[0m  $*"; }
fail() { echo -e "\033[1;31m[ERR]\033[0m   $*" >&2; exit 1; }
step() { echo ""; log "── $1 ──"; }

USER_HOME="$HOME"
DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# ============================================================
# 1. System update & package install
# ============================================================
step "Updating system and installing packages"
sudo pacman -Syu --noconfirm --needed "${PACKAGES[@]}" || fail "Package installation failed"
ok "Packages installed"

# ============================================================
# 2. Rust toolchain
# ============================================================
step "Installing Rust toolchain (rustup)"
# rustup itself comes from the official repos (PACKAGES above); this only
# installs the stable toolchain. Crates installed with `cargo install` land in
# ~/.cargo/bin, which fish/conf.d/rustup.fish (linked below) adds to PATH;
# this shell needs it too.
rustup default stable || fail "Rust toolchain install failed"
ok "Rust installed"

export PATH="$HOME/.cargo/bin:$PATH"
cargo install "${CARGO_PACKAGES[@]}" || warn "Failed to install some cargo packages"
ok "Cargo packages processed"

# ============================================================
# 3. Sudoers configuration
# ============================================================
step "Configuring sudo access"

CURRENT_USER="$(whoami)"

sudo tee /etc/sudoers.d/00_"$CURRENT_USER" > /dev/null <<EOF
$CURRENT_USER ALL=(ALL) ALL
EOF
sudo chmod 440 /etc/sudoers.d/00_"$CURRENT_USER"

sudo tee /etc/sudoers.d/10_defaults > /dev/null <<EOF
Defaults timestamp_timeout=$SUDO_TIMESTAMP_TIMEOUT
Defaults log_input, log_output
Defaults logfile="/var/log/sudo.log"
EOF
sudo chmod 440 /etc/sudoers.d/10_defaults

# Validate before trusting it - a broken sudoers file can lock you out of sudo.
sudo visudo -c &>/dev/null || fail "Sudoers config is invalid, check /etc/sudoers.d/"
ok "Sudo configured"

# ============================================================
# 4. Flatpaks
# ============================================================
step "Installing Flatpak applications"
flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo

for fp in "${FLATPAKS[@]}"; do
    if flatpak list --columns=application 2>/dev/null | grep -Fxq "$fp"; then
        log "$fp already installed, skipping"
    else
        flatpak install -y flathub "$fp" || warn "Failed to install $fp"
    fi
done
ok "Flatpaks processed"

# ============================================================
# 5. AUR packages
# ============================================================
step "Installing AUR packages"
for pkg in "${AUR_PACKAGES[@]}"; do
    log "Building $pkg..."
    build_dir="/tmp/${pkg}"
    rm -rf "$build_dir"
    git clone "https://aur.archlinux.org/${pkg}.git" "$build_dir" || { warn "Failed to clone $pkg from AUR"; continue; }
    (cd "$build_dir" && makepkg -si --noconfirm --needed) || warn "Failed to install $pkg"
    rm -rf "$build_dir"
done
ok "AUR packages processed"

# ============================================================
# 6. Dotfile symlinks
# ============================================================
step "Linking dotfiles"

link_replace() {
    local source="$1" target="$2"

    if [ -e "$target" ] || [ -L "$target" ]; then
        mv "$target" "${target}.bak.$(date +%Y%m%d_%H%M%S)"
        log "Backed up existing $target"
    fi

    mkdir -p "$(dirname "$target")"
    ln -sf "$source" "$target"
    ok "Linked $target -> $source"
}

for entry in "${DOTFILE_LINKS[@]}"; do
    IFS=':' read -r source_path target_path <<< "$entry"
    link_replace "${DOTFILES_DIR}/${source_path}" "${USER_HOME}/${target_path}"
done

# Seed the wallpaper state so a fresh install starts with the repo's default
# wallpaper applied instead of scripts/wallpaper.sh's solid fallback color.
WALLPAPER_STATE="${USER_HOME}/.local/state/wallpaper"
if [ ! -f "$WALLPAPER_STATE" ]; then
    mkdir -p "$(dirname "$WALLPAPER_STATE")"
    echo "${USER_HOME}/Pictures/wallpaper.jpg" > "$WALLPAPER_STATE"
    ok "Seeded default wallpaper state"
fi

# ============================================================
# 7. GNOME Keyring
# ============================================================
step "Disabling GNOME Keyring's systemd socket"
# ly's PAM config (pam_gnome_keyring auto_start) already starts and unlocks
# the daemon at login. gnome-keyring's own systemd --user socket is also
# enabled by default and races that PAM-started instance for the same
# control directory, crashing the daemon and leaving a fresh, locked (and
# thus password-prompting) instance behind. Masking the socket leaves PAM
# as the only thing that ever starts it.
systemctl --user mask gnome-keyring-daemon.socket
ok "GNOME Keyring configured"

# ============================================================
# 8. swaync
# ============================================================
step "Enabling swaync"
# swaync is started only by its systemd --user unit (tied to
# graphical-session.target), not by niri's spawn-at-startup: with both, the
# unit's copy finds the spawned one already running, exits, and hits the
# restart limit on every login.
systemctl --user enable swaync.service
ok "swaync enabled"

# ============================================================
# 9. Bluetooth
# ============================================================
step "Disabling Bluetooth auto-enable"
if [ -f /etc/bluetooth/main.conf ]; then
    # Matches the option whether it's still commented out or already set.
    sudo sed -i 's/^#\?AutoEnable=.*/AutoEnable=false/' /etc/bluetooth/main.conf
    ok "Bluetooth configured"
else
    warn "Bluetooth not installed, skipping"
fi

# ============================================================
# 10. TPM NvPCR measurements
# ============================================================
step "Disabling TPM NvPCR measurements"
# systemd 262's NvPCR setup fails to create its TPM NV indexes ("Failed to
# initialize NvPCR index: No such file or directory"), so these units fail
# on every boot. Nothing here reads the measurements: the root LUKS volume
# is unlocked by passphrase, not TPM. Unmask them before enrolling the TPM
# with systemd-cryptenroll.
sudo systemctl mask systemd-tpm2-setup-early.service systemd-pcrproduct.service 'systemd-pcrlogin@.service'
ok "TPM NvPCR units masked"

# ============================================================
# 11. Git config
# ============================================================
step "Configuring Git"
git config --global user.email "$GIT_EMAIL"
git config --global user.name  "$GIT_NAME"
ok "Git configured"

# ============================================================
# 12. Claude Code
# ============================================================
step "Installing Claude Code"
curl -fsSL https://claude.ai/install.sh | sh || warn "Claude Code install failed"

# ============================================================
# 13. Setting Dark Theme for GTK
# ============================================================
step "Setting GTK dark theme"
gsettings set org.gnome.desktop.interface color-scheme prefer-dark
ok "GTK dark theme set"

# ============================================================
# 14. Disable IPv6
# ============================================================
step "Disabling IPv6"
sudo tee /etc/sysctl.d/99-disable-ipv6.conf > /dev/null <<EOF
net.ipv6.conf.all.disable_ipv6 = 1
net.ipv6.conf.default.disable_ipv6 = 1
net.ipv6.conf.lo.disable_ipv6 = 1
EOF
sudo sysctl --system > /dev/null
ok "IPv6 disabled"

# ============================================================
# 15. Remove redundant packages
# ============================================================
step "Removing redundant packages"
# pacman -R aborts on any package that isn't installed, so filter first.
mapfile -t installed < <(pacman -Qq "${REDUNDANT_PACKAGES[@]}" 2>/dev/null || true)
if [ "${#installed[@]}" -gt 0 ]; then
    if sudo pacman -Rns --noconfirm "${installed[@]}"; then
        ok "Removed: ${installed[*]}"
    else
        warn "Failed to remove: ${installed[*]}"
    fi
else
    ok "No redundant packages installed"
fi

# ============================================================
# Done
# ============================================================
echo ""
ok "Setup complete!"

if [[ "$(findmnt -no FSTYPE /)" == "btrfs" ]]; then
    echo ""
    log "Root is btrfs — after rebooting, run btrfs-optimize to apply compression, scrub, and snapshot tuning (see docs/btrfs-optimize.md)."
fi

echo ""
warn "Rebooting in 5 seconds... (Ctrl+C to cancel)"
sleep 5
sudo reboot
