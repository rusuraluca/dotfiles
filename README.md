# dotfiles

Personal terminal environment for **Raluca** — a premium, productivity-focused macOS iTerm + Zsh setup designed for serious software engineering.

Inspired by the [Embark theme](https://github.com/embark-theme/iterm), built to feel like a personal engineering cockpit: beautiful enough to inspire creativity, powerful enough for daily development.

## What's included

```
dotfiles/
├── README.md
├── Brewfile              # Homebrew packages & casks
├── install.sh            # One-command bootstrap
├── iterm/
│   ├── Embark.itermcolors
│   └── profile.json      # Coding, Focus, Debug profiles
├── zsh/
│   ├── .zshrc
│   ├── aliases.zsh
│   └── functions.zsh
├── starship/
│   └── starship.toml
├── nvim/                 # Neovim + lazy.nvim
└── scripts/
    ├── setup.sh
    └── projects
```

## Features

| Area | Tools |
|------|-------|
| **Shell** | Zsh, Oh My Zsh, Starship prompt |
| **Terminal** | iTerm2, Embark theme, JetBrains Mono Nerd Font, ligatures, blur |
| **Productivity** | fzf, zoxide, eza, bat, fd, ripgrep, jq, yq, tree, btop, tmux |
| **Git** | git, gh, lazygit, delta |
| **Languages** | Python (pyenv), Node (fnm), Rust (rustup), Go, Ruby (rbenv), C/C++ (gcc) |
| **Containers** | Docker, kubectl, kubectx, helm |
| **Editors** | VS Code, Cursor, Neovim (LSP, Treesitter, Telescope) |
| **Zsh plugins** | autosuggestions, syntax-highlighting, fzf-tab |

### iTerm profiles

| Profile | Purpose |
|---------|---------|
| **Coding** | Default dev environment — blur, transparency, dashboard |
| **Focus** | Minimal distractions — no dashboard, higher opacity |
| **Debug** | Shell tracing + debug env vars |

### Starship prompt

Shows: directory, git branch/status, Python/Node/Go/Rust/Ruby versions, Docker & Kubernetes context, command duration.

### Startup dashboard

Every new terminal session shows quick links and a subtle boot sequence:

```
╭──────────────────────────────────────╮
│  Quick links                         │
│  GitHub:   github.com/rusuraluca     │
│  ...
╰──────────────────────────────────────╯

Initializing workspace...
✓ Tools loaded
✓ Projects indexed
✓ Environment ready

What's are we building today, Raluca?
>
```

## Quick start

### Fresh machine

```bash
git clone https://github.com/rusuraluca/dotfiles.git ~/dotfiles
cd ~/dotfiles
./install.sh
```

Then:

1. **Restart iTerm2** — select the **Coding** profile
2. **Import Embark colors** (if not auto-imported): iTerm2 → Settings → Profiles → Colors → Color Presets → Import → `iterm/Embark.itermcolors`
3. **Set font**: JetBrainsMono Nerd Font, enable ligatures
4. **Open Neovim once** to bootstrap plugins: `nvim`

### Existing machine (this one)

```bash
cd ~/dotfiles
./install.sh
source ~/.zshrc
```

## Daily commands

| Command | Description |
|---------|-------------|
| `projects` | Open project picker (fzf) in `~/Developer` |
| `update` | Update Homebrew, Oh My Zsh, dotfiles, Rust |
| `health` | System health check |
| `clean` | Clear caches (brew, pip, npm, docker) |
| `backup` | Backup configs to `~/dotfiles-backups/` |
| `lg` | Open lazygit |
| `reload` | Reload shell config |

### Git shortcuts

```
gs    git status          gp    git push
gc    git commit          gco   git checkout
ga    git add             gcb   git checkout -b
gd    git diff            gl    git log (pretty)
```

## Updating

```bash
cd ~/dotfiles
git pull
./install.sh    # re-links symlinks, updates plugins
source ~/.zshrc
```

Or run `update` from any terminal.

## Changing themes

### iTerm colors

1. Download a `.itermcolors` file
2. Place it in `iterm/`
3. Import in iTerm2 → Settings → Profiles → Colors → Import
4. Set **Color Preset** to the new theme on each profile

### Starship prompt

Edit `starship/starship.toml`. Preview changes:

```bash
STARSHIP_CONFIG=~/dotfiles/starship/starship.toml starship prompt
```

Colors use Embark-inspired Catppuccin Mocha palette (`#cba6f7`, `#89b4fa`, `#a6e3a1`, etc.).

### Neovim colorscheme

Edit `nvim/lua/plugins/init.lua` — default is Catppuccin Mocha (pairs well with Embark).

## Adding plugins

### Zsh (Oh My Zsh)

Add to the `plugins=(...)` array in `zsh/.zshrc`, then reload.

### Custom Zsh plugins

Clone into `~/.zsh/` and source in `zsh/.zshrc`:

```bash
git clone https://github.com/example/plugin ~/.zsh/plugin
```

### Neovim

Add plugin specs to `nvim/lua/plugins/init.lua`. Lazy.nvim installs on next `nvim` launch.

### Homebrew packages

Add to `Brewfile`, then:

```bash
brew bundle install --file=~/dotfiles/Brewfile
```

## Restore on a new computer

```bash
# 1. Clone
git clone https://github.com/rusuraluca/dotfiles.git ~/dotfiles

# 2. Install everything
~/dotfiles/install.sh

# 3. Set default shell
chsh -s $(which zsh)

# 4. Configure iTerm (profiles load automatically via Dynamic Profiles)
# 5. Sign in to GitHub CLI
gh auth login
```

## Local overrides

Create `~/.zshrc.local` for machine-specific settings (not tracked in git):

```bash
export DOTFILES_WORKSPACE="$HOME/work/projects"
```

## Requirements

- macOS (Apple Silicon or Intel)
- Xcode Command Line Tools
- Internet connection for first install
- iTerm2 (installed via Brewfile)

## Structure notes

- `~/.zshrc` → symlink to `dotfiles/zsh/.zshrc`
- `~/.config/starship.toml` → symlink to `dotfiles/starship/starship.toml`
- `~/.config/nvim` → symlink to `dotfiles/nvim`
- iTerm Dynamic Profile → `~/Library/Application Support/iTerm2/DynamicProfiles/raluca-dotfiles.json`

## License

Personal configuration — feel free to fork and adapt.

---

Built with care by Raluca · [raluca.rusu.io](https://raluca.rusu.io)
