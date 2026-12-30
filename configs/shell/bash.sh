if shopt -q login_shell && [[ -t 0 && -z ${BASH_EXECUTION_STRING:-} ]] &&
    command -v zsh >/dev/null; then
    exec zsh -l
fi
