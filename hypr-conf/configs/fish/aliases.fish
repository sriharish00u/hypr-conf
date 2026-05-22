# ── File Listing ────────────────────────────────────────────
alias ls='eza --icons=auto'
alias ll='eza -la --icons=auto'
alias la='eza -a --icons=auto'
alias lt='eza -T --icons=auto'
alias l='eza -l --icons=auto'

# ── File Viewing ───────────────────────────────────────────
alias cat='bat --theme=Catppuccin-mocha'
alias less='bat --paging=always'

# ── Directory Navigation ───────────────────────────────────
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ~='cd ~'
alias -- -='cd -'

# ── Git ────────────────────────────────────────────────────
alias g='git'
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git log --oneline --graph'
alias gd='git diff'
alias gco='git checkout'
alias gb='git branch'

# ── System ─────────────────────────────────────────────────
alias update='update.sh'
alias cleanup='cleanup.sh'
alias poweroff='systemctl poweroff'
alias reboot='systemctl reboot'
alias suspend='systemctl suspend'
alias lock='hyprlock'

# ── Package Management ─────────────────────────────────────
alias pacman='sudo pacman'
alias yay='yay'
alias paru='paru'

# ── Hyprland ───────────────────────────────────────────────
alias hypr='hyprctl'
alias reload='hyprctl reload'
alias hk='hyprctl keyword'

# ── Clipboard ──────────────────────────────────────────────
alias copy='wl-copy'
alias paste='wl-paste'
alias clip='clipboard.sh'

# ── Screenshot ─────────────────────────────────────────────
alias ss='screenshot.sh --menu'
alias scr='screenshot.sh --crop'

# ── Recording ──────────────────────────────────────────────
alias rec='record.sh --menu'
alias rec-stop='record.sh --stop'

# ── OCR ────────────────────────────────────────────────────
alias ocr='ocr.sh'

# ── Network ────────────────────────────────────────────────
alias wifi='nmtui'
alias vpn='nmcli connection up'
alias ping='ping -c 5'

# ── Process ────────────────────────────────────────────────
alias ps='procs'
alias top='btm'
alias df='duf'

# ── Misc ───────────────────────────────────────────────────
alias grep='rg'
alias find='fd'
alias tree='eza -T'
alias mkdir='mkdir -p'
alias rm='rm -i'
alias cp='cp -i'
alias mv='mv -i'
alias weather='curl wttr.in'
alias matrix='cmatrix'
alias pipes='pipes.sh'
