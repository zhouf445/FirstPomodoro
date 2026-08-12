#!/bin/bash
# statusline: show cwd | model | context%
JSON=$(cat)

DIR=$(echo "$JSON" | jq -r '.cwd // ""' | sed "s|^$HOME|~|")
MODEL=$(echo "$JSON" | jq -r '.model // "?"' | sed 's/\[1[Mm]\]//')
USED=$(echo "$JSON" | jq -r '.context.used // .context_used // 0')
TOTAL=$(echo "$JSON" | jq -r '.context.total // .context_window // 1')

if [ "$TOTAL" -gt 0 ] 2>/dev/null; then
  PCT=$(( USED * 100 / TOTAL ))
else
  PCT=0
fi

printf '%s  │  %s  │  %d%%' "$DIR" "$MODEL" "$PCT"
