# dotfiles

Hyprland + [caelestia](https://github.com/cykler01/cykler-caelestia) setup for Arch (CachyOS) and Fedora,
managed with GNU Stow.

## Packages

| Package     | What's in it |
|-------------|--------------|
| `caelestia` | caelestia shell/CLI config, SDDM template, and the `cykler-caelestia` Obsidian theme generator |
| `hypr`      | Hyprland (Lua config), uwsm, fuzzel, swappy, xdg-desktop-portal |
| `terminal`  | fish, starship, foot, kitty, alacritty, nvim (LazyVim), micro, btop, fastfetch |

## Install

Start from a fresh install with a normal user that can `sudo`. Both guides end in the
same place: Hyprland under uwsm, the caelestia shell, and these dotfiles stowed into `$HOME`.

### Arch / CachyOS

1. **Packages.** Everything is in the repos except VSCodium and qtengine, which come from
   the AUR (any helper; `paru` shown):

   ```sh
   sudo pacman -S --needed \
       hyprland uwsm xdg-desktop-portal-hyprland xdg-desktop-portal-gtk \
       stow git curl \
       foot kitty alacritty fish neovim micro btop fastfetch starship \
       fuzzel swappy thunar firefox pwvucontrol \
       playerctl wireplumber wl-clipboard cliphist trash-cli gammastep \
       gnome-keyring geoclue xorg-xhost bluez-utils
   paru -S vscodium-bin qtengine
   ```

2. **The caelestia shell.** Clones and builds
   [cykler-caelestia](https://github.com/cykler01/cykler-caelestia), dependencies included:

   ```sh
   cd ~ && curl -fsSL https://raw.githubusercontent.com/cykler01/cykler-caelestia/main/bootstrap.sh | bash
   ```

3. **The dotfiles.**

   ```sh
   git clone https://github.com/imnuclr/dotfiles ~/dotfiles
   cd ~/dotfiles
   stow --no-folding -t ~ caelestia hypr terminal
   cp -n defaults/caelestia/shell.json ~/.config/caelestia/shell.json
   mkdir -p ~/.config/stratum && echo caelestia > ~/.config/stratum/active-shell
   ```

4. **Log in.** Log out, pick **Hyprland (uwsm-managed)** on the login screen, and log in.
   The shell starts by itself.

### Fedora (45+)

One script does all of it, Workstation's GNOME left alongside:

```sh
git clone https://github.com/imnuclr/dotfiles ~/dotfiles
~/dotfiles/fedora/install.sh
```

Then log out, pick **Hyprland (uwsm-managed)**, and log in. It's safe to run again.

What [`fedora/install.sh`](fedora/install.sh) does, since Fedora packages things differently:

| Step | From |
|------|------|
| Hyprland, uwsm, the Hyprland portal | the [`sdegler/hyprland`](https://copr.fedorainfracloud.org/coprs/sdegler/hyprland/) COPR |
| Terminals, editors, fuzzel, swappy, Thunar, Firefox, clipboard and media tools | Fedora's repos |
| starship | its release binary, into `/usr/local/bin` |
| VSCodium | [VSCodium's RPM repo](https://github.com/VSCodium/vscodium/blob/master/docs/index.md#install-on-fedora--rhel--centos--rockylinux--opensuse-rpm-package) |
| pwvucontrol | Flathub, with a `pwvucontrol` wrapper in `/usr/local/bin` |
| qtengine (the Qt platform theme) | built from source, Qt6 only, into Fedora's Qt plugin dir |
| The caelestia shell | `bootstrap.sh`, as on Arch. Its installer builds what Fedora doesn't package |
| The dotfiles | `stow`, the default `shell.json`, and `~/.config/stratum/active-shell` set to `caelestia` |


### Things to know

- **Use the uwsm session**, not plain "Hyprland". The env in `hypr/.config/uwsm/` is only
  read under uwsm, and on Fedora `xdg-desktop-portal` won't start without the
  `graphical-session.target` uwsm brings up, so screenshots, screen sharing and Flatpak
  file pickers break without it.
- **`~/.config/stratum/active-shell`** picks the shell `shellctl-binds.lua` starts. It isn't
  tracked, and without it the default is stratum, which leaves a fresh machine with no shell.
- **Shell settings start from `defaults/caelestia/shell.json`.** The live
  `~/.config/caelestia/shell.json` isn't tracked: the shell rewrites it on every change,
  and it holds per-machine values like the weather location. The defaults are only
  copied in when a machine has no `shell.json` yet, so they never overwrite your settings.
  The file is currently empty (`{}`), which means caelestia's built-in defaults.
- **`stow` refuses to overwrite real files.** If it reports conflicts, move those files
  aside and run it again. Each package mirrors `$HOME`, so `stow <package>` symlinks its
  files into place.

## Obsidian theme

`caelestia/.config/obsidian/render.py` turns the live caelestia scheme
(`~/.local/state/caelestia/scheme.json`) into a Material You theme and installs it
as `cykler-caelestia` in every registered vault. It runs after every wallpaper or
scheme change through the caelestia `theme.postHook` in `cli.json`; run it by hand with

```sh
python3 ~/.config/obsidian/render.py
```

It also installs and enables the `sub-divider` plugin and snippet from
`caelestia/.config/obsidian/sub-divider/` in each vault: a line of 5+ dashes
(`-----`) renders as a short centred divider for sub-sections, while `---` stays
full width.

## Not tracked

Secrets (`fish_variables`, API keys), backups, and files regenerated from the
wallpaper (`hypr/scheme/current.lua`, the caelestia btop theme, Obsidian `theme.css`).
