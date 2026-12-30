# Linux dotfiles

Copy portable configuration into your own home directory. Updating this checkout does not update deployed files. No sudo, automatic backups, SSH key generation, service activation or account login.

## Start here

Use Bash on Linux. The tested target is x86_64 Ubuntu with a writable HOME. Check Git, curl, CA certificates, GNU coreutils, tar, gzip, xz, Perl and internet access first. Building Zsh also needs a C compiler, make and ncurses development files. The tree fallback needs dpkg-deb. Install missing system prerequisites with your administrator. Review the scripts before running them. Release downloads are pinned with SHA-256 where specified; vendor installers and latest package-manager versions can change.

Run each step from the repository root. The initial check may exit 1 when software is missing.

```bash
bash scripts/check.sh
bash scripts/init.sh
bash scripts/deploy.sh --dry-run
bash scripts/deploy.sh --all
```

Keep the old terminal open. Inspect skipped files, merge the necessary lines by hand and verify a **second login**. An existing Bash startup file can otherwise leave your tools off PATH.

```bash
bash scripts/check.sh --verify --network --json
```

## Install

`scripts/init.sh` creates ~/code, ~/data/{datasets,models}, ~/tmp, ~/.local/{bin,opt}, ~/.config and ~/.cache. The default modules are zsh, oh-my-zsh, tmux, uv, nvm and tools. `--all` adds mihomo and agent. Supply module names to run a subset in the given order. `dirs` only creates directories. Existing programs are reused. Review the reported paths before assuming a particular executable is in use.

```bash
bash scripts/init.sh dirs
bash scripts/init.sh zsh oh-my-zsh tmux
bash install/uv.sh
bash install/tools.sh ripgrep fd tree jq yq cloc ruff shellcheck hyperfine ast-grep
bash install/agent.sh codex
bash install/agent.sh agy
bash install/mihomo.sh
```

Individual installers also work independently. Run them with Bash. Use the existing proxy environment if required. Software installed under ~/.local/bin becomes visible in new shells after deployment. To use it immediately:

```bash
export PATH="$HOME/.local/bin:$PATH"
```

Zsh installs under ~/.local/opt/zsh/VERSION when absent. Binary entry points may use links. The ast-grep tool has a private uv directory so that only ast-grep, never its sg alias, is exposed. Leave its private bin off PATH.

## Deploy

Use `bash scripts/deploy.sh MODULE...`. No arguments or `--dry-run` preview the plan. `--all` selects only shell, vim and tmux. Files are created with a private umask. Existing files, directories and links are skipped. A missing destination under a linked directory requires manual review. The check and deployment scripts never source Git or proxy credentials.

| Module | Source | Destination |
| --- | --- | --- |
| shell | configs/shell/{profile,bashrc,zshenv,zshrc} | ~/.profile, ~/.bashrc, ~/.zshenv, ~/.zshrc |
| shell | configs/shell/{common.sh,bash.sh,zsh.sh,p10k.zsh} | ~/.config/shell/ |
| vim | configs/vim/vimrc | ~/.vimrc |
| tmux | configs/tmux/tmux.conf | ~/.tmux.conf |
| local | configs/shell/local.sh.example | ~/.config/shell/local.sh |
| git | configs/git/gitconfig.example | ~/.gitconfig.example only |
| mihomo | configs/mihomo/mihomo.service | ~/.config/systemd/user/mihomo.service |

- For existing Bash files, source ~/.config/shell/common.sh **before** the non-interactive return and source bash.sh only in the interactive part. Check which login profile Bash actually uses. Preserve any site-specific modules.
- For existing Zsh files, source common.sh from ~/.zshenv and zsh.sh from ~/.zshrc. Remove duplicate plugin initialization manually. Do not load a second copy of nvm.sh.
- Enable proxy or mirror settings only in your private local.sh. On a shared HOME scope them to the intended host. Keep tokens, providers and SSH keys outside this repository.
- Set your own Git identity with `git config --global`. Check SSH keys manually. No personal details are deployed.
- Review the Mihomo unit, its host condition and its executable path before activation. Supply a private config and verify it first.
- tmux enables OSC 52 writes from pane applications. Use `set -s set-clipboard external` if you only want tmux to send clipboard updates.

## Verify

`bash scripts/check.sh [--json] [--verify] [--network] [MODULE ...]` uses Bash and common system utilities. No Python or jq is needed to produce JSON.

| Option | Scope |
| --- | --- |
| no options | Offline inspection of the caller's actual PATH, directories and prerequisites |
| --verify | Run installed commands and selected startup files, test temporary tmux, NVM, Vim and sandbox capabilities as applicable. Use only with trusted configs. |
| --network | Request public HTTPS endpoints when the network module is selected |
| both flags | Also create a temporary seeded venv for the python module |
| --json | One JSON object on stdout, schema_version 1, hostname, checks and summary |

Modules: system, dirs, shell, terminal, git, network, python, node, tools, agent. Selecting only agent makes absent CLIs failures. Exit codes: 0 for no failures, 1 for missing or failing checks, 2 for invalid arguments or temporary directory setup failure. A warning can be expected for lazy NVM commands in a non-interactive shell. Source "$HOME/.nvm/nvm.sh" explicitly in automation that needs Node.js. CLI authentication, rendering, clipboard delivery and disconnect/reconnect require separate checks.

## Maintain

```bash
git status --short
git pull --ff-only
bash scripts/deploy.sh --diff
bash tests/smoke.sh
```

Review diffs privately and copy individual changes by hand. Local files can contain private values. For an isolated ast-grep upgrade:

```bash
UV_TOOL_DIR="$HOME/.local/opt/ast-grep/tools" \
UV_TOOL_BIN_DIR="$HOME/.local/opt/ast-grep/bin" \
uv tool upgrade ast-grep-cli
```
