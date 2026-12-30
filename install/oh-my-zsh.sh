#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
need git zsh
export ZSH="$HOME/.oh-my-zsh"
if [[ ! -f $ZSH/oh-my-zsh.sh ]]; then
    vacant "$ZSH"
    fetch https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh "$scratch/install"
    mkdir "$scratch/zdot"
    ZDOTDIR="$scratch/zdot" sh "$scratch/install" --unattended --keep-zshrc
fi
for p in zsh-autosuggestions zsh-syntax-highlighting zsh-completions; do
    clone "https://github.com/zsh-users/$p.git" "$ZSH/custom/plugins/$p"
done
clone https://github.com/romkatv/powerlevel10k.git "$ZSH/custom/themes/powerlevel10k"
test -r "$ZSH/oh-my-zsh.sh"
test -r "$ZSH/custom/themes/powerlevel10k/powerlevel10k.zsh-theme"
