#!/usr/bin/env bash
set -euo pipefail

idx="${1:-}"
if [[ ! "$idx" =~ ^[1-9][0-9]*$ ]]; then
  exit 0
fi

sessions_raw="$(tmux list-sessions -F '#{session_id}	#{session_name}' 2>/dev/null || true)"
[[ -z "$sessions_raw" ]] && exit 0

target_sid=""
while IFS=$'\t' read -r sid name; do
  if [[ "$name" == "${idx}-"* ]]; then
    target_sid="$sid"
    break
  fi
done <<< "$sessions_raw"

# Fallback to the N-th session if not matched by "N-" prefix.
if [[ -z "$target_sid" ]]; then
  nth_line="$(printf '%s\n' "$sessions_raw" | sed -n "${idx}p")"
  if [[ -n "$nth_line" ]]; then
    target_sid="${nth_line%%$'\t'*}"
  fi
fi

if [[ -n "$target_sid" ]]; then
  tmux switch-client -t "$target_sid"
else
  tmux display-message "No session #${idx}"
fi
