#!/usr/bin/env bash
set -eu
cd "$(dirname "$0")/.."
temp=$(mktemp -d)
trap 'rm -rf -- "$temp"' EXIT
export HOME="$temp/home with spaces" ZDOTDIR="$temp/home with spaces"
mkdir "$HOME"
bash scripts/deploy.sh --dry-run >/dev/null
[[ ! -e $HOME/.config ]]
bash scripts/init.sh dirs
printf 'initial\n' > "$HOME/.bashrc"
ln -s missing "$HOME/.vimrc"
bash scripts/deploy.sh --all
[[ $(cat "$HOME/.bashrc") == initial && -L $HOME/.vimrc && ! -e $HOME/missing ]]
[[ ! -e $HOME/.config/shell/local.sh && ! -L $HOME/.tmux.conf ]]
echo '# local customization' >> "$HOME/.tmux.conf"
bash scripts/deploy.sh --all >/dev/null
bash scripts/deploy.sh --diff tmux | grep 'local customization'
bash scripts/deploy.sh local
echo 'export TEST_ID=local' > "$HOME/.config/shell/local.sh"
bash scripts/deploy.sh local >/dev/null
bash -ec '. "$HOME/.config/shell/common.sh"; . "$HOME/.config/shell/common.sh"; [[ $TEST_ID == local && $UV_VENV_SEED == 1 && $PATH == "$HOME/.local/bin:"* ]]; PATH=/one:/two:/two; path_prepend /two; [[ $PATH == /two:/one ]]'
if command -v zsh >/dev/null; then
    zsh -c '[[ $TEST_ID == local && $EDITOR == vim ]]'
fi
bash scripts/check.sh dirs --json | grep -q '"fail":0'
rc=0
bash scripts/check.sh invalid 2>/dev/null || rc=$?
[[ $rc == 2 ]]
mv "$HOME/tmp" "$HOME/temp"
rc=0
bash scripts/check.sh --json dirs > "$temp/out" || rc=$?
[[ $rc == 1 ]]
grep -q '"fail":1' "$temp/out"
mv "$HOME/.config" "$HOME/old"
ln -s "$HOME/old" "$HOME/.config"
bash scripts/deploy.sh shell | grep -q 'link:'
echo 'Smoke tests passed'
