#!/usr/bin/env bash
# Reproducible macOS settings (inspired by taniarascia.com mac setup guide)
set -euo pipefail

echo "→ Applying macOS defaults..."

# Finder
defaults write com.apple.finder AppleShowAllFiles -bool true
defaults write com.apple.finder ShowPathbar -bool true
defaults write com.apple.finder ShowStatusBar -bool true

# Dock
defaults write com.apple.dock autohide -bool true
defaults write com.apple.dock show-process-indicators -bool true

# Library folder visible
chflags nohidden ~/Library 2>/dev/null || true

# Chrome: disable swipe-back navigation
if [[ -d "/Applications/Google Chrome.app" ]]; then
  defaults write com.google.Chrome AppleEnableSwipeNavigateWithScrolls -bool false
fi

# Restart affected apps
killall Finder 2>/dev/null || true
killall Dock 2>/dev/null || true

echo "✓ macOS defaults applied"
