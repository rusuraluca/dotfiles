# ── Dashboard ─────────────────────────────────────────────────────────────────
dotfiles-dashboard() {
  if [[ "$DOTFILES_PROFILE" == "focus" ]]; then
    return 0
  fi

  local cyan="#89b4fa"
  local green="#a6e3a1"
  local muted="#9399b2"
  local accent="#cba6f7"

  echo ""
  printf "╭──────────────────────────────────────╮\n"
  printf "│  \033[1;38;2;203;166;247mQuick links\033[0m                         │\n"
  printf "│  GitHub:   \033[38;2;137;180;250mgithub.com/rusuraluca\033[0m     │\n"
  printf "│  LinkedIn: \033[38;2;137;180;250mlinkedin.com/in/\033[0m          │\n"
  printf "│            \033[38;2;137;180;250mralucamariarusu\033[0m           │\n"
  printf "│  CV:       \033[38;2;137;180;250mdocs.google.com/document\033[0m  │\n"
  printf "│  Website:  \033[38;2;137;180;250mraluca.rusu.io\033[0m            │\n"
  printf "│                                      │\n"
  printf "│                                      │\n"
  printf "╰──────────────────────────────────────╯\n"
  echo ""

  printf "\033[38;2;147;153;178mInitializing workspace...\033[0m\n"
  sleep 0.15
  printf "\033[38;2;166;227;161m✓\033[0m \033[38;2;147;153;178mTools loaded\033[0m\n"
  sleep 0.1
  printf "\033[38;2;166;227;161m✓\033[0m \033[38;2;147;153;178mProjects indexed\033[0m\n"
  sleep 0.1
  printf "\033[38;2;166;227;161m✓\033[0m \033[38;2;147;153;178mEnvironment ready\033[0m\n"
  echo ""

  if [[ "$DOTFILES_PROFILE" == "debug" ]]; then
    printf "\033[38;2;249;226;175m[debug]\033[0m profile=%s shell=%s term=%s\n" \
      "$DOTFILES_PROFILE" "$SHELL" "$TERM_PROGRAM"
    echo ""
  fi

  printf "\033[1;38;2;203;166;247mWhat's are we building today, Raluca?\033[0m\n"
  printf "\033[38;2;137;180;250m>\033[0m "
  echo ""
}

# ── Project launcher ──────────────────────────────────────────────────────────
dotfiles-projects() {
  local workspace="${DOTFILES_WORKSPACE:-$HOME/Developer}"
  mkdir -p "$workspace"

  if command -v fzf &>/dev/null; then
    local selected
    selected=$(find "$workspace" -maxdepth 3 -type d \( -name node_modules -o -name .git -o -name target -o -name vendor \) -prune -o -type d -print 2>/dev/null \
      | fzf --height 40% --reverse --border rounded \
        --prompt="  project ❯ " \
        --header="Select a project in $workspace")

    if [[ -n "$selected" ]]; then
      cd "$selected" || return 1
      echo "→ $(pwd)"
      command -v eza &>/dev/null && eza --icons --group-directories-first || ls
    fi
  else
    cd "$workspace" || return 1
    echo "→ $workspace"
    command -v eza &>/dev/null && eza --icons --group-directories-first || ls
  fi
}

# ── Maintenance utilities ─────────────────────────────────────────────────────
dotfiles-update() {
  echo "Updating Homebrew..."
  brew update && brew upgrade && brew cleanup

  if [[ -d "$HOME/.oh-my-zsh" ]]; then
    echo "Updating Oh My Zsh..."
    omz update
  fi

  if [[ -d "$HOME/dotfiles" ]]; then
    echo "Updating dotfiles..."
    git -C "$HOME/dotfiles" pull --rebase 2>/dev/null || true
  fi

  if command -v rustup &>/dev/null; then
    rustup update
  fi

  echo "✓ All tools updated"
}

dotfiles-clean() {
  echo "Cleaning caches..."
  brew cleanup -s 2>/dev/null
  rm -rf ~/.cache/thumbnails 2>/dev/null
  pip3 cache purge 2>/dev/null
  npm cache clean --force 2>/dev/null
  yarn cache clean 2>/dev/null
  docker system prune -f 2>/dev/null
  echo "✓ Caches cleaned"
}

dotfiles-health() {
  echo "╔══════════════════════════════════════╗"
  echo "║         System Health Check          ║"
  echo "╚══════════════════════════════════════╝"
  echo ""

  echo "── Disk ──"
  df -h / | tail -1 | awk '{print "  Used: "$3" / "$2" ("$5")"}'
  echo ""

  echo "── Memory ──"
  vm_stat | perl -ne '/page size of (\d+)/ and $size=$1; /Pages free:\s+(\d+)/ and printf "  Free: %.1f GB\n", $1 * $size / 1073741824'
  echo ""

  echo "── Tools ──"
  local tools=(git gh fzf zoxide eza bat fd rg jq nvim lazygit docker kubectl)
  for tool in "${tools[@]}"; do
    if command -v "$tool" &>/dev/null; then
      printf "  ✓ %-12s %s\n" "$tool" "$(command -v "$tool")"
    else
      printf "  ✗ %-12s not installed\n" "$tool"
    fi
  done
  echo ""

  echo "── Languages ──"
  command -v python3 &>/dev/null && printf "  Python  %s\n" "$(python3 --version 2>&1)"
  command -v node &>/dev/null && printf "  Node    %s\n" "$(node --version 2>&1)"
  command -v go &>/dev/null && printf "  Go      %s\n" "$(go version 2>&1 | awk '{print $3}')"
  command -v rustc &>/dev/null && printf "  Rust    %s\n" "$(rustc --version 2>&1)"
  command -v ruby &>/dev/null && printf "  Ruby    %s\n" "$(ruby --version 2>&1 | awk '{print $1, $2}')"
  echo ""
}

dotfiles-backup() {
  local backup_dir="$HOME/dotfiles-backups"
  local timestamp
  timestamp=$(date +%Y%m%d-%H%M%S)
  local dest="$backup_dir/$timestamp"

  mkdir -p "$dest"
  echo "Backing up configuration to $dest..."

  local items=(
    "$HOME/.zshrc"
    "$HOME/.config/starship.toml"
    "$HOME/.config/nvim"
    "$HOME/.gitconfig"
    "$HOME/dotfiles"
  )

  for item in "${items[@]}"; do
    if [[ -e "$item" ]]; then
      cp -R "$item" "$dest/" 2>/dev/null
      echo "  ✓ $(basename "$item")"
    fi
  done

  echo "✓ Backup complete: $dest"
}

# ── Git helpers ───────────────────────────────────────────────────────────────
# Push current branch and set upstream (named gpush to avoid oh-my-zsh gpr alias)
gpush() {
  local branch
  branch=$(git branch --show-current)
  git push -u origin "$branch"
}

gundo() {
  git reset HEAD~1 --mixed
}

# ── Quick open in editor ──────────────────────────────────────────────────────
take() {
  mkdir -p "$1" && cd "$1"
}

mkcd() {
  mkdir -p "$1" && cd "$1"
}

# ── FZF integrations ────────────────────────────────────────────────────────
fzf-cd() {
  local dir
  dir=$(fd --type d --hidden --exclude .git 2>/dev/null | fzf --height 40% --reverse) && cd "$dir"
}

fzf-history() {
  local cmd
  cmd=$(history -n -r 1 | fzf --height 40% --reverse --query="${LBUFFER}") && print -z "$cmd"
}

# ── Extract anything ─────────────────────────────────────────────────────────
extract() {
  if [[ -f "$1" ]]; then
    case "$1" in
      *.tar.bz2) tar xjf "$1" ;;
      *.tar.gz)  tar xzf "$1" ;;
      *.tar.xz)  tar xJf "$1" ;;
      *.bz2)     bunzip2 "$1" ;;
      *.rar)     unrar x "$1" ;;
      *.gz)      gunzip "$1" ;;
      *.tar)     tar xf "$1" ;;
      *.tbz2)    tar xjf "$1" ;;
      *.tgz)     tar xzf "$1" ;;
      *.zip)     unzip "$1" ;;
      *.Z)       uncompress "$1" ;;
      *.7z)      7z x "$1" ;;
      *)         echo "Cannot extract: $1" ;;
    esac
  else
    echo "File not found: $1"
  fi
}
