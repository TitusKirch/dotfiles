# shellcheck shell=sh
# PATH for every shell. Safe to source more than once.
_path_prepend() { case ":$PATH:" in *":$1:"*) ;; *) [ -d "$1" ] && PATH="$1:$PATH" ;; esac; }
_path_append() { case ":$PATH:" in *":$1:"*) ;; *) [ -d "$1" ] && PATH="$PATH:$1" ;; esac; }

case "$(uname -s)" in
  Darwin)
    export PNPM_HOME="$HOME/Library/pnpm"
    _path_prepend /opt/homebrew/bin
    ;;
  *) export PNPM_HOME="$HOME/.local/share/pnpm" ;;
esac
export BUN_INSTALL="$HOME/.bun"

_path_prepend "$HOME/.local/share/mise/shims" # node and the CLI tools
_path_prepend "$PNPM_HOME/bin"
_path_prepend "$BUN_INSTALL/bin"
_path_prepend "$HOME/.opencode/bin"
_path_prepend "$HOME/.local/bin"
_path_append "$HOME/.config/composer/vendor/bin"
_path_append "$HOME/.composer/vendor/bin"

export PATH
unset -f _path_prepend _path_append
