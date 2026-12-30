# Shared by the Linux installers.
set -euo pipefail
bin="$HOME/.local/bin"
opt="$HOME/.local/opt"
export PATH="$bin:$PATH"
export GIT_TERMINAL_PROMPT=0
export GIT_HTTP_LOW_SPEED_LIMIT=1 GIT_HTTP_LOW_SPEED_TIME=45
mkdir -p "$bin" "$opt"
scratch=$(mktemp -d)
trap 'rm -rf -- "$scratch"' EXIT

need() {
    local tool
    for tool in "$@"; do
        command -v "$tool" >/dev/null || { echo "Missing prerequisite: $tool" >&2; exit 1; }
    done
}
reuse() {
    command -v "$1" >/dev/null || return 1
    echo "[USE] $(command -v "$1")"
}
vacant() {
    if [[ -e $1 || -L $1 ]]; then echo "Target already exists: $1" >&2; exit 1; fi
}
fetch() {
    need curl
    curl -qfsSL --proto '=https' --proto-redir '=https' --connect-timeout 12 --retry 2 "$1" -o "$2"
    if [[ -n ${3:-} ]]; then
        need sha256sum
        printf '%s  %s\n' "$3" "$2" | sha256sum -c -
    fi
}
release() {
    local name=$1 repo=$2 tag=$3 asset=$4 digest=$5 source="$scratch/$1"
    if [[ $name != cloc && $(uname -sm) != 'Linux x86_64' ]]; then
        echo "No verified build for $name on $(uname -sm)" >&2; exit 1
    fi
    vacant "$bin/$name"
    fetch "https://github.com/$repo/releases/download/$tag/$asset" "$scratch/download" "$digest"
    case "$asset" in
        *.tar.gz)
            need tar gzip
            tar -xzf "$scratch/download" -C "$scratch" "${6:-$name}"
            source="$scratch/${6:-$name}" ;;
        *.gz) need gzip; gzip -dc "$scratch/download" > "$source" ;;
        *) source="$scratch/download" ;;
    esac
    install -m 755 "$source" "$bin/$name"
}
clone() {
    local url=$1 dir=$2
    shift 2
    if [[ -d $dir/.git ]]; then echo "[USE] $dir"; return; fi
    vacant "$dir"
    need git
    git clone --depth=1 "$@" "$url" "$dir"
}
