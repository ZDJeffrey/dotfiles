#!/usr/bin/env bash
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
modules=(zsh oh-my-zsh tmux uv nvm tools)
case ${1:-} in
    -h|--help) echo 'Usage: bash scripts/init.sh [--all|dirs zsh oh-my-zsh tmux uv nvm tools mihomo agent]'; exit 0 ;;
    --all) [[ $# == 1 ]] || exit 2; modules+=(mihomo agent) ;;
    '') ;;
    *) modules=("$@") ;;
esac
for m in "${modules[@]}"; do
    case $m in
        dirs|zsh|oh-my-zsh|tmux|uv|nvm|tools|mihomo|agent) ;;
        *) echo "Unknown module: $m" >&2; exit 2 ;;
    esac
done
mkdir -p "$HOME"/{code,data/datasets,data/models,tmp,.local/bin,.local/opt,.config,.cache}
export PATH="$HOME/.local/bin:$PATH"
failed=()
for m in "${modules[@]}"; do
    [[ $m != dirs ]] || continue
    echo "== $m =="
    bash "$root/install/$m.sh" || failed+=("$m")
done
if (( ${#failed[@]} )); then
    echo "Failed: ${failed[*]}" >&2
    exit 1
fi
echo "Ready for scripts/deploy.sh --dry-run"
