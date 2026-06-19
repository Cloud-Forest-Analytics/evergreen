#!/usr/bin/env bash
# Evergreen SessionStart hook — OFF by default.
# Opt in with:  export EVERGREEN_SESSION_HOOK=1
# When enabled, prints a one-line GitHub board ground-truth so a session starts from truth, not recall.
set -uo pipefail

[ "${EVERGREEN_SESSION_HOOK:-0}" = "1" ] || exit 0
command -v gh >/dev/null 2>&1 || exit 0
git rev-parse --is-inside-work-tree >/dev/null 2>&1 || exit 0

prs=$(gh pr list --state open --json number --jq 'length' 2>/dev/null || echo '?')
iss=$(gh issue list --state open --json number --jq 'length' 2>/dev/null || echo '?')
ci=$(gh run list --branch main --limit 1 --json conclusion --jq '.[0].conclusion // "running"' 2>/dev/null || echo '?')

echo "[evergreen] board: ${prs} open PR(s) · ${iss} open issue(s) · main CI: ${ci}. Run /maintain startup to triage."
exit 0
