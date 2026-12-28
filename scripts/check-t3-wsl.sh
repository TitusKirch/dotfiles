#!/bin/sh
# Exercise the rendered launcher handoff offline, without a real service manager.
set -eu
[ "$(uname -s)" = Linux ] || exit 0
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
export HOME="$tmp"
export T3CODE_HOME="$HOME/.t3"
bin="$HOME/.local/bin"
export PATH="$bin:/usr/bin:/bin"
mkdir -p "$T3CODE_HOME/userdata" "$bin"
cp "$1/.local/bin/setup-t3-wsl" "$bin/"
stub() {
  printf '%s\n' '#!/bin/sh' 'set -eu' > "$bin/$1"
  cat >> "$bin/$1"
  chmod +x "$bin/$1"
}
stub uname <<'STUB'
echo microsoft-standard-WSL2
STUB
stub loginctl <<'STUB'
echo yes
STUB
stub systemctl <<'STUB'
case "$2" in is-active) test -f "$HOME/active" ;; show) exit 0 ;; *) exit 1 ;; esac
STUB
stub fuser <<'STUB'
test -f "$HOME/busy"
STUB
stub tailscale <<'STUB'
test "$*" = "status --json --peers=false"
cat "$HOME/status"
STUB
stub curl <<'STUB'
test "$3" = -o
cp "$HOME/installer" "$4"
STUB
cat > "$HOME/installer" <<'INSTALL'
set -eu
test "$T3CODE_VERSION" = 0.1.18
cp "$HOME/standalone" "$T3CODE_INSTALL_BIN_DIR/t3"
INSTALL
stub standalone <<'STUB'
case "$*" in
  --version) echo "t3 v0.1.18" ;;
  "service install")
    grep -qx 'T3CODE_LAN=false' "$T3CODE_HOME/service.env"
    grep -qx "T3CODE_TAILSCALE_SERVE=$expected" "$T3CODE_HOME/service.env"
    touch "$HOME/active" ;;
  *) exit 1 ;;
esac
STUB
mv "$bin/standalone" "$HOME/standalone"
reject() {
  if setup-t3-wsl >/dev/null 2>&1; then echo "Unexpected T3 install" >&2; exit 1; fi
  test ! -e "$HOME/active"
  test ! -e "$bin/t3.wsl-backup"
}
stub t3 <<'STUB'
exit 1
STUB
reject
stub t3 <<'STUB'
# Written by T3 Code: wsl-runtime/current
echo "t3 v0.1.18"
STUB
cp "$bin/t3" "$HOME/original"
touch "$T3CODE_HOME/userdata/server-owner.sqlite" "$HOME/busy"
reject
rm "$HOME/busy"
echo 'T3CODE_LAN=true' > "$T3CODE_HOME/service.env"
reject
grep -qx 'T3CODE_LAN=true' "$T3CODE_HOME/service.env"
rm "$T3CODE_HOME/service.env"
echo '{"BackendState": "Running"}' > "$HOME/status"
export expected=true
setup-t3-wsl >/dev/null
test -f "$HOME/active"
cmp "$bin/t3.wsl-backup" "$HOME/original"
cmp "$bin/t3" "$HOME/standalone"
setup-t3-wsl >/dev/null

test "$(stat -c %a "$T3CODE_HOME/service.env")" = 600

# A desktop runtime without a launcher still selects the matching version.
mkdir -p "$T3CODE_HOME/wsl-runtime/current"
cp "$HOME/original" "$T3CODE_HOME/wsl-runtime/current/t3"
export expected=false
for state in stopped unavailable; do
  rm "$bin/t3" "$HOME/active" "$T3CODE_HOME/service.env"
  case "$state" in
    stopped) echo '{"BackendState":"Stopped"}' > "$HOME/status" ;;
    unavailable) rm "$HOME/status" ;;
  esac
  setup-t3-wsl >/dev/null
  test -f "$HOME/active"
done
