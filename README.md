# dotfiles

macOS setup: Ghostty + zsh/starship + git + Neovim + Node/Go/Python + Docker + Claude Code.
Neovim config lives in its own repo: [nvim-config](https://github.com/ima-helikoptaaa/nvim-config).

## New machine

```sh
xcode-select --install                      # wait for the popup to finish
mkdir -p ~/personal && cd ~/personal
git clone https://github.com/ima-helikoptaaa/dotfiles.git
cd dotfiles && ./install.sh
```

Preview first with `DRY_RUN=1 ./install.sh`. Re-running is safe: it skips steps that are already done
and replaces existing config files with symlinks into this repo.

## What it does

| Step | Details |
|---|---|
| Homebrew + `Brewfile` | CLI tools, Ghostty, JetBrains Mono Nerd Font, Docker Desktop, Raycast, Rectangle, AltTab, Hidden Bar, Stats |
| Shell | oh-my-zsh, `.zshrc`, `.zprofile`, starship (nerd-font-symbols preset) |
| Ghostty | `~/.config/ghostty/config` (Catppuccin Mocha) |
| Git | `.gitconfig` with delta, rebase-on-pull, zdiff3. Name/email go in untracked `~/.gitconfig.local` (prompted). Repos under `~/personal/` use the personal email via `includeIf`. New `id_ed25519` SSH key if none exists |
| Languages | Node LTS + Go via **mise**, Python 3.13 via **uv**, plus `typescript`, `tsx`, `ruff`, corepack (pnpm/yarn) |
| Neovim | clones nvim-config to `~/personal/nvim-config`, symlinks `~/.config/nvim`, creates the Python host venv, syncs plugins |
| Claude Code | official native installer (auto-updates) |
| macOS | fast key repeat, no press-and-hold (`SKIP_MACOS=1` to skip) |

## After install

1. `gh auth login` (SSH, upload `~/.ssh/id_ed25519.pub`)
2. Open Docker Desktop once to finish setup. Companies over 250 people need a paid Docker licence;
   swap `cask "docker-desktop"` for `cask "orbstack"` in the Brewfile if that's a problem.
3. `claude` to log in
4. Open Ghostty, run `nvim`, open any file (Mason installs LSPs/formatters), then `:checkhealth`
5. System Settings → Keyboard → Keyboard Shortcuts → Modifier Keys: Caps Lock → Escape

Machine-specific shell config goes in `~/.zshrc.local` (sourced if present, not tracked).

## Languages day to day

```sh
mise use node@22          # pin node for a project (writes .mise.toml; also reads .nvmrc)
mise use go@1.25
uv venv && uv sync        # python project env (.venv is picked up by nvim's pyright + debugger)
uv tool install <cli>     # global python CLIs
```
