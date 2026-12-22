#!/bin/bash
# Installs the command-line tools the shell config expects (Ubuntu/Debian).
# Runs once per machine, before chezmoi writes any dotfiles.
set -euo pipefail

PACKAGES=(zsh git curl jq eza bat fzf zoxide git-delta ripgrep fd-find direnv tmux fontconfig dconf-cli)

if ! command -v apt-get >/dev/null; then
  echo "chezmoi: not a Debian/Ubuntu system; install these yourself: ${PACKAGES[*]} starship" >&2
  exit 0
fi

sudo apt-get update
if ! sudo apt-get install -y "${PACKAGES[@]}"; then
  # Older releases lack some packages (eza, git-delta): install what exists, report the rest.
  missing=()
  for p in "${PACKAGES[@]}"; do sudo apt-get install -y "$p" >/dev/null 2>&1 || missing+=("$p"); done
  [ ${#missing[@]} -eq 0 ] || echo "chezmoi: not available from apt, install manually: ${missing[*]}" >&2
fi

# starship is in apt on newer Ubuntu releases only; fall back to its official installer.
if ! command -v starship >/dev/null && [ ! -x "$HOME/.local/bin/starship" ]; then
  sudo apt-get install -y starship ||
    { mkdir -p "$HOME/.local/bin" && curl -fsSL https://starship.rs/install.sh | sh -s -- -y -b "$HOME/.local/bin"; }
fi

# Claude Code (uses ~/.claude/settings.json and statusline.sh from this repo).
if ! command -v claude >/dev/null && [ ! -x "$HOME/.local/bin/claude" ]; then
  curl -fsSL https://claude.ai/install.sh | bash
fi

# Make zsh the login shell (takes effect at next login).
if [ "$(getent passwd "$USER" | cut -d: -f7)" != "$(command -v zsh)" ]; then
  sudo chsh -s "$(command -v zsh)" "$USER"
fi
