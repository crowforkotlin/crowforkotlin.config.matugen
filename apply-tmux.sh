#!/usr/bin/env bash
set -euo pipefail

theme="$HOME/.cache/matugen-tmux-theme.conf"
config="$HOME/.config/tmux/tmux.conf"

[[ -f "$theme" && -f "$config" ]] || exit 0
command -v tmux >/dev/null 2>&1 || exit 0

if tmux list-sessions >/dev/null 2>&1; then
  tmux source-file "$config" >/dev/null 2>&1 || true
fi
