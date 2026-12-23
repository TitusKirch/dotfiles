<div align="center">

# 🏠 dotfiles

**My shell, prompt and CLI tools, the same on every machine**

</div>

---

```bash
sh -c "$(curl -fsLS get.chezmoi.io)" -- -b ~/.local/bin init TitusKirch
~/.local/bin/chezmoi diff    # see what would change
~/.local/bin/chezmoi apply
```

chezmoi asks once for the role of the machine: `workstation` or `server`.

> [!WARNING]
> These are my personal settings, and applying them replaces your `.zshrc` and `.zprofile`. Read them and take what you like instead of running them as they are.

## ✨ What's in the box

- **🐚 zsh** with Oh My Zsh, autosuggestions and syntax highlighting
- **🚀 [Starship](https://starship.rs)** prompt in Dracula colours: host, path, branch, git status, Node or PHP version and duration
- **🧰 [mise](https://mise.jdx.dev)** for Node and the tools: fzf, zoxide, eza, bat and delta
- **📦 Own CLIs**: [forgemap](https://github.com/kirchDev/forgemap), [bumpthis](https://github.com/kirchDev/bumpthis) and [gitignore-sync](https://github.com/kirchDev/gitignore-sync)
- **🧠 Agent skills** for Claude Code and Codex, fetched and linked by mise
- **🤖 `update-agents`** keeps herdr-core, Claude Code, Codex, the mise tools and the skills current, once a day in the background
- **📊 Dashboard** that brings btop back in its [Herdr](https://herdr.dev) pane after a reboot

## 🖥️ Roles

|                              | `workstation` | `server` |
| :--------------------------- | :-----------: | :------: |
| Shell, prompt and tools      |      ✅       |    ✅    |
| Own CLIs and agent skills    |      ✅       |    –     |
| zsh for new Herdr terminals  |       –       |    ✅    |
| Host name in the prompt      |     grey      |  orange  |

Servers get the CLIs from Ansible. The login shell is never changed. Shared accounts and Kubernetes nodes do not get these dotfiles.

## 🔧 Local settings

Anything that is private or differs per machine goes into `~/.config/shell/local.sh`. It is read by `.zshrc` and never part of this repository:

```bash
HERDR_DASHBOARD_PANE=t42   # `echo $HC_TERMINAL_ID` in the dashboard pane
```

The git identity and signing key stay in `~/.gitconfig`.

## 🔁 Everyday use

```bash
chezmoi edit --apply ~/.zshrc   # change something
chezmoi cd                      # go to the repository, commit and push
chezmoi update                  # get the changes on another machine
```

## 🛠️ Development

```bash
mise install && pnpm install
pnpm check && pnpm check:dotfiles && pnpm check:public
```

## 📄 License

[MIT](LICENSE) © [Titus Kirch](https://github.com/TitusKirch/) / [IT-Dienstleistungen Titus Kirch](https://kirch.dev)
