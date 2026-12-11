#!/usr/bin/env bash
set -euo pipefail

if [[ "${1:-}" == %* ]]; then
  # New binding: the prompt stores its answer in tmux, not in a shell command.
  cur_sid="$(tmux display-message -p -t "$1" '#{session_id}' 2>/dev/null || true)"
  [[ -z "$cur_sid" ]] && exit 0
  raw_label="$(tmux show-options -t "$cur_sid" -v @rename_input 2>/dev/null || true)"
  tmux set-option -u -t "$cur_sid" @rename_input
else
  # Keep the bindings in an already running tmux server working until reload.
  cur_sid="$(tmux display-message -p '#{session_id}' 2>/dev/null || true)"
  [[ -z "$cur_sid" ]] && exit 0
  raw_label="${1:-}"
fi
# Trim leading and trailing whitespace.
label="${raw_label#"${raw_label%%[![:space:]]*}"}"
label="${label%"${label##*[![:space:]]}"}"

[[ -z "$label" ]] && exit 0

# Sanitize characters forbidden by tmux session names (: and .).
label="${label//:/-}"
label="${label//./-}"

cur_name="$(tmux display-message -p -t "$cur_sid" '#{session_name}' 2>/dev/null || true)"

if [[ "$cur_name" =~ ^([0-9]+)- ]]; then
  prefix="${BASH_REMATCH[1]}-"
else
  prefix="1-"
fi

target="${prefix}${label}"
if [[ "$cur_name" != "$target" ]]; then
  tmux rename-session -t "$cur_sid" "$target"
  tmux refresh-client -S 2>/dev/null || true
fi
