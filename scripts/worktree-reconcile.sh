#!/usr/bin/env bash
# Evergreen — surface git worktree hygiene (READ-ONLY; never force-removes).
# Flags each worktree: branch merged into origin/main, or unpushed commits.
set -uo pipefail

git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "evergreen: not inside a git repo."; exit 0; }
git fetch origin --quiet 2>/dev/null || true

echo "== worktree hygiene =="
printf '  %-52s %-26s %s\n' "PATH" "BRANCH" "STATUS"
git worktree list --porcelain 2>/dev/null | awk '
  /^worktree /{wt=$2}
  /^branch /{print wt" "$2}
  /^detached$/{print wt" (detached)"}
' | while read -r path ref; do
  br=${ref#refs/heads/}
  [ -z "$br" ] && br="(detached)"
  if [ "$br" = "main" ] || [ "$br" = "master" ]; then
    status="primary (never reap)"
  elif [ "$br" = "(detached)" ]; then
    status="detached — surface, do not auto-remove"
  else
    status="active"
    if git merge-base --is-ancestor "$br" origin/main 2>/dev/null; then
      status="MERGED -> reap candidate"
    fi
    if ! git rev-parse --verify --quiet "origin/$br" >/dev/null 2>&1; then
      status="$status; not on origin (push before reaping)"
    fi
  fi
  printf '  %-52s %-26s %s\n' "$path" "$br" "$status"
done
echo "(read-only — remove a confirmed candidate with: git worktree remove <path>)"
