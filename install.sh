#!/usr/bin/env bash
set -euo pipefail

DOTFILES="${DOTFILES:-$HOME/dotfiles}"

echo ""
echo "╔══════════════════════════════════════════╗"
echo "║   Raluca's Terminal Environment Setup    ║"
echo "╚══════════════════════════════════════════╝"
echo ""

if [[ "$(uname)" != "Darwin" ]]; then
  echo "This setup is designed for macOS."
  exit 1
fi

if [[ ! -d "$DOTFILES" ]]; then
  echo "Cloning dotfiles..."
  git clone https://github.com/rusuraluca/dotfiles.git "$DOTFILES"
fi

chmod +x "$DOTFILES/scripts/setup.sh"
chmod +x "$DOTFILES/install.sh" 2>/dev/null || true

"$DOTFILES/scripts/setup.sh"

echo "Installation finished. Welcome to your engineering cockpit, Raluca."
