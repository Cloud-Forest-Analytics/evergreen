#!/usr/bin/env bash
# Evergreen — board + CI + DORA snapshot, all from GitHub (the source of truth).
#   snapshot.sh             board + CI picture
#   snapshot.sh --dora N    + DORA four-keys over the last N days (default 7)
set -uo pipefail

command -v gh  >/dev/null 2>&1 || { echo "evergreen: gh (GitHub CLI) not found / not authenticated."; exit 0; }
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { echo "evergreen: not inside a git repo."; exit 0; }

DORA_DAYS=0
[ "${1:-}" = "--dora" ] && DORA_DAYS="${2:-7}"

hr(){ printf -- '----------------------------------------------------------------\n'; }

echo "== evergreen snapshot — $(date -u +%Y-%m-%dT%H:%MZ) =="
echo "repo: $(gh repo view --json nameWithOwner --jq '.nameWithOwner' 2>/dev/null || echo '?')   HEAD: $(git rev-parse --short HEAD 2>/dev/null || echo '?')"
hr

echo "OPEN PRs"
gh pr list --state open --json number,title,isDraft,mergeable,statusCheckRollup --jq '
  .[] | "  #\(.number) \(if .isDraft then "(draft) " else "" end)mergeable=\(.mergeable // "?") ci_fail=\([.statusCheckRollup[]?.conclusion] | map(select(. == "FAILURE")) | length) — \(.title[0:58])"
' 2>/dev/null || echo "  (none / gh error)"
hr

echo "OPEN ISSUES: $(gh issue list --state open --json number --jq 'length' 2>/dev/null || echo '?')"
echo "  orphan stories (no milestone): $(gh issue list --state open --json number,milestone --jq '[.[] | select(.milestone == null)] | length' 2>/dev/null || echo '?')"
hr

echo "MAIN CI (last 5)"
gh run list --branch main --limit 5 --json conclusion,name,createdAt --jq '
  .[] | "  \(.createdAt[0:10]) \(.conclusion // "running") — \(.name)"
' 2>/dev/null || echo "  (gh error)"

if [ "$DORA_DAYS" -gt 0 ] 2>/dev/null; then
  hr
  echo "DORA — last ${DORA_DAYS} day(s)  (merge-to-main = deploy unit)"
  if command -v jq >/dev/null 2>&1; then
    gh pr list --state merged --base main --limit 300 --json createdAt,mergedAt 2>/dev/null \
    | jq -r --arg d "$DORA_DAYS" '
        (now - ($d|tonumber)*86400) as $cut
        | [ .[] | select(.mergedAt != null) | select((.mergedAt|fromdateiso8601) > $cut) ] as $m
        | "  Deployment frequency: \($m|length) merge(s) in \($d)d"
        , ( if ($m|length) > 0
            then ([ $m[] | (.mergedAt|fromdateiso8601) - (.createdAt|fromdateiso8601) ] | sort) as $lt
                 | "  Lead time (median): \((($lt[(($lt|length)/2|floor)]) / 3600) | floor)h"
            else "  Lead time (median): n/a" end )
      ' 2>/dev/null || echo "  (error computing DORA)"
  else
    echo "  (install jq to compute the DORA window)"
  fi
  echo "  Change-failure rate & MTTR: from 'gh run list --branch main' failure->success spans (compute at EOD)."
fi
