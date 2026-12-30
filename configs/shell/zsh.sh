if [[ -r "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh" ]]; then
    source "${XDG_CACHE_HOME:-$HOME/.cache}/p10k-instant-prompt-${(%):-%n}.zsh"
fi

export SHELL="$(command -v zsh)"
export ZSH="$HOME/.oh-my-zsh"
[[ -r "$ZSH/oh-my-zsh.sh" ]] || return 0

zstyle ':omz:update' mode disabled
zstyle ':omz:plugins:nvm' lazy yes

ZSH_THEME=""
if [[ -r "$ZSH/custom/themes/powerlevel10k/powerlevel10k.zsh-theme" && -r "$HOME/.config/shell/p10k.zsh" ]]; then
    ZSH_THEME="powerlevel10k/powerlevel10k"
fi

plugins=(git uv nvm)
for plugin in zsh-autosuggestions zsh-syntax-highlighting; do
    [[ -d "$ZSH/custom/plugins/$plugin" ]] && plugins+=("$plugin")
done
unset plugin
fpath+=("$ZSH/custom/plugins/zsh-completions/src")
source "$ZSH/oh-my-zsh.sh"
if [[ -n "$ZSH_THEME" ]]; then
    source "$HOME/.config/shell/p10k.zsh"
fi
