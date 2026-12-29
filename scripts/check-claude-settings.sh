#!/bin/sh
# Checks that chezmoi owns only `attribution` in ~/.claude/settings.json.
# Run with a source directory and a disposable directory.
set -eu

repo=$1
home="$2/claude-home"
file="$home/.claude/settings.json"
want='{"commit":"","pr":"","sessionUrl":false}'
mkdir -p "$home"

apply() {
  HOME="$home" XDG_CONFIG_HOME="$home/.config" chezmoi --source "$repo" \
    --destination "$home" --config "$home/chezmoi.toml" \
    --persistent-state "$home/state.boltdb" --cache "$home/cache" \
    --force apply "$home/.claude"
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

# No file yet, then a second run.
apply
same "{\"attribution\":$want}"
unchanged

# Other keys survive, an old attribution is replaced.
others='"model":"opus","env":{"A":"<a> & b","N":"ü"},"n":1234567890123,"f":0.5,"list":[1,null,true],"empty":{}'
printf '{%s,"attribution":{"commit":"old"}}' "$others" >"$file"
apply
same "{$others,\"attribution\":$want}"
unchanged

# Already right: the formatting that Claude Code chose stays.
printf '{"z":1,\n\t"attribution":%s,"a":2}' "$want" >"$file"
unchanged

# Anything but a JSON object fails and stays as it is.
for bad in '{"model": "opus",' '{"a":1} trailing' '[]' 'null'; do
  printf '%s' "$bad" >"$file"
  if apply 2>/dev/null; then
    echo "✖ accepted invalid settings: $bad" >&2
    exit 1
  fi
  [ "$(cat "$file")" = "$bad" ]
done
