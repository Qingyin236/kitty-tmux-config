#!/usr/bin/env bash
set -euo pipefail

# Read TMUX_THEME_COLOR from shell or tmux global environment; fallback to Catppuccin Mocha Blue.
color="${TMUX_THEME_COLOR:-}"

if [[ -z "$color" ]]; then
  env_line="$(tmux show-environment -g TMUX_THEME_COLOR 2>/dev/null || true)"
  if [[ "$env_line" == TMUX_THEME_COLOR=* ]]; then
    color="${env_line#TMUX_THEME_COLOR=}"
  fi
fi

if [[ -z "$color" ]]; then
  color="#89b4fa"
fi

tmux set-option -g @theme_color "$color"
