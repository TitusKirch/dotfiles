#!/bin/sh
# System packages that mise does not provide.
set -eu

missing=
for tool in zsh git curl btop; do
  command -v "$tool" >/dev/null || missing="$missing $tool"
done

if [ "$(uname -s)" = Darwin ]; then
  command -v eza >/dev/null || missing="$missing eza"
fi
[ -n "$missing" ] || exit 0

# shellcheck disable=SC2086 # one argument per package
if command -v brew >/dev/null; then
  brew install $missing
elif command -v apt-get >/dev/null; then
  if [ "$(id -u)" -eq 0 ]; then sudo=; else sudo=sudo; fi
  $sudo apt-get update
  $sudo apt-get install -y $missing
else
  echo "Please install:$missing" >&2
  exit 1
fi
