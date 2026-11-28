# Disable default file/path completions for the 'dns' command
complete -c dns -f

# Define available subcommands with descriptions
complete -c dns -n __fish_use_subcommand -a adguard -d "Switch DNS to AdGuard (192.168.1.2)"
complete -c dns -n __fish_use_subcommand -a auto -d "Switch DNS back to Router (192.168.1.1)"
complete -c dns -n __fish_use_subcommand -a router -d "Switch DNS back to Router (192.168.1.1)"
complete -c dns -n __fish_use_subcommand -a status -d "Show current active DNS servers"
