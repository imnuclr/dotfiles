if status is-interactive
    # bun
    set -gx BUN_INSTALL "$HOME/.bun"
    fish_add_path -g "$BUN_INSTALL/bin"

    # spacefetch is at ~/.local/share/spacefetch (~/.local/bin/spacefetch on PATH); the
    # spacefetch_greet function that renders it (below the caelestia logo, in fish_greeting)
    # is autoloaded from ~/.config/fish/functions, nothing to source here.

    # Starship custom prompt
    command -v starship &>/dev/null && starship init fish | source

    # Direnv + Zoxide
    command -v direnv &>/dev/null && direnv hook fish | source
    command -v zoxide &>/dev/null && zoxide init fish --cmd cd | source

    # Better ls
    command -v eza &>/dev/null && alias ls='eza --icons --group-directories-first -1'

    # Abbrs
    abbr lg lazygit
    abbr gd 'git diff'
    abbr ga 'git add .'
    abbr gc 'git commit -am'
    abbr gl 'git log'
    abbr gs 'git status'
    abbr gst 'git stash'
    abbr gsp 'git stash pop'
    abbr gp 'git push'
    abbr gpl 'git pull'
    abbr gsw 'git switch'
    abbr gsm 'git switch main'
    abbr gb 'git branch'
    abbr gbd 'git branch -d'
    abbr gco 'git checkout'
    abbr gsh 'git show'

    abbr l ls
    abbr ll 'ls -l'
    abbr la 'ls -a'
    abbr lla 'ls -la'

    # Custom colours
    cat ~/.local/state/caelestia/sequences.txt 2>/dev/null

    # For jumping between prompts in foot terminal
    function mark_prompt_start --on-event fish_prompt
        echo -en "\e]133;A\e\\"
    end

    # Custom fish config
    set -q XDG_CONFIG_HOME && set -l cConf $XDG_CONFIG_HOME/caelestia || set -l cConf $HOME/.config/caelestia
    source $cConf/user-config.fish 2>/dev/null
end
# View current DNS status
function dns-status
    echo "--- Active DNS Servers ---"
    nmcli dev show wlan0 | string match -r "IP4\.DNS.*"
end

# Switch DNS to AdGuard (192.168.1.2)
function dns-adguard
    nmcli connection modify Vodafone-CCF0 ipv4.dns "192.168.1.2"
    nmcli connection up Vodafone-CCF0 >/dev/null
    echo "Switched DNS to AdGuard (192.168.1.2)"
end

# Switch DNS to Router (192.168.1.1)
function dns-router
    nmcli connection modify Vodafone-CCF0 ipv4.dns "192.168.1.1"
    nmcli connection up Vodafone-CCF0 >/dev/null
    echo "Switched DNS to Router (192.168.1.1)"
end
