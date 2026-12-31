#!/bin/sh
# Checks that chezmoi owns only `worktree cleanup rules` in ~/.t3/userdata/settings.json.
# Run with a source directory and a disposable directory.
set -eu

repo=$1
home="$2/t3-home"
file="$home/.t3/userdata/settings.json"
mkdir -p "$home"

apply() {
  HOME="$home" XDG_CONFIG_HOME="$home/.config" chezmoi --source "$repo" \
    --destination "$home" --config "$home/chezmoi.toml" \
    --persistent-state "$home/state.boltdb" --cache "$home/cache" \
    --force apply "$home/.t3"
}
# Compares as JSON, so that key order and indentation do not matter.
same() {
  node -e 'const { readFileSync } = require("node:fs");
    require("node:assert").deepStrictEqual(
      JSON.parse(readFileSync(process.argv[1], "utf8")), JSON.parse(process.argv[2]))' \
    "$file" "$1"
}
unchanged() {
  cp "$file" "$home/before"
  apply
  cmp "$file" "$home/before"
}

rules='"worktreeAfterDays":14,"worktreeSettledAfterDays":3,"worktreeOnMerge":true,"worktreeOnDelete":true,"worktreeKeepWhen":"uncommitted-changes"'
apply
same "{\"storageCleanup\":{$rules}}"
unchanged

echo '{"theme":"dark","storageCleanup":{"logsAfterDays":9,"worktreeAfterDays":90}}' >"$file"
apply
same "{\"theme\":\"dark\",\"storageCleanup\":{\"logsAfterDays\":9,$rules}}"
unchanged

for invalid in '{' '[]' '{"storageCleanup":false}'; do
  echo "$invalid" >"$file"
  cp "$file" "$home/before"
  if apply >/dev/null 2>&1; then
    echo "Expected invalid settings to fail" >&2
    exit 1
  fi
  cmp "$file" "$home/before"
done
