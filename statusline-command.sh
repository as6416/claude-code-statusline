#!/bin/sh
# Claude Code statusLine command
# Mirrors oh-my-zsh robbyrussell theme with Claude context info

input=$(cat)

cwd=$(echo "$input" | jq -r '.workspace.current_dir // .cwd // ""')
dir=$(basename "$cwd")

model=$(echo "$input" | jq -r '.model.display_name // ""')

repo=$(echo "$input" | jq -r '.workspace.repo | if . then .owner + "/" + .name else empty end')

branch=$(echo "$input" | jq -r '.worktree.branch // empty')
if [ -z "$branch" ]; then
  branch=$(git -C "$cwd" --no-optional-locks symbolic-ref --short HEAD 2>/dev/null)
fi

used=$(echo "$input" | jq -r '.context_window.used_percentage // empty')

five=$(echo "$input" | jq -r '.rate_limits.five_hour.used_percentage // empty')
week=$(echo "$input" | jq -r '.rate_limits.seven_day.used_percentage // empty')

cost=$(echo "$input" | jq -r '.cost.total_cost_usd // empty')

# Build the status line
# Arrow in cyan, dir in green, git in yellow, model in blue
printf "\033[36m➜\033[0m  \033[32m%s\033[0m" "$dir"

if [ -n "$branch" ]; then
  printf " \033[33mgit:(%s)\033[0m" "$branch"
fi

if [ -n "$repo" ]; then
  printf " \033[34m%s\033[0m" "$repo"
fi

if [ -n "$model" ]; then
  printf " \033[35m[%s]\033[0m" "$model"
fi

if [ -n "$used" ]; then
  # Round to integer percent
  pct=$(printf "%.0f" "$used")

  # Color by usage: green < 50, yellow < 80, red otherwise
  if [ "$pct" -lt 50 ]; then
    color=32   # green
  elif [ "$pct" -lt 80 ]; then
    color=33   # yellow
  else
    color=31   # red
  fi

  # 10-cell bar; each cell = 10%
  width=10
  filled=$(( (pct * width + 50) / 100 ))
  [ "$filled" -gt "$width" ] && filled=$width
  [ "$filled" -lt 0 ] && filled=0
  empty=$(( width - filled ))

  bar=""
  i=0
  while [ "$i" -lt "$filled" ]; do bar="${bar}█"; i=$((i+1)); done
  i=0
  while [ "$i" -lt "$empty" ]; do bar="${bar}░"; i=$((i+1)); done

  printf " \033[90mctx:\033[0m\033[%sm%s\033[0m \033[90m%d%%\033[0m" "$color" "$bar" "$pct"
fi

# Subscription usage windows: the 5-hour session and the 7-day limit.
# Only present for Pro/Max subscribers, after the first response.
quota() {
  [ -z "$2" ] && return
  q=$(printf "%.0f" "$2")
  if [ "$q" -lt 50 ]; then c=32; elif [ "$q" -lt 80 ]; then c=33; else c=31; fi
  printf " \033[90m%s\033[0m\033[%sm%d%%\033[0m" "$1" "$c" "$q"
}
quota "5h:" "$five"
quota "7d:" "$week"

if [ -n "$cost" ]; then
  printf " \033[90m\$%.2f\033[0m" "$cost"
fi

echo ""
