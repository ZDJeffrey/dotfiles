#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
if reuse zsh; then zsh --version; exit; fi
need cc make tar xz curl sha256sum
version=5.9.3
prefix="$opt/zsh/$version"
vacant "$prefix"
vacant "$bin/zsh"
fetch "https://downloads.sourceforge.net/project/zsh/zsh/$version/zsh-$version.tar.xz" \
    "$scratch/src.tar.xz" 460a07591097aab196da8befad6941e9495bd8412d1470e2fc3fac6b74d40c26
tar -xJf "$scratch/src.tar.xz" -C "$scratch"
cd "$scratch/zsh-$version"
./configure --prefix="$prefix"
make -j"${JOBS:-2}"
make install
"$prefix/bin/zsh" -fc 'zmodload zsh/terminfo && autoload +X compinit'
ln -s "$prefix/bin/zsh" "$bin/zsh"
zsh --version
