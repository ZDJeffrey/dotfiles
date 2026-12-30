#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
if ! reuse mihomo; then
    release mihomo MetaCubeX/mihomo v1.19.36 \
    mihomo-linux-amd64-compatible-v1.19.36.gz \
    fd5dffb1d8b3a9428fc63b42dc31c7620165cb46a76e0fe313eb1d41ef4d0f69
fi
mihomo -v
if [[ ! -x $bin/mihomo ]]; then echo 'Adjust the unit ExecStart to the existing executable.'; fi
