if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
fi

export HOMEBREW_PREFIX="${HOMEBREW_PREFIX:-/opt/homebrew}"
fpath+=("$HOMEBREW_PREFIX/share/zsh/site-functions")

if [[ -d "$HOME/.oh-my-zsh" ]]; then
  export ZSH="${ZSH:-$HOME/.oh-my-zsh}"
  plugins=(git zsh-interactive-cd zsh-autosuggestions colorize brew)
  source "$ZSH/oh-my-zsh.sh"
fi

if [[ -s "$HOMEBREW_PREFIX/opt/nvm/nvm.sh" ]]; then
  export NVM_DIR="${NVM_DIR:-$HOME/.nvm}"
  source "$HOMEBREW_PREFIX/opt/nvm/nvm.sh"
fi

if [[ -s "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh" ]]; then
  source "$HOMEBREW_PREFIX/share/zsh-syntax-highlighting/zsh-syntax-highlighting.zsh"
fi

[[ -d "$HOME/.opencode/bin" ]] && export PATH="$HOME/.opencode/bin:$PATH"

arc_worktree_bin="${ARCADIA_ROOT:-$HOME/arcadia}/ai/tools/arc_worktree/arc_wt"
[[ -d "$arc_worktree_bin" ]] && path=("$arc_worktree_bin" "${path[@]}")
unset arc_worktree_bin

if command -v pyenv >/dev/null 2>&1; then
  export PYENV_ROOT="${PYENV_ROOT:-$HOME/.pyenv}"
  eval "$(pyenv init - zsh)"
fi

export PNPM_HOME="${PNPM_HOME:-$HOME/Library/pnpm}"
[[ -d "$PNPM_HOME" ]] && path=("$PNPM_HOME" "${path[@]}")

[[ -r "${DOTFILES_HOME:-$HOME/Repos/dotfiles}/shell/java.sh" ]] && source "${DOTFILES_HOME:-$HOME/Repos/dotfiles}/shell/java.sh"

cursor() {
  open -a "/Applications/Cursor.app" "$@"
}
