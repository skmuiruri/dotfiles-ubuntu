#!/bin/sh
# Claude Code status line: model | git branch | context usage (coloured)
input=$(cat)

model=$(echo "$input" | jq -r '.model.display_name // empty')
dir=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // empty')
used=$(echo "$input" | jq -r '.context_window.used_percentage // empty')

ESC=$(printf '\033')
RESET="${ESC}[0m"
DIM="${ESC}[2m"
CYAN="${ESC}[1;36m"
MAGENTA="${ESC}[35m"
GREEN="${ESC}[32m"
YELLOW="${ESC}[33m"
RED="${ESC}[1;31m"
SEP="${DIM} | ${RESET}"

BLUE="${ESC}[34m"

out="${CYAN}${model}${RESET}"

if [ -n "$dir" ]; then
  if [ "$dir" = "$HOME" ]; then folder="~"; else folder=$(basename "$dir"); fi
  out="${out}${SEP}${BLUE}${folder}${RESET}"
fi

if [ -n "$dir" ] && git --no-optional-locks -C "$dir" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
  branch=$(git --no-optional-locks -C "$dir" branch --show-current 2>/dev/null)
  [ -z "$branch" ] && branch=$(git --no-optional-locks -C "$dir" rev-parse --short HEAD 2>/dev/null)
  [ -n "$branch" ] && out="${out}${SEP}${MAGENTA}⎇ ${branch}${RESET}"
  changes=$(git --no-optional-locks -C "$dir" status --porcelain 2>/dev/null | wc -l | tr -d ' ')
  [ "$changes" -gt 0 ] 2>/dev/null && out="${out} ${YELLOW}±${changes}${RESET}"
  counts=$(git --no-optional-locks -C "$dir" rev-list --left-right --count '@{upstream}...HEAD' 2>/dev/null)
  if [ -n "$counts" ]; then
    behind=$(echo "$counts" | awk '{print $1}')
    ahead=$(echo "$counts" | awk '{print $2}')
    [ "$ahead" -gt 0 ] && out="${out} ${GREEN}↑${ahead}${RESET}"
    [ "$behind" -gt 0 ] && out="${out} ${RED}↓${behind}${RESET}"
  fi
fi

pct=0
[ -n "$used" ] && pct=$(printf '%.0f' "$used")

if [ "$pct" -ge 80 ]; then
  ctx_colour=$RED
elif [ "$pct" -ge 50 ]; then
  ctx_colour=$YELLOW
else
  ctx_colour=$GREEN
fi

out="${out}${SEP}${DIM}ctx:${RESET} ${ctx_colour}${pct}%${RESET}"

printf '%s' "$out"
