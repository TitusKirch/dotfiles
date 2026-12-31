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
- **🧰 [mise](https://mise.jdx.dev)** for Node, pnpm, Google Antigravity CLI (`agy`), fzf, zoxide, eza, bat and delta
- **📦 Own CLIs**: [forgemap](https://github.com/kirchDev/forgemap), [bumpthis](https://github.com/kirchDev/bumpthis) and [gitignore-sync](https://github.com/kirchDev/gitignore-sync)
- **🧠 Agent skills** for Claude Code and Codex, fetched and linked by mise
- **🤖 `update-agents`** keeps herdr-core, Claude Code, Codex, the mise tools and the skills current, once a day in the background
- **✍️ No agent credits**: Claude Code adds none to commits and pull requests, its other settings stay untouched
- **📊 Dashboard** that brings btop back in its [Herdr](https://herdr.dev) pane after a reboot

## 🖥️ Machines

My workstation and my laptop get exactly the same. Servers do not get these dotfiles, Ansible sets them up. The login shell is never changed.

## 🔧 Local settings

Anything that is private or differs per machine goes into `~/.config/shell/local.sh`. It is read by `.zshrc` and never part of this repository:

```bash
HERDR_DASHBOARD_PANE=t42   # `echo $HC_TERMINAL_ID` in the dashboard pane
```

## Git identity and SSH signing

Git reads the shared name, email and signing defaults from `~/.config/git/config`. Existing settings in `~/.gitconfig` and repository settings take precedence. Check which files supply overrides without printing key material:

```sh
git config --show-origin --name-only --get-regexp '^(user\.(name|email|signingkey)|gpg\.format|(commit|tag)\.gpgsign)$'
```

On each workstation or laptop, keep separate Ed25519 keys for login and signing. Reuse existing pairs. For a different signing path, set `user.signingKey` in `~/.gitconfig` to the public key path. Remove only redundant overrides if you want to inherit the shared values.

For a new device, run the following with a running SSH agent. Choose a passphrase for each new key. The loop skips a pair if either file already exists. If a pair is incomplete, recover the missing file before continuing.

```sh
mkdir -p "$HOME/.ssh"
chmod 700 "$HOME/.ssh"
for key in "$HOME/.ssh/id_ed25519" "$HOME/.ssh/id_ed25519_signing"; do
  if [ ! -e "$key" ] && [ ! -L "$key" ] && [ ! -e "$key.pub" ] && [ ! -L "$key.pub" ]; then
    ssh-keygen -q -t ed25519 -f "$key"
  fi
done
ssh-add "$HOME/.ssh/id_ed25519" "$HOME/.ssh/id_ed25519_signing"
```

Register only the public files on GitHub under **Settings → SSH and GPG keys**. Add `id_ed25519.pub` as an authentication key and `id_ed25519_signing.pub` as a signing key. Keep the private keys on that device.

Git signs commits and tags by default. OpenSSH can use the matching private key from the agent or directly from the file beside the public key. If the public file is missing or neither source provides a usable private key, the operation fails. Restore the public file or reload the signing key with `ssh-add` after an agent restart. Git does not silently fall back to the login key or create an unsigned commit or tag.

## T3 Code cleanup

Chezmoi updates five cleanup settings in `~/.t3/userdata/settings.json`. T3 can remove eligible worktrees after 14 days of inactivity, 3 days after settlement, a merge or thread deletion. The time limits also apply to scratch folders. Keep unique files outside scratch. The rules protect uncommitted changes and leave project overrides in place.

## T3 Code in WSL (optional)

`chezmoi apply` installs the `setup-t3-wsl` command. Run it explicitly from a separate WSL terminal. The Windows app becomes a client and the [T3 user service](https://github.com/pingdotgg/t3code/blob/main/docs/user/background-service.md) owns the existing WSL data.

1. Check that WSL uses systemd and that lingering is enabled for your user. Install `psmisc` for `fuser` when migrating. For tailnet access, connect Tailscale inside WSL first. Enable MagicDNS and HTTPS certificates and give the service user permission to run Tailscale Serve.
2. Finish active turns and terminals. In Windows, switch off **Settings → Environments → Local environment** and let the app restart. This stops its managed backend.
3. Back up the entire stopped WSL T3 home (default `~/.t3`) outside the repository. Keep the same user and data directory. Never run two servers against it.
4. Run `setup-t3-wsl`. It matches the WSL desktop runtime even if the CLI launcher is missing. Fresh installs use the current stable CLI. The script saves an existing desktop launcher at `~/.local/bin/t3.wsl-backup`.
5. Check `t3 service status`. With Tailscale connected, verify the HTTPS route with `tailscale serve status` and run `t3 pair --tailscale` privately. For local access use `t3 pair`. Add the link under **Settings → Environments**. Verify your projects, history, terminals and editor integration. Close the app and check the service again. Keep WSL running — a systemd user service alone does not keep the distro awake.

On first setup, the script writes `T3CODE_LAN=false` to the private `service.env` in the T3 home. When the WSL Tailscale node is running, it also sets `T3CODE_TAILSCALE_SERVE=true` so [T3 manages HTTPS](https://github.com/pingdotgg/t3code/blob/v0.1.18/docs/user/remote-access.md#tailscale-https) on TCP 443. Allow only the intended clients in your tailnet policy. An active service alone does not confirm that HTTPS is reachable.

If Tailscale is unavailable during setup, access stays local. To enable it later on an existing service, set `T3CODE_TAILSCALE_SERVE=true` in its `service.env`, review the LAN setting and run `t3 service restart` between tasks. The setup command leaves existing service configurations alone.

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
