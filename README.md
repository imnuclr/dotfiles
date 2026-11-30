# dotfiles

Hyprland + [caelestia](https://github.com/cykler01/cykler-caelestia) setup on CachyOS, managed with GNU Stow.

## Packages

| Package     | What's in it |
|-------------|--------------|
| `caelestia` | caelestia shell/CLI config, SDDM template, and the `cykler-caelestia` Obsidian theme generator |
| `hypr`      | Hyprland (Lua config), uwsm, fuzzel, swappy, xdg-desktop-portal |
| `terminal`  | fish, starship, foot, kitty, alacritty, nvim (LazyVim), micro, btop, fastfetch |

## Install

```sh
git clone https://github.com/imnuclr/dotfiles ~/dotfiles
cd ~/dotfiles
stow caelestia hypr terminal
```

Each package mirrors `$HOME`, so `stow <package>` symlinks its files into place.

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
