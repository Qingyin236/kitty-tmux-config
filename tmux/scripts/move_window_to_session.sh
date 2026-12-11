#!/usr/bin/env bash
set -euo pipefail

idx="${1:-}"
pane_id="${2:-}"
if [[ ! "$idx" =~ ^[1-9][0-9]*$ ]]; then
  exit 0
fi

if [[ -n "$pane_id" ]]; then
  cur_sid="$(tmux display-message -p -t "$pane_id" '#{session_id}' 2>/dev/null || true)"
  cur_win="$(tmux display-message -p -t "$pane_id" '#{window_id}' 2>/dev/null || true)"
else
  # Preserve the bindings of an existing server until its owner reloads.
  cur_sid="$(tmux display-message -p '#{session_id}' 2>/dev/null || true)"
  cur_win="$(tmux display-message -p '#{window_id}' 2>/dev/null || true)"
fi
[[ -z "$cur_sid" || -z "$cur_win" ]] && exit 0

sessions_raw="$(tmux list-sessions -F '#{session_id}	#{session_name}' 2>/dev/null || true)"
[[ -z "$sessions_raw" ]] && exit 0

target_sid=""
target_name=""
while IFS=$'\t' read -r sid name; do
  if [[ "$name" == "${idx}-"* ]]; then
    target_sid="$sid"
    target_name="$name"
    break
  fi
done <<< "$sessions_raw"

# Fallback to the N-th session if not matched by "N-" prefix.
if [[ -z "$target_sid" ]]; then
  nth_line="$(printf '%s\n' "$sessions_raw" | sed -n "${idx}p")"
  if [[ -n "$nth_line" ]]; then
    target_sid="${nth_line%%$'\t'*}"
    target_name="${nth_line#*$'\t'}"
  fi
fi

if [[ -z "$target_sid" ]]; then
  tmux display-message "No session #${idx}"
  exit 0
fi

if [[ "$target_sid" == "$cur_sid" ]]; then
  tmux display-message "Window is already in ${target_name}"
  exit 0
fi

tmux move-window -s "$cur_win" -t "${target_sid}:"
tmux display-message "Moved window to ${target_name}"
tmux refresh-client -S 2>/dev/null || true
