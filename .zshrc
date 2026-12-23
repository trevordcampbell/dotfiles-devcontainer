# Portable interactive shell configuration for Linux development containers.

typeset -U path fpath
export ZSH="${ZSH:-${HOME}/.oh-my-zsh}"
ZSH_THEME=""
plugins=()
zstyle ':omz:update' mode disabled  # The image owns Oh My Zsh.

if [[ -r "${ZSH}/oh-my-zsh.sh" ]]; then
  source "${ZSH}/oh-my-zsh.sh"
fi

# Prefer the authenticated Wunderbarcode image installation, then the conventional
# Oh My Zsh custom-theme and system-wide locations used by other devcontainers.
powerlevel10k_candidates=(
  /usr/local/share/powerlevel10k/powerlevel10k.zsh-theme
  "${ZSH_CUSTOM:-${ZSH}/custom}/themes/powerlevel10k/powerlevel10k.zsh-theme"
  /usr/share/powerlevel10k/powerlevel10k.zsh-theme
)
for powerlevel10k_theme in "${powerlevel10k_candidates[@]}"; do
  if [[ -r "${powerlevel10k_theme}" ]]; then
    source "${powerlevel10k_theme}"
    break
  fi
done
unset powerlevel10k_candidates powerlevel10k_theme

p10k_config="${ZDOTDIR:-${HOME}}/.p10k.zsh"
[[ -r "${p10k_config}" ]] && source "${p10k_config}"
unset p10k_config

# Preserve older image-provided integration when fzf predates --zsh.
if (( $+commands[fzf] )) && fzf_init=$(fzf --zsh 2>/dev/null); then
  eval "$fzf_init"
elif [[ -r ~/.fzf.zsh ]]; then
  source ~/.fzf.zsh
fi
unset fzf_init

# Keep the same shortcuts with either eza or the system ls.
if (( $+commands[eza] )); then
  alias ls='eza --icons=auto --classify=auto --group-directories-first --time-style=long-iso --group --git'
  alias l='ls --git-ignore'
  alias ll='ls --header --long'
  alias lt='ls --tree'
else
  alias l='ls'
  alias ll='ls -lh'
  alias lt='ls -R'
fi
alias la='ls -a'
alias lla='ll -a'
alias lta='lt -a'

if [[ -d ~/dotfiles/.git ]]; then
  alias dotfiles='git -C "$HOME/dotfiles"'
fi
