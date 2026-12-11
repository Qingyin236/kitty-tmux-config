#!/usr/bin/env bash
set -euo pipefail

dir="${1:-}"
pane_id="${2:-}"
if [[ "$dir" != "left" && "$dir" != "right" ]]; then
  exit 0
fi
# Old bindings do not pass a pane ID; keep their original behavior until reload.
if [[ -n "$pane_id" ]]; then
  cur_sid="$(tmux display-message -p -t "$pane_id" '#{session_id}' 2>/dev/null || true)"
else
  cur_sid="$(tmux display-message -p '#{session_id}' 2>/dev/null || true)"
fi
[[ -z "$cur_sid" ]] && exit 0

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
"$script_dir/session_created.sh"

sessions_raw="$(tmux list-sessions -F '#{session_id}	#{session_name}' 2>/dev/null || true)"
[[ -z "$sessions_raw" ]] && exit 0

entries=()
while IFS=$'\t' read -r sid name; do
  [[ -z "$sid" ]] && continue
  if [[ "$name" =~ ^([0-9]+)-(.+)$ ]]; then
    num="${BASH_REMATCH[1]}"
    label="${BASH_REMATCH[2]}"
    entries+=("$(printf '%010d\t%s\t%s\t%s' "$((10#$num))" "$sid" "$name" "$label")")
  fi
done <<< "$sessions_raw"

mapfile -t sorted < <(printf '%s\n' "${entries[@]}" | LC_ALL=C sort -t $'\t' -k1,1n)
count="${#sorted[@]}"
(( count < 2 )) && exit 0

sids=()
labels=()
pos=-1
for i in "${!sorted[@]}"; do
  IFS=$'\t' read -r _ sid _ label <<< "${sorted[$i]}"
  sids+=("$sid")
  labels+=("$label")
  if [[ "$sid" == "$cur_sid" ]]; then
    pos="$i"
  fi
done

(( pos < 0 )) && exit 0

if [[ "$dir" == "left" ]]; then
  if (( pos == 0 )); then
    tmux display-message "Already at first session"
    exit 0
  fi
  other=$((pos - 1))
else
  if (( pos == count - 1 )); then
    tmux display-message "Already at last session"
    exit 0
  fi
  other=$((pos + 1))
fi

sid_a="${sids[$pos]}"
label_a="${labels[$pos]}"
num_a=$((pos + 1))

sid_b="${sids[$other]}"
label_b="${labels[$other]}"
num_b=$((other + 1))

# Two-phase swap of numeric prefixes.
tmux rename-session -t "$sid_a" "__tmp_swap_$$_a"
tmux rename-session -t "$sid_b" "__tmp_swap_$$_b"
tmux rename-session -t "$sid_a" "${num_b}-${label_a}"
tmux rename-session -t "$sid_b" "${num_a}-${label_b}"

tmux refresh-client -S 2>/dev/null || true
