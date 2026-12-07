#!/bin/sh
# This repository is public: refuse secrets and private names.
#   --staged  check only what is about to be committed
#
# Private names (hosts, customers, internal domains) cannot be listed here
# without publishing them. They live outside the repository, one fixed string
# per line, in ~/.config/dotfiles/private-names.
set -eu

if ! command -v gitleaks >/dev/null; then
  echo "gitleaks is missing, run: mise install" >&2
  exit 1
fi

names="${XDG_CONFIG_HOME:-$HOME/.config}/dotfiles/private-names"

if [ "${1:-}" = --staged ]; then
  gitleaks git --pre-commit --staged --redact --no-banner
  set -- --cached
else
  gitleaks dir . --redact --no-banner
  set -- --untracked
fi

if [ -s "$names" ] && git grep -IniF "$@" -f "$names"; then
  echo "A private name is in the files above." >&2
  exit 1
fi
