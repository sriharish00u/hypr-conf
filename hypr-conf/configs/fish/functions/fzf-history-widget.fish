function fzf_history_widget --description 'Search command history with fzf'
    history | fzf --height=40% --reverse --tac --no-sort | read -l cmd
    if test -n "$cmd"
        commandline -r $cmd
    end
    commandline -f repaint
end

bind \cr fzf_history_widget
