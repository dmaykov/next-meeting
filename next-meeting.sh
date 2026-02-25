#!/usr/bin/env bash
set -euo pipefail

now=$(date +%s)
found=false

while IFS=$'\t' read -r start_date start_time end_date end_time title; do
  [[ -z "$start_time" || -z "$title" ]] && continue

  start_epoch=$(date -d "$start_date $start_time" +%s 2>/dev/null) || continue
  end_epoch=$(date -d "$end_date $end_time" +%s 2>/dev/null) || continue

  # Skip already-ended events
  (( end_epoch <= now )) && continue

  # Compute time until start
  diff=$(( start_epoch - now ))

  if (( diff <= 0 )); then
    label="now"
    class=""
  elif (( diff < 3600 )); then
    label="$(( diff / 60 ))m"
    if (( diff <= 900 )); then class="soon"; else class=""; fi
  else
    h=$(( diff / 3600 ))
    m=$(( (diff % 3600) / 60 ))
    label="${h}h${m}m"
    class=""
  fi

  tooltip="${start_time} - ${end_time}  ${title}"
  text="${label} ${title}"

  printf '{"text": "%s", "tooltip": "%s", "class": "%s"}\n' \
    "$text" "$tooltip" "$class"
  found=true
  break
done < <(gcalcli agenda --tsv now "11:59pm today" 2>/dev/null)

$found || echo ""
