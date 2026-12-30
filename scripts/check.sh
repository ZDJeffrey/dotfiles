#!/usr/bin/env bash
# Inspect the caller's PATH unchanged. Diagnostics never include config contents.
set -u
json=0 verify=0 network=0
modules=()
for arg in "$@"; do
    case $arg in
        --json) json=1 ;;
        --network) network=1 ;;
        --verify) verify=1 ;;
        -h|--help) echo 'Usage: bash scripts/check.sh [--json] [--verify] [--network] [system dirs shell terminal git network python node tools agent]'; exit 0 ;;
        system|dirs|shell|terminal|git|network|python|node|tools|agent) modules+=("$arg") ;;
        *) echo "Unknown argument: $arg" >&2; exit 2 ;;
    esac
done
if (( ! ${#modules[@]} )); then modules=(system dirs shell terminal git network python node tools agent); fi
tmp=
if (( verify )); then
    tmp=$(mktemp -d) || exit 2
    trap 'rm -rf -- "$tmp"' EXIT
fi
quote() {
    local v=$1
    v=${v//\\/\\\\}
    v=${v//\"/\\\"}
    v=${v//[[:cntrl:]]/?}
    printf '"%s"' "$v"
}
pass=0 warn=0 fail=0 skip=0 sep=
if (( json )); then printf '{"schema_version":1,"hostname":%s,"checks":[' "$(quote "${HOSTNAME:-unknown}")"; fi
report() {
    local status=$2
    case "$status" in
        pass) ((++pass)) ;; warn) ((++warn)) ;; fail) ((++fail)) ;; skip) ((++skip)) ;;
    esac
    if (( json )); then
        printf '%s{"id":"%s","status":"%s","message":"%s"' "$sep" "$1" "$status" "$3"
        if [[ -n ${4:-} ]]; then printf ',"path":%s' "$(quote "$4")"; fi
        if [[ -n ${5:-} ]]; then printf ',"version":%s' "$(quote "$5")"; fi
        printf '}'
        sep=,
    else
        printf '%-5s %-32s %s\n' "$status" "$1" "$3"
    fi
}
probe() {
    local id=$1 level=$2 msg=$3
    shift 3
    if "$@" >/dev/null 2>&1; then report "$id" pass OK; else report "$id" "$level" "$msg"; fi
}
binary() {
    local file ver="" result rc=0
    file=$(type -P "$1") || { report "$m.$1" "${2:-fail}" "Missing on PATH"; return; }
    if (( verify )); then
        case $1 in
            tmux) result=$("$file" -V 2>/dev/null) || rc=$? ;;
            mihomo) result=$("$file" -v 2>/dev/null) || rc=$? ;;
            *) result=$("$file" --version 2>/dev/null) || rc=$? ;;
        esac
        if (( rc )); then report "$m.$1" "${2:-fail}" "Cannot run version probe" "$file"; return; fi
        if [[ $result =~ ([0-9]+[.][0-9]+[.0-9a-z-]*) ]]; then ver=${BASH_REMATCH[1]}; fi
    fi
    if (( json )); then report "$m.$1" pass "On PATH" "$file" "$ver"; else report "$m.$1" pass "$file $ver"; fi
}
venv_test() (
    cd "$tmp" || exit 1
    UV_VENV_SEED=1 uv venv --no-cache --no-python-downloads --python python3 || exit 1
    .venv/bin/python -m pip --version && uv pip check --python .venv/bin/python
)
for m in "${modules[@]}"; do
    case $m in
    system)
        if (( ! json )); then uname -sm; getconf GNU_LIBC_VERSION 2>/dev/null || :; df -PT "$HOME"; fi
        probe system.platform warn 'Only Linux x86_64 release assets tested' test "$(uname -sm)" = 'Linux x86_64'
        probe system.utf8 warn 'Check locale charmap' test "$(locale charmap 2>/dev/null)" = UTF-8
        probe system.timezone warn 'Expected UTC+08' test "$(date +%z)" = +0800 ;;
    dirs)
        for d in code data/datasets data/models tmp .local/bin .local/opt .config .cache; do
            if [[ -d $HOME/$d && -w $HOME/$d ]]; then report "dirs.$d" pass OK
            else report "dirs.$d" fail "Missing or not writable"; fi
        done ;;
    shell)
        binary bash; binary zsh
        case ":$PATH:" in
            *":$HOME/.local/bin:"*) report shell.path pass OK ;;
            *) report shell.path fail 'Missing ~/.local/bin in caller PATH' ;;
        esac
        for f in common.sh bash.sh zsh.sh p10k.zsh; do
            case $f in bash.sh|common.sh) parser=bash ;; *) parser=zsh ;; esac
            probe "shell.$f" fail 'Missing or invalid syntax' "$parser" -n "$HOME/.config/shell/$f"
        done
        probe shell.omz fail 'Install Oh My Zsh' test -r "$HOME/.oh-my-zsh/oh-my-zsh.sh"
        for p in zsh-autosuggestions zsh-completions zsh-syntax-highlighting; do
            probe "shell.$p" fail 'Install plugin' test -d "$HOME/.oh-my-zsh/custom/plugins/$p"
        done
        probe shell.theme fail 'Install Powerlevel10k' test -r "$HOME/.oh-my-zsh/custom/themes/powerlevel10k/powerlevel10k.zsh-theme"
        if (( verify )); then
            probe shell.remote fail 'Check PATH before interactive return in .bashrc' env PATH=/usr/bin:/bin bash --noprofile --norc -c '. "$HOME/.bashrc"; case ":$PATH:" in *":$HOME/.local/bin:"*) exit 0;; *) exit 1;; esac'
            probe shell.zshenv fail 'Check .zshenv' zsh -c '[[ $EDITOR == vim && $UV_VENV_SEED == 1 ]]'
        fi ;;
    terminal)
        binary vim; binary tmux
        probe terminal.terminfo warn 'Check tmux-256color' infocmp tmux-256color
        probe terminal.theme warn 'Install Catppuccin' test -f "$HOME/.config/tmux/plugins/catppuccin/tmux/catppuccin.tmux"
        if (( verify )); then
            probe terminal.vim fail 'Check .vimrc' vim -n -i NONE -es -u "$HOME/.vimrc" -c 'qa!'
            if tmux -S "$tmp/tmux" -f "$HOME/.tmux.conf" new-session -d -s check 'sleep 8' >/dev/null 2>&1; then
                probe terminal.tmux_config fail 'Check tmux base-index' test "$(tmux -S "$tmp/tmux" show-options -gv base-index 2>/dev/null)" = 1
                tmux -S "$tmp/tmux" kill-server >/dev/null 2>&1
            else report terminal.tmux_config fail 'Temporary tmux could not start'; fi
        fi ;;
    git)
        binary git
        for key in user.name user.email; do probe "git.$key" warn 'Set Git identity manually' git config --global --get "$key"; done
        if compgen -G "$HOME/.ssh/*.pub" >/dev/null; then report git.ssh pass 'Public key present'
        else report git.ssh warn 'Check existing key or SSH agent'; fi ;;
    network)
        binary mihomo skip
        if (( network )); then
            for site in github.com pypi.org registry.npmjs.org mirrors.ustc.edu.cn huggingface.co; do
                probe "network.$site" warn 'Check HTTPS, proxy and DNS' curl -qfsSL --max-time 12 -o /dev/null "https://$site/"
            done
        else report network.https skip 'Use --network'; fi ;;
    python)
        binary uv; binary uvx
        probe python.seed warn 'Check UV_VENV_SEED' test "${UV_VENV_SEED:-}" = 1
        if (( verify && network )); then
            probe python.venv fail 'Check Python, index and seed' venv_test
        else report python.venv skip 'Use --verify --network'; fi ;;
    node)
        probe node.nvm fail 'Check ~/.nvm' test -s "$HOME/.nvm/nvm.sh"
        binary node warn; binary npm warn
        if (( verify )); then
            probe node.default fail 'Check NVM default alias' bash -c 'export NVM_DIR="$HOME/.nvm"; . "$NVM_DIR/nvm.sh" --no-use && nvm use --silent default && node -v && npm -v'
        fi ;;
    tools)
        for tool in rg fd tree jq yq cloc shellcheck ruff hyperfine ast-grep; do
            binary "$tool"
        done
        if [[ -x /usr/bin/sg && ! $(type -P sg) -ef /usr/bin/sg ]]; then
            report tools.sg fail 'System sg is shadowed'
        else report tools.sg pass 'No system conflict'; fi ;;
    agent)
        for cli in codex agy; do
            if type -P "$cli" >/dev/null; then binary "$cli"
            elif (( ${#modules[@]} == 1 )); then report "agent.$cli" fail 'Missing on PATH'
            else report "agent.$cli" skip 'Optional agent not on PATH'; fi
        done
        binary bwrap warn
        if (( verify )); then
            probe agent.namespace warn 'Check host namespace policy' unshare --user --map-root-user true
            if type -P codex >/dev/null; then
                probe agent.login warn 'Check codex login status' codex login status
                probe agent.sandbox fail 'Run codex sandbox -- /usr/bin/true' codex sandbox -- /usr/bin/true
            fi
        fi ;;
    esac
done
if (( json )); then
    printf '],"summary":{"pass":%d,"warn":%d,"fail":%d,"skip":%d}}\n' "$pass" "$warn" "$fail" "$skip"
else
    printf 'pass=%d warn=%d fail=%d skip=%d\n' "$pass" "$warn" "$fail" "$skip"
fi
(( ! fail ))
