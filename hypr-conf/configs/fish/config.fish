if status is-interactive
    starship init fish | source
    zoxide init fish | source
    fzf --fish | source

    source ~/.config/fish/aliases.fish
    source ~/.config/fish/exports.fish

    if type -q fzf_key_bindings
        fzf_key_bindings
    end
end
