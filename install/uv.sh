#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
if ! reuse uv; then
    vacant "$bin/uv"
    vacant "$bin/uvx"
    fetch https://astral.sh/uv/install.sh "$scratch/install"
    UV_INSTALL_DIR="$bin" UV_NO_MODIFY_PATH=1 sh "$scratch/install"
fi
uv --version
uvx --version
