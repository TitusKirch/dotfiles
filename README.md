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

> [!WARNING]
> These are my personal settings, and applying them replaces your `.zshrc` and `.zprofile`. Read them and take what you like instead of running them as they are.

## ✨ What's in the box

- **🐚 zsh** with Oh My Zsh, autosuggestions and syntax highlighting
- **🚀 [Starship](https://starship.rs)** prompt in Dracula colours: host, path, branch, git status, Node or PHP version and duration
- **🧰 [mise](https://mise.jdx.dev)** for Node, pnpm and the tools: fzf, zoxide, eza, bat and delta
- **📦 Own CLIs**: [forgemap](https://github.com/kirchDev/forgemap), [bumpthis](https://github.com/kirchDev/bumpthis) and [gitignore-sync](https://github.com/kirchDev/gitignore-sync)
- **🧠 Agent skills** for Claude Code and Codex, fetched and linked by mise
- **🤖 `update-agents`** keeps herdr-core, Claude Code, Codex, the mise tools and the skills current, once a day in the background
- **📊 Dashboard** that brings btop back in its [Herdr](https://herdr.dev) pane after a reboot

## 🖥️ Machines

My workstation and my laptop get exactly the same. Servers do not get these dotfiles, Ansible sets them up. The login shell is never changed.

## 🔧 Local settings

Anything that is private or differs per machine goes into `~/.config/shell/local.sh`. It is read by `.zshrc` and never part of this repository:

```bash
HERDR_DASHBOARD_PANE=t42   # `echo $HC_TERMINAL_ID` in the dashboard pane
```

The git identity and signing key stay in `~/.gitconfig`.

## T3 Code in WSL (optional)

`chezmoi apply` installs the `setup-t3-wsl` command. Run it explicitly from a separate WSL terminal. The Windows app becomes a client and the [T3 user service](https://github.com/pingdotgg/t3code/blob/main/docs/user/background-service.md) owns the existing WSL data.

1. Check that WSL uses systemd and that lingering is enabled for your user. Install `psmisc` for `fuser` when migrating. Check `t3 --version` before switching.
2. Finish active turns and terminals. In Windows, switch off **Settings → Environments → Local environment** and let the app restart. This stops its managed backend.
3. Back up the entire stopped WSL T3 home (default `~/.t3`) outside the repository. Keep the same user and data directory. Never run two servers against it.
4. Run `setup-t3-wsl`. It installs the desktop launcher's version or the current stable CLI on a fresh machine. It keeps the old launcher at `~/.local/bin/t3.wsl-backup`. The new service defaults to local access.
5. Check `t3 service status`. Run `t3 pair` privately and add the link under **Settings → Environments**. Verify your projects, history, terminals and editor integration. Close the app and check the service again. Keep WSL running — a systemd user service alone does not keep the distro awake.

Use [linked environments](https://github.com/pingdotgg/t3code/blob/main/docs/user/remote-access.md) for other machines. Configure access separately on each host. Keep pairing links and credentials out of the repository.

Run `t3 update` manually between tasks. Restarting interrupts active agents. To roll back, run `t3 service uninstall`, restore the saved launcher if present, then re-enable **Local environment** in Windows. Check version compatibility before opening a database with an older release.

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
