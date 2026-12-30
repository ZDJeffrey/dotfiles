#!/usr/bin/env bash
. "$(dirname "$0")/lib.sh"
[[ $# -gt 0 ]] || set -- ripgrep fd tree jq yq cloc ruff shellcheck hyperfine ast-grep
for tool in "$@"; do
    case $tool in
        ripgrep|rg) name=rg ;;
        fd|tree|jq|yq|cloc|ruff|shellcheck|hyperfine|ast-grep) name="$tool" ;;
        *) echo "Unknown tool: $tool" >&2; exit 2 ;;
    esac
    if ! reuse "$name"; then
        case $name in
            rg) release rg BurntSushi/ripgrep 16.0.0 \
                ripgrep-16.0.0-x86_64-unknown-linux-musl.tar.gz \
                54268ab4643c00a290a29b0086066d64b3f56236dd805ec64629a86f9bd29fd0 ripgrep-16.0.0-x86_64-unknown-linux-musl/rg ;;
            fd)
                if command -v fdfind >/dev/null; then
                    vacant "$bin/fd"
                    ln -s "$(command -v fdfind)" "$bin/fd"
                else
                    release fd sharkdp/fd v10.5.2 \
                        fd-v10.5.2-x86_64-unknown-linux-musl.tar.gz \
                        7e2d07fa2b8807642aaec67b7e2972a9fbe4db26fcb340a7372392db42b26694 fd-v10.5.2-x86_64-unknown-linux-musl/fd
                fi ;;
            jq) release jq jqlang/jq jq-1.8.2 \
                jq-linux-amd64 \
                b1c22172dd303f3be49e935aa56aa48a8b7a46e0bc838b4997d3bb451495870f ;;
            yq) release yq mikefarah/yq v4.55.1 \
                yq_linux_amd64 \
                6e92be74575f4a03255b0aff9f7fcba37071a26c955387d4f62ca21ed4e190e9 ;;
            hyperfine) release hyperfine sharkdp/hyperfine v2.0.0 \
                hyperfine-v2.0.0-x86_64-unknown-linux-musl.tar.gz \
                38e59087bd65520930a13cf513d8a493b7043741e8ad62349a8a9929eb61bc5c hyperfine-v2.0.0-x86_64-unknown-linux-musl/hyperfine ;;
            cloc)
                need perl
                release cloc AlDanial/cloc v2.12 \
                    cloc-2.12.pl \
                    621592d34f835ef178115a1643f15ebc8e73ec1d47b5484c46376fc15b78f03e ;;
            tree)
                need dpkg-deb
                [[ $(uname -sm) == 'Linux x86_64' ]] || { echo 'Install tree for your platform.' >&2; exit 1; }
                vacant "$bin/tree"
                fetch https://deb.debian.org/debian/pool/main/t/tree/tree_2.1.0-1_amd64.deb \
                    "$scratch/tree.deb" 4c0dc6088e801285717bae2a98a7672f1e4d2eed4e918355987bc6617a8f490b
                dpkg-deb -x "$scratch/tree.deb" "$scratch/tree"
                install -m 755 "$scratch/tree/usr/bin/tree" "$bin/tree" ;;
            shellcheck|ruff)
                need uv
                vacant "$bin/$name"
                pkg="$name"
                if [[ $name == shellcheck ]]; then pkg=shellcheck-py; fi
                UV_TOOL_BIN_DIR="$bin" uv tool install "$pkg" ;;
            ast-grep)
                need uv
                vacant "$bin/ast-grep"
                UV_TOOL_DIR="$opt/ast-grep/tools" UV_TOOL_BIN_DIR="$opt/ast-grep/bin" \
                    uv tool install ast-grep-cli
                ln -s "$opt/ast-grep/bin/ast-grep" "$bin/ast-grep" ;;
        esac
    fi
    if [[ $name == yq ]]; then
        yq --version | grep -F 'mikefarah/yq' || { echo 'Need Mike Farah yq v4' >&2; exit 1; }
    else
        "$name" --version
    fi
done
