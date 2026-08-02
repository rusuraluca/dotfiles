#!/usr/bin/env zsh
# Raluca's personal engineering terminal configuration
# Managed via ~/dotfiles — do not edit ~/.zshrc directly

export DOTFILES="${DOTFILES:-$HOME/dotfiles}"
export DOTFILES_WORKSPACE="${DOTFILES_WORKSPACE:-$HOME/Developer}"

# ── Performance: instant prompt for Starship ──────────────────────────────────
if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/starship/init.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/starship/init.zsh"
fi

# ── Homebrew ──────────────────────────────────────────────────────────────────
if [[ -f /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -f /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

# ── Oh My Zsh ─────────────────────────────────────────────────────────────────
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""
DISABLE_AUTO_TITLE="true"
HYPHEN_INSENSITIVE="true"
ENABLE_CORRECTION="true"
COMPLETION_WAITING_DOTS="true"
skip_global_compinit=1

plugins=(
  git
  docker
  kubectl
  macos
  z
)

if [[ -f "$ZSH/oh-my-zsh.sh" ]]; then
  source "$ZSH/oh-my-zsh.sh"
fi

# ── Completion (must run before fzf-tab) ──────────────────────────────────────
autoload -Uz compinit
if [[ -n ${ZDOTDIR:-$HOME}/.zcompdump(#qN.mh+24) ]]; then
  compinit
else
  compinit -C
fi

zstyle ':completion:*' menu select
zstyle ':completion:*' matcher-list 'm:{a-zA-Z}={A-Za-z}'
zstyle ':completion:*' list-colors "${(s.:.)LS_COLORS}"

# fzf-tab replaces the completion menu — load right after compinit
[[ -f "$HOME/.zsh/fzf-tab/fzf-tab.plugin.zsh" ]] && \
  source "$HOME/.zsh/fzf-tab/fzf-tab.plugin.zsh"

# ── Custom plugins ────────────────────────────────────────────────────────────
[[ -f "$HOME/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh" ]] && \
  source "$HOME/.zsh/zsh-autosuggestions/zsh-autosuggestions.zsh"

# ── History ───────────────────────────────────────────────────────────────────
HISTFILE="$HOME/.zsh_history"
HISTSIZE=50000
SAVEHIST=50000
setopt EXTENDED_HISTORY
setopt HIST_EXPIRE_DUPS_FIRST
setopt HIST_FIND_NO_DUPS
setopt HIST_IGNORE_ALL_DUPS
setopt HIST_IGNORE_SPACE
setopt HIST_SAVE_NO_DUPS
setopt SHARE_HISTORY
setopt INC_APPEND_HISTORY

# Better history search with fzf
if command -v fzf &>/dev/null; then
  bindkey '^R' fzf-history
fi

# ── Language version managers ─────────────────────────────────────────────────
# Python (pyenv)
if command -v pyenv &>/dev/null; then
  export PYENV_ROOT="$HOME/.pyenv"
  export PATH="$PYENV_ROOT/bin:$PATH"
  eval "$(pyenv init - zsh)"
  command -v pyenv-virtualenv-init &>/dev/null && eval "$(pyenv virtualenv-init - zsh)"
fi

# Node (fnm — fast, modern alternative to nvm)
if command -v fnm &>/dev/null; then
  eval "$(fnm env --use-on-cd --shell zsh)"
fi

# Legacy nvm support if present
export NVM_DIR="$HOME/.nvm"
[[ -s "$NVM_DIR/nvm.sh" ]] && source "$NVM_DIR/nvm.sh"

# Rust
if [[ -f "$HOME/.cargo/env" ]]; then
  source "$HOME/.cargo/env"
fi

# Go
export GOPATH="${GOPATH:-$HOME/go}"
export PATH="$GOPATH/bin:$PATH"

# Ruby (rbenv)
if command -v rbenv &>/dev/null; then
  eval "$(rbenv init - zsh)"
fi

# mise (if installed — complements other managers)
if command -v mise &>/dev/null; then
  eval "$(mise activate zsh)"
fi

# ── Modern CLI tools ──────────────────────────────────────────────────────────
if command -v zoxide &>/dev/null; then
  eval "$(zoxide init zsh)"
  alias cd='z'
fi

if command -v fzf &>/dev/null; then
  # Don't let fzf hijack Tab — fzf-tab handles completion
  export FZF_COMPLETION=0
  source <(fzf --zsh 2>/dev/null) 2>/dev/null || true
  bindkey '^I' expand-or-complete
  export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git 2>/dev/null || find . -type f'
  export FZF_DEFAULT_OPTS='--height 40% --layout=reverse --border rounded --color=fg:#cdd6f4,bg:#1e1e2e,hl:#cba6f7,fg+:#cdd6f4,bg+:#313244,hl+:#cba6f7,info:#9399b2,prompt:#89b4fa,pointer:#f38ba8,marker:#a6e3a1,spinner:#89b4fa,header:#9399b2'
  export FZF_CTRL_T_OPTS='--preview "bat --color=always --line-range=:500 {} 2>/dev/null || cat {}"'
  export FZF_ALT_C_OPTS='--preview "eza --icons --tree --level=2 {} 2>/dev/null || tree -C {} 2>/dev/null"'
fi

# ── Editor integration ────────────────────────────────────────────────────────
export EDITOR="nvim"
export VISUAL="nvim"

if [[ -d "/Applications/Visual Studio Code.app" ]]; then
  export PATH="$PATH:/Applications/Visual Studio Code.app/Contents/Resources/app/bin"
fi

if [[ -d "/Applications/Cursor.app" ]]; then
  export PATH="$PATH:/Applications/Cursor.app/Contents/Resources/app/bin"
fi

# ── Bat theme (Embark-inspired) ───────────────────────────────────────────────
export BAT_THEME="TwoDark"
export MANPAGER="sh -c 'col -bx | bat -l man -p'"

# ── Dotfiles modules ──────────────────────────────────────────────────────────
[[ -f "$DOTFILES/zsh/aliases.zsh" ]] && source "$DOTFILES/zsh/aliases.zsh"
[[ -f "$DOTFILES/zsh/functions.zsh" ]] && source "$DOTFILES/zsh/functions.zsh"

# ── Starship prompt ───────────────────────────────────────────────────────────
if command -v starship &>/dev/null; then
  eval "$(starship init zsh)"
fi

# ── Profile-specific behavior ─────────────────────────────────────────────────
case "$DOTFILES_PROFILE" in
  focus)
    export STARSHIP_CONFIG="${STARSHIP_CONFIG:-$DOTFILES/starship/starship.toml}"
    ;;
  debug)
    export STARSHIP_CONFIG="${STARSHIP_CONFIG:-$DOTFILES/starship/starship.toml}"
    set -x
    ;;
esac

# ── Startup dashboard (once per terminal session) ─────────────────────────────
if [[ -o interactive ]] && [[ -z "$DOTFILES_DASHBOARD_SHOWN" ]]; then
  export DOTFILES_DASHBOARD_SHOWN=1
  if [[ -z "$TMUX" ]] || [[ "$TMUX" == "0" ]]; then
    dotfiles-dashboard
  fi
fi

# ── Local overrides (not tracked in git) ──────────────────────────────────────
[[ -f "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"

# syntax-highlighting must be the last plugin loaded
[[ -f "$HOME/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]] && \
  source "$HOME/.zsh/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
