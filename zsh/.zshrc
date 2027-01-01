typeset -U path PATH
path=("$HOME/.local/bin" $path)

# Ask for project trust before Powerlevel10k redirects terminal input.
source "$HOME/.config/zsh/venv.zsh"

if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
  source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="powerlevel10k/powerlevel10k"
plugins=(
  git
  zsh-autosuggestions
  zsh-syntax-highlighting
)
source "$ZSH/oh-my-zsh.sh"

[[ -n $TTY ]] && export GPG_TTY="$TTY"

[[ -r ~/.p10k.zsh ]] && source ~/.p10k.zsh
