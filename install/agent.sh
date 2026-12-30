#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
[[ $# -gt 0 ]] || set -- codex agy
for name in "$@"; do
    case $name in
        codex|agy) ;;
        *) echo "Unknown agent: $name" >&2; exit 2 ;;
    esac
    if ! reuse "$name"; then
        vacant "$bin/$name"
        case $name in
            codex)
                fetch https://chatgpt.com/codex/install.sh "$scratch/codex.sh"
                CODEX_INSTALL_DIR="$bin" sh "$scratch/codex.sh" ;;
            agy)
                fetch https://antigravity.google/cli/install.sh "$scratch/agy.sh"
                HOME="$scratch" bash "$scratch/agy.sh" --dir "$bin" ;;
        esac
    fi
    "$name" --version
done
if ! command -v bwrap >/dev/null; then echo "Check sandbox availability with scripts/check.sh --verify agent"; fi
