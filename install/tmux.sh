#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
if ! reuse tmux; then
    release tmux tmux/tmux-builds v3.8a \
    tmux-3.8a-linux-x86_64.tar.gz \
    246a351ab97115f5ed73b76e34cf483e7fdfbee36ba0b1d2ccac6b3210b59c20
fi
tmux -V
version=$(tmux -V | cut -d' ' -f2)
if [[ $version =~ ^([0-9]+)\.([0-9]+) ]] && (( BASH_REMATCH[1] < 3 || (BASH_REMATCH[1] == 3 && BASH_REMATCH[2] < 2) )); then
    echo 'Use tmux 3.2+ for the supplied theme.' >&2
    exit 1
fi
clone https://github.com/catppuccin/tmux.git "$HOME/.config/tmux/plugins/catppuccin/tmux" -b v2.1.3
test -r "$HOME/.config/tmux/plugins/catppuccin/tmux/catppuccin.tmux"
