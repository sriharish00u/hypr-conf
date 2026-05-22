complete -c hyprctl -f
complete -c hyprctl -a 'dispatch keyword reload setcursor monitors clients workspaces' -d 'Hyprland commands'
complete -c hyprctl -n '__fish_seen_subcommand_from dispatch' -a 'workspace movetoworkspace togglesplit togglefloating fullscreen killactive exec' -d 'Dispatch action'
complete -c hyprctl -n '__fish_seen_subcommand_from dispatch' -a 'workspace' -d 'Switch to workspace'
