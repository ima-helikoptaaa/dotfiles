# ── oh-my-zsh (git aliases + completion) ───────────────
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME=""            # starship draws the prompt
CASE_SENSITIVE="true"
plugins=(git)
source $ZSH/oh-my-zsh.sh

# ── Environment ────────────────────────────────────────
export EDITOR=nvim
export VISUAL=nvim
export WORK_MACHINE=1   # nvim: disables wakatime / neocursor / avante
export PATH="$HOME/.local/bin:$HOME/go/bin:$PATH"

# ── Tools ──────────────────────────────────────────────
eval "$(mise activate zsh)"     # node + go
eval "$(zoxide init zsh)"       # `z <dir>`
eval "$(starship init zsh)"
source <(fzf --zsh)             # Ctrl-R history, Ctrl-T files
source /opt/homebrew/share/zsh-autosuggestions/zsh-autosuggestions.zsh
source /opt/homebrew/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh

# ── Aliases ────────────────────────────────────────────
alias ls='eza --icons --group-directories-first'
alias ll='eza -lah --icons --git --group-directories-first'
alias cat='bat --paging=never'
alias vim=nvim

# Machine-specific additions (not tracked in git)
[ -f ~/.zshrc.local ] && source ~/.zshrc.local
