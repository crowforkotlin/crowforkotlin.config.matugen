#!/usr/bin/env bash
set -euo pipefail

palette="$HOME/.cache/claude-skins-colors.json"
[[ -f "$palette" ]] || exit 0

shopt -s nullglob
stores=("$HOME"/.claude/plugins/store/skins_hellosverre-mods-*.json)
store="${stores[0]:-}"

if [[ -z "$store" ]]; then
  installed="$HOME/.claude/plugins/installed_plugins.json"
  if [[ ! -f "$installed" ]] || ! grep -Fq '"skins@hellosverre-mods"' "$installed"; then
    exit 0
  fi
  hash="$(printf '%s' 'skins@hellosverre-mods' | sha256sum | cut -c1-12)"
  store="$HOME/.claude/plugins/store/skins_hellosverre-mods-${hash}.json"
  mkdir -p "$(dirname "$store")"
  printf '{\n}\n' > "$store"
fi

tmp="$(mktemp "$store.tmp.XXXXXX")"
trap 'rm -f "$tmp"' EXIT

jq --slurpfile p "$palette" '
  $p[0] as $palette
  | .custom = ((.custom // {}) + {
      matugen: {
        name: "matugen",
        label: "Matugen",
        base: "noir",
        palette: $palette,
        spinner: [],
        done: []
      }
    })
  | .prefs = ((.prefs // {}) + {skin: "matugen"})
' "$store" > "$tmp"

chmod 600 "$tmp"
mv "$tmp" "$store"
trap - EXIT
