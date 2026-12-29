#!/bin/sh
# Run with a disposable home and a fresh ssh-agent.
set -eu
export HOME="$1" XDG_CONFIG_HOME="$1/.config" GIT_CONFIG_NOSYSTEM=1
unset GIT_CONFIG_GLOBAL GIT_AUTHOR_NAME GIT_AUTHOR_EMAIL GIT_COMMITTER_NAME GIT_COMMITTER_EMAIL
git init -q "$HOME/test-repo"
cd "$HOME/test-repo"

[ "$(git config user.name)" = "Titus Kirch" ]
[ "$(git config user.email)" = "titus.kirch@kirch.dev" ]
[ "$(git config gpg.format)" = ssh ]
key="$HOME/.ssh/id_ed25519_signing"
[ "$(git config --path user.signingkey)" = "$key.pub" ]

# A missing key must never produce an unsigned commit or tag.
if git commit -q --allow-empty -m missing 2>/dev/null; then exit 1; fi
git commit -q --no-gpg-sign --allow-empty -m base
if git tag -m missing missing 2>/dev/null; then exit 1; fi

mkdir -p "$HOME/.ssh"
ssh-keygen -q -t ed25519 -N '' -f "$key"
# OpenSSH can also use a private key alongside the public file.
mv "$key" "$HOME/agent-key"
if git commit -q --allow-empty -m unloaded 2>/dev/null; then exit 1; fi
ssh-add -q "$HOME/agent-key"
git commit -q --allow-empty -m signed
git tag -m signed signed
sed 's/^/test /' "$key.pub" >"$HOME/allowed_signers"
git config gpg.ssh.allowedSignersFile "$HOME/allowed_signers"
git verify-commit HEAD >/dev/null 2>&1
git verify-tag signed >/dev/null 2>&1

git config --file "$HOME/.gitconfig" user.signingKey alternate.pub
[ "$(git config user.signingkey)" = alternate.pub ]
