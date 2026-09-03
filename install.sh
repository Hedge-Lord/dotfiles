#!/usr/bin/env bash
# Bootstrap these dotfiles on a fresh macOS machine.
# Symlinks configs into place, wires up VS Code/Cursor, and applies Rectangle shortcuts.
# Safe to re-run: existing real files are backed up to <file>.bak.<timestamp> before linking.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

backup() {
  if [ -e "$1" ] && [ ! -L "$1" ]; then
    mv "$1" "$1.bak.$(date +%s)"
    echo "  backed up existing $1"
  fi
}

link() { # link <src-in-repo> <dest>
  mkdir -p "$(dirname "$2")"
  backup "$2"
  ln -sfn "$1" "$2"
  echo "  linked $2 -> $1"
}

echo "==> Home dotfiles"
for f in .zshrc .tmux.conf; do
  [ -e "$DOTFILES/$f" ] && link "$DOTFILES/$f" "$HOME/$f"
done
[ -e "$DOTFILES/.hammerspoon/init.lua" ] && link "$DOTFILES/.hammerspoon/init.lua" "$HOME/.hammerspoon/init.lua"

echo "==> ~/.config"
if [ -d "$DOTFILES/.config" ]; then
  for item in "$DOTFILES"/.config/*; do
    link "$item" "$HOME/.config/$(basename "$item")"
  done
fi

echo "==> VS Code / Cursor"
link_editor() { # link_editor <repo-subdir> <app-support-name>
  local repo="$DOTFILES/$1" dest="$HOME/Library/Application Support/$2/User"
  [ -d "$repo" ] || return 0
  local f
  for f in settings.json keybindings.json; do
    [ -e "$repo/$f" ] && link "$repo/$f" "$dest/$f"
  done
}
link_editor vscode Code
link_editor cursor Cursor

echo "==> Rectangle"
if [ -f "$DOTFILES/RectangleConfig.json" ] && command -v python3 >/dev/null 2>&1; then
  osascript -e 'quit app "Rectangle"' 2>/dev/null || true
  if python3 "$DOTFILES/scripts/apply_rectangle.py" "$DOTFILES/RectangleConfig.json"; then
    open -a Rectangle 2>/dev/null || true
  else
    echo "  auto-apply failed - open Rectangle > Settings > Import and pick RectangleConfig.json"
  fi
else
  echo "  skipped (need python3 + RectangleConfig.json)"
fi

echo
echo "Done. Notes:"
echo "  - Restart your shell / re-login for everything to take effect."
echo "  - LinearMouse: launch it once (config already at ~/.config/linearmouse)."
echo "  - Raycast: enable Cloud Sync in Raycast Settings (settings aren't fully file-based)."
