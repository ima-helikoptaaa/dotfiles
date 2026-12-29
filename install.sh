#!/usr/bin/env bash
# Bootstrap a new Mac: Homebrew, apps, shell, git, Ghostty, languages, Neovim, Docker, Claude Code.
# Safe to re-run. Existing config files at the target paths are replaced by symlinks into this repo.
#
#   ./install.sh                 # everything
#   DRY_RUN=1 ./install.sh       # print what would happen, change nothing
#   SKIP_MACOS=1 ./install.sh    # don't touch macOS keyboard defaults
#   GIT_NAME="..." GIT_EMAIL="..." ./install.sh   # skip the git identity prompts
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
NVIM_REPO="https://github.com/ima-helikoptaaa/nvim-config.git"
NVIM_DIR="$HOME/personal/nvim-config"
PERSONAL_EMAIL_DEFAULT="4adityajha@gmail.com"
DRY_RUN="${DRY_RUN:-0}"

bold() { printf '\n\033[1;35m==> %s\033[0m\n' "$*"; }
info() { printf '    %s\n' "$*"; }
run()  { if [[ $DRY_RUN == 1 ]]; then printf '    [dry-run] %s\n' "$*"; else "$@"; fi; }
have() { command -v "$1" >/dev/null 2>&1; }

# Symlink $1 (in repo) to $2, replacing whatever is already there.
link() {
  local src="$DOTFILES/$1" dst="$2"
  if [[ -L $dst && "$(readlink "$dst")" == "$src" ]]; then info "ok      $dst"; return; fi
  run mkdir -p "$(dirname "$dst")"
  run ln -sfn "$src" "$dst"
  info "linked  $dst -> $src"
}

[[ $(uname) == Darwin ]] || { echo "macOS only"; exit 1; }
[[ $EUID -ne 0 ]] || { echo "Don't run as root/sudo"; exit 1; }

# ── 0. Xcode command line tools ──────────────────────────────────────────
bold "Xcode command line tools"
if xcode-select -p >/dev/null 2>&1; then
  info "installed"
else
  run xcode-select --install
  echo "Finish the Xcode CLT installer popup, then re-run ./install.sh"
  exit 0
fi

# ── 1. Homebrew + Brewfile ───────────────────────────────────────────────
bold "Homebrew"
if ! have brew && [[ ! -x /opt/homebrew/bin/brew ]]; then
  run /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
[[ -x /opt/homebrew/bin/brew ]] && eval "$(/opt/homebrew/bin/brew shellenv)"

bold "Brewfile (CLI tools, Ghostty, Docker Desktop, apps)"
run brew bundle --file="$DOTFILES/Brewfile"

# ── 2. Shell: oh-my-zsh, zsh, starship ───────────────────────────────────
bold "oh-my-zsh"
if [[ -d $HOME/.oh-my-zsh ]]; then
  info "installed"
else
  run env RUNZSH=no CHSH=no KEEP_ZSHRC=yes sh -c \
    "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi

bold "Linking dotfiles"
link zsh/.zshrc                "$HOME/.zshrc"
link zsh/.zprofile             "$HOME/.zprofile"
link starship/starship.toml    "$HOME/.config/starship.toml"
link ghostty/config            "$HOME/.config/ghostty/config"
link git/.gitconfig            "$HOME/.gitconfig"
link git/.gitignore_global     "$HOME/.gitignore_global"
[[ -d $HOME/.ssh ]] || { run mkdir -p "$HOME/.ssh"; run chmod 700 "$HOME/.ssh"; }
link ssh/config                "$HOME/.ssh/config"

# ── 3. Git identity (kept out of the repo) ───────────────────────────────
bold "Git identity"
if [[ -f $HOME/.gitconfig.local ]]; then
  info "~/.gitconfig.local exists:"; sed 's/^/      /' "$HOME/.gitconfig.local"
else
  name="${GIT_NAME:-}"; email="${GIT_EMAIL:-}"
  [[ -n $name  ]] || read -rp "    Git name (e.g. Aditya Jha): " name
  [[ -n $email ]] || read -rp "    Work git email: " email
  if [[ $DRY_RUN == 1 ]]; then info "[dry-run] write ~/.gitconfig.local ($name <$email>)"
  else printf '[user]\n\tname = %s\n\temail = %s\n' "$name" "$email" > "$HOME/.gitconfig.local"; fi
fi
if [[ ! -f $HOME/.gitconfig-personal ]]; then
  pemail="${PERSONAL_EMAIL:-$PERSONAL_EMAIL_DEFAULT}"
  if [[ $DRY_RUN == 1 ]]; then info "[dry-run] write ~/.gitconfig-personal ($pemail, used under ~/personal/)"
  else printf '[user]\n\temail = %s\n' "$pemail" > "$HOME/.gitconfig-personal"; fi
fi

bold "SSH key"
if [[ -f $HOME/.ssh/id_ed25519 ]]; then
  info "exists"
else
  key_email="$(git config --file "$HOME/.gitconfig.local" user.email 2>/dev/null || echo "${GIT_EMAIL:-}")"
  run ssh-keygen -t ed25519 -C "$key_email" -f "$HOME/.ssh/id_ed25519"
fi

# ── 4. Languages ─────────────────────────────────────────────────────────
# Must happen before Neovim's first launch: Mason needs node (pyright, ts_ls,
# prettier, eslint_d) and go (gopls, goimports).
bold "Languages: Node (LTS) + Go via mise, Python via uv"
run mise use -g node@lts go@latest
# Node >= 25 no longer ships corepack, so install it from npm first.
run mise exec -- npm install -g corepack typescript tsx
run mise exec -- corepack enable            # pnpm / yarn, pinned per project
run uv python install 3.13
run uv tool install ruff

# ── 5. Neovim ────────────────────────────────────────────────────────────
bold "Neovim config"
if [[ -d $NVIM_DIR/.git ]]; then
  info "already cloned at $NVIM_DIR"
else
  run mkdir -p "$(dirname "$NVIM_DIR")"
  run git clone "$NVIM_REPO" "$NVIM_DIR"
fi
if [[ -L $HOME/.config/nvim && "$(readlink "$HOME/.config/nvim")" == "$NVIM_DIR" ]]; then
  info "ok      ~/.config/nvim"
else
  [[ -e $HOME/.config/nvim || -L $HOME/.config/nvim ]] && run rm -rf "$HOME/.config/nvim"
  run ln -s "$NVIM_DIR" "$HOME/.config/nvim"
  info "linked  ~/.config/nvim -> $NVIM_DIR"
fi

bold "Neovim Python host (Molten, debugger)"
NVIM_PY="$HOME/.local/share/nvim/py"
[[ -x $NVIM_PY/bin/python ]] || run uv venv "$NVIM_PY"
run uv pip install --python "$NVIM_PY" pynvim jupyter_client debugpy nbformat cairosvg pyperclip

bold "Neovim plugins (headless lazy sync)"
run nvim --headless "+Lazy! sync" +qa
# Lazy runs nvim-treesitter's :TSUpdate build asynchronously and the headless nvim exits
# before it finishes, leaving parsers older than their queries ("Invalid node type" errors).
run nvim --headless -c 'lua require("nvim-treesitter").update():wait(600000)' -c 'qa!'

# ── 6. Claude Code ───────────────────────────────────────────────────────
bold "Claude Code"
if have claude || [[ -x $HOME/.local/bin/claude ]]; then
  info "installed"
else
  run bash -c "curl -fsSL https://claude.ai/install.sh | bash"
fi

# ── 7. macOS keyboard defaults (fast key repeat for Vim) ─────────────────
if [[ ${SKIP_MACOS:-0} != 1 ]]; then
  bold "macOS keyboard defaults"
  run defaults write -g ApplePressAndHoldEnabled -bool false
  run defaults write -g KeyRepeat -int 2
  run defaults write -g InitialKeyRepeat -int 15
  info "log out and back in for key repeat to apply"
fi

# ── Done ─────────────────────────────────────────────────────────────────
bold "Done. Remaining manual steps:"
cat <<'EOF'
    1. gh auth login                 (choose SSH, upload ~/.ssh/id_ed25519.pub)
    2. Open Docker Desktop once to finish its setup (needs your password)
    3. claude                        (log in to Claude Code)
    4. Open Ghostty, run: nvim       (Mason installs LSPs/formatters on first file open)
       then :checkhealth
    5. System Settings > Keyboard > Keyboard Shortcuts > Modifier Keys: Caps Lock -> Escape
EOF
exit 0
