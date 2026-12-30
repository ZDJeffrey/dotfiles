#!/usr/bin/env bash
set -eu
root=$(cd "$(dirname "$0")/../configs" && pwd)
defaults=(shell vim tmux)
mode=copy
usage() {
    echo 'Usage: bash scripts/deploy.sh [--dry-run|--diff] [--all|shell vim tmux local git mihomo]'
}
[[ $# -gt 0 ]] || mode=preview
modules=()
for arg in "$@"; do
    case $arg in
        --help|-h) usage; exit 0 ;;
        --dry-run) mode=preview ;;
        --diff) mode="diff" ;;
        --all) modules+=("${defaults[@]}") ;;
        shell|vim|tmux|local|git|mihomo) modules+=("$arg") ;;
        *) usage >&2; exit 2 ;;
    esac
done
if (( ! ${#modules[@]} )); then modules=("${defaults[@]}"); fi
umask 077
deploy() {
    local src="$root/$1" dest="$HOME/$2" dir="$HOME" part rc
    local -a parts
    IFS=/ read -ra parts <<< "$2"
    for part in "${parts[@]}"; do
        dir="$dir/$part"
        if [[ -L "$dir" ]]; then echo "[SKIP] $2 (link: $dir)"; return; fi
    done
    if [[ -e "$dest" ]]; then
        if [[ $mode == diff && -f $dest && $1 != *.example ]]; then
            diff -u "$dest" "$src" || { rc=$?; [[ $rc == 1 ]] || return "$rc"; }
        else
            echo "[SKIP] $2 (exists)"
        fi
    elif [[ $mode != copy ]]; then
        echo "[MISSING] $2"
    else
        mkdir -p "$(dirname "$dest")"
        (set -C; cat "$src" > "$dest")
        echo "[CREATED] $2"
    fi
}
for m in "${modules[@]}"; do
    case $m in
        shell)
            for f in common.sh bash.sh zsh.sh p10k.zsh; do deploy shell/"$f" .config/shell/"$f"; done
            for f in bashrc profile zshenv zshrc; do deploy shell/"$f" ".$f"; done ;;
        vim) deploy vim/vimrc .vimrc ;;
        tmux) deploy tmux/tmux.conf .tmux.conf ;;
        local) deploy shell/local.sh.example .config/shell/local.sh ;;
        git) deploy git/gitconfig.example .gitconfig.example ;;
        mihomo) deploy mihomo/mihomo.service .config/systemd/user/mihomo.service ;;
    esac
done
