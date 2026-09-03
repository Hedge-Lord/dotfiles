# dotfiles

Personal macOS dotfiles + app settings.

## New Mac setup

```sh
# 1. Homebrew (if not already installed)
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

# 2. Install the apps whose settings live in this repo
brew install --cask rectangle linearmouse ghostty raycast alt-tab betterdisplay
brew install tmux neovim starship htop

# 3. Clone + bootstrap
git clone https://github.com/Hedge-Lord/dotfiles ~/dotfiles
~/dotfiles/install.sh
```

## What's tracked

| Path | App |
|------|-----|
| `.zshrc`, `.tmux.conf` | shell / tmux |
| `.config/ghostty/config` | Ghostty terminal |
| `.config/nvim/` | Neovim (`init.lua` + `lazy-lock.json`) |
| `.config/starship.toml` | Starship prompt |
| `.config/htop/htoprc` | htop |
| `.config/linearmouse/linearmouse.json` | LinearMouse |
| `.hammerspoon/init.lua` | Hammerspoon |
| `RectangleConfig.json` | Rectangle window shortcuts |
| `vscode/`, `cursor/` | VS Code / Cursor settings + keybindings |

## What `install.sh` does

- Symlinks the home dotfiles + everything under `.config/` into `$HOME`
  (existing real files are backed up to `*.bak.<timestamp>`).
- Symlinks `vscode/` and `cursor/` into `~/Library/Application Support/{Code,Cursor}/User/`.
- Applies Rectangle shortcuts from `RectangleConfig.json` via `scripts/apply_rectangle.py`.

## Notes

- **Raycast** settings aren't fully file-based — use Raycast → Settings → **Cloud Sync**.
- Editor settings assume Homebrew at `/opt/homebrew` (Apple Silicon).
