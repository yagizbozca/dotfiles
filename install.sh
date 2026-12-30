#!/usr/bin/bash

set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
LOCAL="$HOME/.local"
mkdir -p "$LOCAL/bin" "$HOME/.config"

if sudo -n true 2>/dev/null; then
  sudo apt-get update -q
  sudo apt-get install -y -q ripgrep fd-find build-essential unzip python3
  ln -sf "$(command -v fdfind)" "$LOCAL/bin/fd"
else
  echo "Warning: no sudo command" >&2
fi

case "$(uname -m)" in
  x86_64)   NVIM_ARCH=x86_64 ;;
  aarch64)  NVIM_ARCH=arm64 ;;
  *)        echo "Unsupported arch" >&2; exit 1 ;;
esac
if [[ ! -x "$LOCAL/nvim/bin/nvim" ]]; then
  curl -fsSL "https://github.com/neovim/neovim/releases/download/stable/nvim-linux-${NVIM_ARCH}.tar.gz" \
    | tar -xz -C "$LOCAL"
  mv "$LOCAL/nvim-linux-${NVIM_ARCH}" "$LOCAL/nvim"
fi
ln -sf "$LOCAL/nvim/bin/nvim" "$LOCAL/bin/nvim"

ln -sfn "$DOTFILES/nvim" "$HOME/.config/nvim"
ln -sf  "$DOTFILES/vim/.vimrc" "$HOME/.vimrc"

mkdir -p "$HOME/.claude"
ln -sf "$DOTFILES/claude/CLAUDE.md" "$HOME/.claude/CLAUDE.md"
ln -sf "$DOTFILES/claude/settings.json" "$HOME/.claude/settings.json"

grep -q 'HOME/.local/bin' "$HOME/.bashrc" 2>/dev/null || \
  echo 'export PATH="$HOME/.local/bin:$PATH"' >> "$HOME/.bashrc"
