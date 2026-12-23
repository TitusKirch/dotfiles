# dotfiles

Personal dotfiles, managed with [chezmoi](https://chezmoi.io). `.chezmoiroot` points at `home/`: only that folder reaches a machine, everything else is repository tooling.

> [!IMPORTANT]
> **This repository is public, and so is its history.** Never add secrets, host names, IP addresses, internal domains, customer names or licensed files such as paid themes. Machine-local values belong in `~/.config/shell/local.sh`, which is not managed. Never commit with `--no-verify`: the hook is what checks this.

## Commands

- `pnpm check` lints, formats and typechecks the tooling.
- `pnpm check:dotfiles` renders the dotfiles into a temporary home and checks the shell files.
- `pnpm check:public` searches for secrets and for the names in `~/.config/dotfiles/private-names`.
- `mise install` provides chezmoi, gitleaks and shellcheck. zsh comes from the system.

## Rules

- Never run `chezmoi apply` or `chezmoi update` unless asked: it changes the real home. Show `chezmoi diff` first.
- Edit the files in `home/`, never the rendered ones in `~`.
- Use `$HOME`, never a fixed home path. Everything has to work on Linux and macOS, as root and as a normal user.
- Guard every tool in `.zshrc`, so that a shell starts without it.
- Prefer a check at runtime over a template. There are no roles: workstation and laptop get the same, servers belong to Ansible.
- `path.sh` and the scripts are POSIX sh, `update-agents` has to run on bash 3.2.
- Do not alias standard commands such as `ls` or `cat`: coding agents inherit the aliases.
- zsh plugins and GitHub Actions are pinned to a commit.
- `.claude/settings.json` and `.codex/rules/default.rules` change together. `pnpm check:policy` proves it.
- Branch off `main` and open the PR against `main`. There are no releases. Conventional Commits, in English.
