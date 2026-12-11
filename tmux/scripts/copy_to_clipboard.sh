#!/usr/bin/env bash
set -euo pipefail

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

if [[ -n "${WAYLAND_DISPLAY:-}" ]] && command -v wl-copy >/dev/null 2>&1; then
  exec wl-copy >/dev/null 2>&1
elif [[ -n "${DISPLAY:-}" ]] && command -v xclip >/dev/null 2>&1; then
  exec xclip -in -selection clipboard >/dev/null 2>&1
elif [[ -n "${DISPLAY:-}" ]] && command -v xsel >/dev/null 2>&1; then
  exec xsel -i -b >/dev/null 2>&1
else
  exec tmux load-buffer -
fi
