#!/bin/sh
# Renders the dotfiles into a temporary home and checks the result. Nothing is
# installed and the real home is not touched.
set -eu

repo=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

home="$tmp/home"
mkdir -p "$home"
cz() {
  HOME="$home" XDG_CONFIG_HOME="$home/.config" chezmoi --source "$repo" \
    --destination "$home" --config "$home/chezmoi.toml" \
    --persistent-state "$home/state.boltdb" --cache "$home/cache" "$@"
}
cz init
cz apply --exclude scripts,externals

for file in "$home/.zprofile" "$home/.zshrc" "$home"/.config/shell/*.zsh; do
  zsh -n "$file"
done
# An unquoted ; starts a comment in a git config and cuts the command off.
git config --file "$home/.config/git/config" core.pager | sh -n
shellcheck "$home/.config/shell/path.sh" "$home"/.local/bin/*
for script in "$repo"/home/.chezmoiscripts/*; do
  case "$script" in
    *.tmpl) cz execute-template <"$script" | shellcheck - ;;
    *) shellcheck "$script" ;;
  esac
done
ssh-agent sh "$repo/scripts/check-git.sh" "$home"
sh "$repo/scripts/check-t3-wsl.sh" "$home"
sh "$repo/scripts/check-claude-settings.sh" "$repo" "$tmp"
sh "$repo/scripts/check-t3-settings.sh" "$repo" "$tmp"
echo "✔ dotfiles"

shellcheck "$repo"/scripts/*.sh
