#!/usr/bin/env bash
set -euo pipefail

# Normalize all tmux session names to consecutive "N-label" format (1-based).
sessions_raw="$(tmux list-sessions -F '#{session_id}	#{session_created}	#{session_name}' 2>/dev/null || true)"
[[ -z "$sessions_raw" ]] && exit 0

entries=()
while IFS=$'\t' read -r sid created name; do
  [[ -z "$sid" ]] && continue
  if [[ "$name" =~ ^([0-9]+)-(.+)$ ]]; then
    num="${BASH_REMATCH[1]}"
    label="${BASH_REMATCH[2]}"
    # Already-numbered sessions stay ordered by their existing numeric prefix.
    entries+=("$(printf '0\t%010d\t%020d\t%s\t%s\t%s' "$((10#$num))" "$created" "$sid" "$name" "$label")")
  else
    label="$name"
    if [[ -z "$label" || "$label" =~ ^[0-9]+$ ]]; then
      label="main"
    fi
    # Unnumbered sessions are appended in creation order.
    entries+=("$(printf '1\t%010d\t%020d\t%s\t%s\t%s' 0 "$created" "$sid" "$name" "$label")")
  fi
done <<< "$sessions_raw"

[[ ${#entries[@]} -eq 0 ]] && exit 0

mapfile -t sorted < <(printf '%s\n' "${entries[@]}" | LC_ALL=C sort -t $'\t' -k1,1n -k2,2n -k3,3n)

# Determine which sessions need renaming.
rename_sids=()
rename_targets=()
idx=1
for row in "${sorted[@]}"; do
  IFS=$'\t' read -r _ _ _ sid cur_name label <<< "$row"
  target="${idx}-${label}"
  if [[ "$cur_name" != "$target" ]]; then
    rename_sids+=("$sid")
    rename_targets+=("$target")
  fi
  idx=$((idx + 1))
done

[[ ${#rename_sids[@]} -eq 0 ]] && exit 0

# Two-phase rename to avoid duplicate session name collisions.
for sid in "${rename_sids[@]}"; do
  tmux rename-session -t "$sid" "__tmp_renum_$$_${sid#\$}" 2>/dev/null || true
done

for i in "${!rename_sids[@]}"; do
  tmux rename-session -t "${rename_sids[$i]}" "${rename_targets[$i]}" 2>/dev/null || true
done

tmux refresh-client -S 2>/dev/null || true
