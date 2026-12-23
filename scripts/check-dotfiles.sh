#!/bin/sh
# Renders the dotfiles for both roles into a temporary home and checks the
# result. Nothing is installed and the real home is not touched.
set -eu

repo=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

for role in workstation server; do
  home="$tmp/$role"
  mkdir -p "$home"
  cz() {
    HOME="$home" XDG_CONFIG_HOME="$home/.config" chezmoi --source "$repo" \
      --destination "$home" --config "$home/chezmoi.toml" \
      --persistent-state "$home/state.boltdb" --cache "$home/cache" "$@"
  }
  cz init --promptChoice "Role of this machine=$role"
  cz apply --exclude scripts,externals

  for file in "$home/.zprofile" "$home/.zshrc" "$home"/.config/shell/*.zsh; do
    zsh -n "$file"
  done
  # An unquoted ; starts a comment in a git config and cuts the command off.
  git config --file "$home/.config/git/config" core.pager | sh -n
  shellcheck "$home/.config/shell/path.sh" "$home/.local/bin/update-agents"
  if [ "$role" = workstation ]; then shellcheck "$home/.local/bin/sync-skills"; fi
  for script in "$repo"/home/.chezmoiscripts/*; do
    case "$script" in
      *.tmpl) cz execute-template <"$script" | shellcheck - ;;
      *) shellcheck "$script" ;;
    esac
  done
  echo "✔ $role"
done

shellcheck "$repo"/scripts/*.sh
