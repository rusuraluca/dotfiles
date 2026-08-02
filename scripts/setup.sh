#!/usr/bin/env bash
set -euo pipefail

DOTFILES="${DOTFILES:-$HOME/dotfiles}"
ZSH_PLUGINS_DIR="$HOME/.zsh"

log() { printf '\033[1;38;2;137;180;250m→\033[0m %s\n' "$*"; }
ok()  { printf '\033[38;2;166;227;161m✓\033[0m %s\n' "$*"; }
warn(){ printf '\033[38;2;249;226;175m!\033[0m %s\n' "$*"; }

# ── Xcode Command Line Tools ──────────────────────────────────────────────────
if ! xcode-select -p &>/dev/null; then
  log "Installing Xcode Command Line Tools..."
  xcode-select --install || true
fi

# ── Homebrew ──────────────────────────────────────────────────────────────────
if ! command -v brew &>/dev/null; then
  log "Installing Homebrew..."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  eval "$(/opt/homebrew/bin/brew shellenv 2>/dev/null || /usr/local/bin/brew shellenv)"
fi

log "Installing packages from Brewfile..."
brew bundle install --file="$DOTFILES/Brewfile"

# ── Oh My Zsh ─────────────────────────────────────────────────────────────────
if [[ ! -d "$HOME/.oh-my-zsh" ]]; then
  log "Installing Oh My Zsh..."
  RUNZSH=no CHSH=no KEEP_ZSHRC=yes \
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi

# ── Zsh plugins ───────────────────────────────────────────────────────────────
mkdir -p "$ZSH_PLUGINS_DIR"

clone_plugin() {
  local name="$1" repo="$2" path="$ZSH_PLUGINS_DIR/$name"
  if [[ ! -d "$path" ]]; then
    log "Installing zsh plugin: $name"
    git clone --depth=1 "$repo" "$path"
  else
    ok "Plugin $name already installed"
  fi
}

clone_plugin zsh-autosuggestions https://github.com/zsh-users/zsh-autosuggestions
clone_plugin zsh-syntax-highlighting https://github.com/zsh-users/zsh-syntax-highlighting
clone_plugin fzf-tab https://github.com/Aloxaf/fzf-tab

# ── Starship ──────────────────────────────────────────────────────────────────
if ! command -v starship &>/dev/null; then
  log "Installing Starship..."
  curl -sS https://starship.rs/install.sh | sh -s -- -y
fi

# ── Rust ──────────────────────────────────────────────────────────────────────
if ! command -v rustc &>/dev/null; then
  log "Installing Rust via rustup..."
  rustup-init -y --no-modify-path
  source "$HOME/.cargo/env" 2>/dev/null || true
fi

# ── Symlink dotfiles ──────────────────────────────────────────────────────────
link_file() {
  local src="$1" dest="$2"
  mkdir -p "$(dirname "$dest")"
  if [[ -e "$dest" && ! -L "$dest" ]]; then
    warn "Backing up existing $dest → ${dest}.bak"
    mv "$dest" "${dest}.bak"
  fi
  ln -sfn "$src" "$dest"
  ok "Linked $dest"
}

link_file "$DOTFILES/zsh/.zshrc" "$HOME/.zshrc"
link_file "$DOTFILES/starship/starship.toml" "$HOME/.config/starship.toml"
link_file "$DOTFILES/nvim" "$HOME/.config/nvim"

# ── iTerm2 ────────────────────────────────────────────────────────────────────
ITerm_COLORS="$DOTFILES/iterm/Embark.itermcolors"
if [[ -f "$ITerm_COLORS" ]]; then
  log "Importing Embark iTerm color scheme..."
  open "$ITerm_COLORS" 2>/dev/null || warn "Open $ITerm_COLORS manually in iTerm2 → Colors → Color Presets → Import"
fi

DYNAMIC_PROFILES="$HOME/Library/Application Support/iTerm2/DynamicProfiles"
mkdir -p "$DYNAMIC_PROFILES"
link_file "$DOTFILES/iterm/profile.json" "$DYNAMIC_PROFILES/raluca-dotfiles.json"
ok "iTerm profiles linked — restart iTerm2 to load Coding, Focus, and Debug profiles"

# ── Workspace ─────────────────────────────────────────────────────────────────
mkdir -p "$HOME/workspace"
ok "Workspace ready at ~/workspace"

# ── macOS defaults ────────────────────────────────────────────────────────────
if [[ -x "$DOTFILES/scripts/macos-defaults.sh" ]]; then
  log "Applying macOS defaults..."
  "$DOTFILES/scripts/macos-defaults.sh"
fi

# ── Shell ─────────────────────────────────────────────────────────────────────
if [[ "$SHELL" != */zsh ]]; then
  warn "Default shell is not zsh. Run: chsh -s $(which zsh)"
fi

# ── Node defaults ─────────────────────────────────────────────────────────────
if command -v fnm &>/dev/null; then
  log "Installing default Node via fnm..."
  fnm install 25 2>/dev/null || fnm install --lts 2>/dev/null || true
  fnm default 25 2>/dev/null || fnm default lts-latest 2>/dev/null || true
fi

# ── Git defaults ──────────────────────────────────────────────────────────────
if command -v git &>/dev/null; then
  git config --global push.autoSetupRemote true 2>/dev/null || true
  git config --global credential.helper osxkeychain 2>/dev/null || true
  ok "Git defaults configured"
fi

# ── SSH keychain ──────────────────────────────────────────────────────────────
if [[ -f "$HOME/.ssh/id_ed25519" ]]; then
  [[ -f "$HOME/.ssh/config" ]] && chmod 600 "$HOME/.ssh/config"
  ssh-add --apple-use-keychain "$HOME/.ssh/id_ed25519" 2>/dev/null || true
  ok "SSH key added to keychain"
fi

echo ""
ok "Setup complete!"
echo ""
echo "  Next steps:"
echo "  1. Restart iTerm2 and select the 'Coding' profile"
echo "  2. In iTerm2 → Settings → Colors, set preset to 'Embark'"
echo "  3. Set font to 'JetBrainsMono Nerd Font' with ligatures enabled"
echo "  4. Run: source ~/.zshrc"
echo "  5. Open Neovim once to bootstrap lazy.nvim plugins"
echo ""
