#!/usr/bin/env bash
set -euo pipefail

pane_id="${1:-}"

# Resolve display environment variables from tmux if missing in run-shell env.
if [[ -z "${WAYLAND_DISPLAY:-}" ]]; then
  line="$(tmux show-environment WAYLAND_DISPLAY 2>/dev/null || tmux show-environment -g WAYLAND_DISPLAY 2>/dev/null || true)"
  if [[ "$line" == WAYLAND_DISPLAY=* ]]; then
    export WAYLAND_DISPLAY="${line#WAYLAND_DISPLAY=}"
  fi
fi

if [[ -z "${DISPLAY:-}" ]]; then
  line="$(tmux show-environment DISPLAY 2>/dev/null || tmux show-environment -g DISPLAY 2>/dev/null || true)"
  if [[ "$line" == DISPLAY=* ]]; then
    export DISPLAY="${line#DISPLAY=}"
  fi
fi

tmp_file="$(mktemp)"
trap 'rm -f "$tmp_file"' EXIT

if [[ -n "${WAYLAND_DISPLAY:-}" ]] && command -v wl-paste >/dev/null 2>&1; then
  wl-paste --no-newline >"$tmp_file" 2>/dev/null || true
elif [[ -n "${DISPLAY:-}" ]] && command -v xclip >/dev/null 2>&1; then
  xclip -out -selection clipboard >"$tmp_file" 2>/dev/null || true
elif [[ -n "${DISPLAY:-}" ]] && command -v xsel >/dev/null 2>&1; then
  xsel -o -b >"$tmp_file" 2>/dev/null || true
else
  tmux display-message "No clipboard tool available"
  exit 0
fi

if [[ ! -s "$tmp_file" ]]; then
  tmux display-message "Clipboard is empty"
  exit 0
fi

tmux load-buffer -b _sys_clipboard "$tmp_file"
if [[ -n "$pane_id" ]]; then
  tmux paste-buffer -d -p -b _sys_clipboard -t "$pane_id"
else
  # The running server may still have its old binding until it is reloaded.
  tmux paste-buffer -d -p -b _sys_clipboard
fi
