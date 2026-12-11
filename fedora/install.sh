#!/usr/bin/env bash
#
# fedora/install.sh — fresh Fedora Workstation (45+) to this Hyprland + caelestia setup.
#
#   git clone https://github.com/imnuclr/dotfiles ~/dotfiles
#   ~/dotfiles/fedora/install.sh
#
# Then log out and pick "Hyprland (uwsm-managed)" on the login screen. The uwsm
# session matters: it brings up graphical-session.target, which Fedora's
# xdg-desktop-portal refuses to start without (screenshots, screen sharing and
# Flatpak file pickers all go through it).
#
# Safe to run again: dnf and flatpak skip what's there, stow relinks.

set -euo pipefail

DOTFILES="$(cd "$(dirname "$(readlink -f "$0")")/.." && pwd)"

[[ -f /etc/fedora-release ]] || { echo "This script is for Fedora." >&2; exit 1; }
[[ $EUID -ne 0 ]] || { echo "Run as your normal user; sudo is used where needed." >&2; exit 1; }

echo "==> Hyprland (sdegler/hyprland COPR) and the apps the config uses"
sudo dnf install -y 'dnf-command(copr)'
sudo dnf copr enable -y sdegler/hyprland
sudo dnf install -y --skip-unavailable \
    hyprland hyprland-uwsm uwsm xdg-desktop-portal-hyprland xdg-desktop-portal-gtk \
    stow git curl \
    foot kitty alacritty fish neovim micro btop fastfetch \
    fuzzel swappy Thunar firefox \
    playerctl wireplumber wl-clipboard cliphist trash-cli gammastep \
    gnome-keyring geoclue2-demos xhost papirus-icon-theme \
    /usr/bin/mpris-proxy

# qtengine (QT_QPA_PLATFORMTHEME in uwsm/env and env.lua) is AUR-only, so it's
# built here. Qt6 only: Qt5 would pull in the whole KDE Frameworks 5 stack.
# Its plugin dir defaults to lib/, Fedora's Qt looks in lib64/, hence qtpaths6.
sudo dnf install -y cmake ninja-build gcc-c++ extra-cmake-modules \
    qt6-qtbase-devel qt6-qtbase-private-devel \
    kf6-kcolorscheme-devel kf6-kconfig-devel kf6-kiconthemes-devel kf6-kconfigwidgets-devel
if [[ ! -e "$(qtpaths6 --plugin-dir)/platformthemes/libqt6engine-plugin.so" ]]; then
    echo "==> qtengine"
    tmp=$(mktemp -d)
    curl -fsSL https://github.com/kossLAN/qtengine/archive/refs/tags/0.2.4.tar.gz | tar -xz -C "$tmp"
    (
        cd "$tmp/qtengine-0.2.4"
        cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Release -DCMAKE_INSTALL_PREFIX=/usr \
            -DBUILD_QT5=OFF -DQT6_PLUGINDIR="$(qtpaths6 --plugin-dir)" -Wno-dev
        cmake --build build
        sudo cmake --install build
    )
    rm -rf "$tmp"
fi

# starship isn't in Fedora's repos: the release binary, into /usr/local/bin
if ! command -v starship >/dev/null; then
    echo "==> starship"
    tmp=$(mktemp -d)
    curl -fsSL "https://github.com/starship/starship/releases/latest/download/starship-$(uname -m)-unknown-linux-musl.tar.gz" |
        tar -xz -C "$tmp"
    sudo install -m755 "$tmp/starship" /usr/local/bin/starship
    rm -rf "$tmp"
fi

# VSCodium (the `codium` editor in variables.lua) from its own RPM repo
if ! command -v codium >/dev/null; then
    echo "==> VSCodium"
    sudo rpmkeys --import https://gitlab.com/paulcarroty/vscodium-deb-rpm-repo/-/raw/master/pub.gpg
    sudo tee /etc/yum.repos.d/vscodium.repo >/dev/null <<'EOF'
[gitlab.com_paulcarroty_vscodium_repo]
name=download.vscodium.com
baseurl=https://download.vscodium.com/rpms/
enabled=1
gpgcheck=1
repo_gpgcheck=1
gpgkey=https://gitlab.com/paulcarroty/vscodium-deb-rpm-repo/-/raw/master/pub.gpg
metadata_expire=1h
EOF
    sudo dnf install -y codium
fi

# pwvucontrol (audioSettings in variables.lua) is Flathub-only on Fedora.
# sudo: a system-wide remote needs polkit, which isn't there over SSH or a TTY.
echo "==> Flathub: pwvucontrol"
sudo flatpak remote-add --if-not-exists flathub https://dl.flathub.org/repo/flathub.flatpakrepo
sudo flatpak install -y flathub com.saivert.pwvucontrol
if ! command -v pwvucontrol >/dev/null; then
    sudo tee /usr/local/bin/pwvucontrol >/dev/null <<'EOF'
#!/bin/sh
exec flatpak run com.saivert.pwvucontrol "$@"
EOF
    sudo chmod +x /usr/local/bin/pwvucontrol
fi

echo "==> caelestia shell"
if ! command -v caelestia >/dev/null; then
    cd "$HOME"
    curl -fsSL https://raw.githubusercontent.com/cykler01/cykler-caelestia/main/bootstrap.sh | bash -s -- -y --terminal
fi

echo "==> Linking the dotfiles"
cd "$DOTFILES"
if ! stow --no-folding -t "$HOME" caelestia hypr terminal; then
    echo "stow hit files that already exist (see above). Move them aside and run this again." >&2
    exit 1
fi

# shell.json isn't tracked (the shell rewrites it constantly); a new machine
# starts from the defaults, which never replace settings already there
if [[ ! -e "$HOME/.config/caelestia/shell.json" ]]; then
    cp "$DOTFILES/defaults/caelestia/shell.json" "$HOME/.config/caelestia/shell.json"
fi

# shellctl-binds.lua starts whichever shell this names, and falls back to
# stratum without it. Not tracked, so a fresh machine needs it written once.
if [[ ! -s "$HOME/.config/stratum/active-shell" ]]; then
    mkdir -p "$HOME/.config/stratum"
    echo caelestia > "$HOME/.config/stratum/active-shell"
fi

cat <<'EOF'

Done. Log out and choose "Hyprland (uwsm-managed)" on the login screen.
EOF
