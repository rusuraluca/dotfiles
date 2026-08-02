# ── Navigation ────────────────────────────────────────────────────────────────
alias ..='cd ..'
alias ...='cd ../..'
alias ....='cd ../../..'
alias ~='cd ~'
alias -- -='cd -'

# Modern replacements
if command -v eza &>/dev/null; then
  alias ls='eza --icons --group-directories-first'
  alias ll='eza -la --icons --group-directories-first --git'
  alias la='eza -a --icons --group-directories-first'
  alias lt='eza --tree --level=2 --icons'
else
  alias ll='ls -la'
  alias la='ls -A'
fi

if command -v bat &>/dev/null; then
  alias cat='bat --paging=never'
fi

if command -v fd &>/dev/null; then
  alias find='fd'
fi

# ── Git ───────────────────────────────────────────────────────────────────────
alias g='git'
alias gs='git status'
alias ga='git add'
alias gaa='git add --all'
alias gc='git commit'
alias gcm='git commit -m'
alias gca='git commit --amend'
alias gp='git push'
alias gpl='git pull'
alias gco='git checkout'
alias gcb='git checkout -b'
alias gb='git branch'
alias gd='git diff'
alias gds='git diff --staged'
alias gl='git log --oneline --graph --decorate -20'
alias gla='git log --oneline --graph --decorate --all -30'
alias lg='lazygit'
alias gclean='git branch --merged | grep -v "\*" | xargs -n 1 git branch -d 2>/dev/null'

# ── Docker & Kubernetes ───────────────────────────────────────────────────────
alias d='docker'
alias dc='docker compose'
alias dps='docker ps --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"'
alias k='kubectl'
alias kgp='kubectl get pods'
alias kgs='kubectl get svc'
alias kgn='kubectl get nodes'
alias kctx='kubectx'
alias kns='kubens'

# ── Editors ───────────────────────────────────────────────────────────────────
alias v='nvim'
alias vi='nvim'
alias vim='nvim'
alias c='cursor'
alias code='code'

# ── Productivity ──────────────────────────────────────────────────────────────
alias reload='source ~/.zshrc && echo "✓ Shell reloaded"'
alias dotfiles='cursor ~/.dotfiles 2>/dev/null || cursor ~/dotfiles 2>/dev/null || nvim ~/dotfiles'
alias ports='lsof -iTCP -sTCP:LISTEN -P -n'
alias myip='curl -s ifconfig.me && echo'
alias weather='curl -s "wttr.in?format=3"'

# ── Python / Node / Ruby ──────────────────────────────────────────────────────
alias py='python3'
alias pip='pip3'
alias serve='python3 -m http.server'
alias nr='npm run'
alias ni='npm install'
alias rb='ruby'
alias be='bundle exec'

# ── System ────────────────────────────────────────────────────────────────────
alias update='dotfiles-update'
alias health='dotfiles-health'
alias clean='dotfiles-clean'
alias backup='dotfiles-backup'
alias projects='dotfiles-projects'
