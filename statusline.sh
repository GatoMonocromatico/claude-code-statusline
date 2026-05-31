#!/usr/bin/env bash
# Claude Code status line — context arc + session limit bar

input=$(cat 2>/dev/null) || input=""

R=$'\033[0m'
DIM=$'\033[2m'
BOLD=$'\033[1m'
GREEN=$'\033[32m'
YELLOW=$'\033[33m'
RED=$'\033[31m'

# Load custom accent color from file if set
accent_color=""
accent_file="$HOME/.claude/statusline-accent"
if [ -f "$accent_file" ]; then
  hex=$(tr -d '[:space:]#' < "$accent_file" 2>/dev/null)
  if [[ "$hex" =~ ^[0-9a-fA-F]{6}$ ]]; then
    r=$(( 16#${hex:0:2} ))
    g=$(( 16#${hex:2:2} ))
    b=$(( 16#${hex:4:2} ))
    accent_color=$'\033['"38;2;${r};${g};${b}"$'m'
  fi
fi

color_for() {
  if [ -n "$accent_color" ]; then
    printf '%s' "$accent_color"
  else
    local pct=$1
    if   (( pct < 60 )); then printf '%s' "$GREEN"
    elif (( pct < 85 )); then printf '%s' "$YELLOW"
    else                      printf '%s' "$RED"
    fi
  fi
}

arc_for() {
  local pct=$1
  local idx=$(( pct * 8 / 100 ))
  (( idx > 8 )) && idx=8
  local frames=("○" "◔" "◔" "◑" "◑" "◕" "◕" "●" "●")
  printf '%s' "${frames[$idx]}"
}

bar_for() {
  local pct=$1
  local filled=$(( pct * 10 / 100 ))
  (( filled > 10 )) && filled=10
  local empty=$(( 10 - filled ))
  local bar=""
  for (( i=0; i<filled; i++ )); do bar+="█"; done
  for (( i=0; i<empty;  i++ )); do bar+="░"; done
  printf '%s' "$bar"
}

# ── context window ────────────────────────────────────────────────────────────
ctx_pct=""
if [ -n "$input" ]; then
  ctx_pct=$(printf '%s' "$input" | jq -r '.context_window.used_percentage // empty' 2>/dev/null)
fi

if [ -n "$ctx_pct" ] && [[ "$ctx_pct" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
  ctx_int=$(printf '%.0f' "$ctx_pct")
  c=$(color_for "$ctx_int")
  ctx_part="${c}$(arc_for "$ctx_int") ${BOLD}${ctx_int}%${R}${DIM} ctx${R}"
else
  ctx_part="${DIM}ctx ···${R}"
fi

# ── session rate-limit ────────────────────────────────────────────────────────
lim_pct=""
if [ -n "$input" ]; then
  lim_pct=$(printf '%s' "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty' 2>/dev/null)
fi

if [ -n "$lim_pct" ] && [[ "$lim_pct" =~ ^[0-9]+(\.[0-9]+)?$ ]]; then
  lim_int=$(printf '%.0f' "$lim_pct")
  c=$(color_for "$lim_int")

  resets_at=$(printf '%s' "$input" | jq -r '.rate_limits.five_hour.resets_at // empty' 2>/dev/null)
  time_str=""
  if [ -n "$resets_at" ] && [[ "$resets_at" =~ ^[0-9]+$ ]]; then
    now=$(date +%s)
    remaining=$(( resets_at - now ))
    if (( remaining > 0 )); then
      mins=$(( remaining / 60 ))
      hrs=$(( mins / 60 ))
      mins=$(( mins % 60 ))
      if (( hrs > 0 )); then
        time_str=" ${DIM}resets ${hrs}h${mins}m${R}"
      else
        time_str=" ${DIM}resets ${mins}m${R}"
      fi
    fi
  fi

  lim_part="${c}$(bar_for "$lim_int") ${BOLD}${lim_int}%${R}${DIM} limit${R}${time_str}"
else
  lim_part="${DIM}limit ···${R}"
fi

printf '%s\n' "${ctx_part}${DIM} │ ${R}${lim_part}"
