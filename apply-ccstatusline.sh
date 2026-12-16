#!/usr/bin/env bash
set -euo pipefail

colors="$HOME/.cache/ccstatusline-colors.json"
settings="$HOME/.config/ccstatusline/settings.json"

[[ -f "$colors" && -f "$settings" ]] || exit 0

tmp="$(mktemp "$settings.tmp.XXXXXX")"
trap 'rm -f "$tmp"' EXIT

jq --slurpfile c "$colors" '
  $c[0] as $colors
  | .lines |= map(map(
      if ($colors[.type] // null) != null
      then .color = $colors[.type]
      else .
      end
    ))
' "$settings" > "$tmp"

chmod 644 "$tmp"
mv "$tmp" "$settings"
trap - EXIT
