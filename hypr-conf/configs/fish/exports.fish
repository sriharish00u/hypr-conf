fish_add_path ~/.local/bin
fish_add_path ~/.cargo/bin
fish_add_path ~/go/bin

set -gx EDITOR nvim
set -gx VISUAL nvim
set -gx TERM kitty
set -gx TERMINAL kitty
set -gx LANG en_US.UTF-8
set -gx LC_ALL en_US.UTF-8
set -gx MANPAGER 'nvim +Man!'
set -gx GPG_TTY (tty)
set -gx PIP_REQUIRE_VIRTUALENV false
set -gx PYTHONUNBUFFERED 1
