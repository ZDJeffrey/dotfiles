#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
export NVM_DIR="$HOME/.nvm"
if [[ ! -s $NVM_DIR/nvm.sh ]]; then
    vacant "$NVM_DIR"
    need git
    fetch https://raw.githubusercontent.com/nvm-sh/nvm/v0.42.0/install.sh "$scratch/install"
    mkdir -p "$NVM_DIR"
    PROFILE=/dev/null METHOD=git bash "$scratch/install"
fi
set +u
. "$NVM_DIR/nvm.sh" --no-use
if ! nvm use --silent default; then
    nvm install --lts
    nvm alias default "$(node -v)"
fi
node --version
npm --version
