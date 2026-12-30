path_prepend() {
    local dir="$1" rest="${PATH-}" entry
    PATH="$dir"
    [ -n "$rest" ] || return 0
    rest="$rest:"
    while [ -n "$rest" ]; do
        entry=${rest%%:*}
        rest=${rest#*:}
        if [ "$entry" != "$dir" ]; then
            PATH="$PATH:$entry"
        fi
    done
}

path_prepend "$HOME/.local/bin"
# Preserve an activated venv in nested shells.
if [ -n "${VIRTUAL_ENV:-}" ] && [ -d "$VIRTUAL_ENV/bin" ]; then
    path_prepend "$VIRTUAL_ENV/bin"
fi
export PATH
export EDITOR=vim VISUAL=vim TZ=Asia/Shanghai
export UV_VENV_SEED=1

proxy() {
    export http_proxy=http://127.0.0.1:17890
    export https_proxy=http://127.0.0.1:17890
    export all_proxy=socks5h://127.0.0.1:17890
}

unproxy() {
    unset http_proxy https_proxy all_proxy
}

export no_proxy="${no_proxy:-localhost,127.0.0.1,::1}"
if [ -r "$HOME/.config/shell/local.sh" ]; then
    . "$HOME/.config/shell/local.sh"
fi
