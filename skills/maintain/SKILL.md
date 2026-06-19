---
name: maintain
description: >-
  Self-maintenance discipline for any repo — start-of-day bootstrap, end-of-day wrap, and metrics.
  Grounds the session in GitHub truth (open PRs, issues, CI, DORA) BEFORE starting new work, finishes
  in-flight work first, keeps issues/PRs/worktrees clean, records DORA, and stops maintenance from
  starving behind features. Use as `/maintain startup`, `/maintain shutdown`, or `/maintain metrics`,
  or when asked to "start the day", "wrap up", "status", or "are we ready to start".
---

# Maintain — keep the repo evergreen

**GitHub is the source of truth.** Every figure here is read from `gh` against the live board, never
from recall. When memory and GitHub disagree, GitHub wins.

One command produces the whole picture — run it first in both startup and shutdown:

```bash
"${CLAUDE_PLUGIN_ROOT}"/scripts/snapshot.sh            # board + CI + DORA snapshot
"${CLAUDE_PLUGIN_ROOT}"/scripts/snapshot.sh --dora 7   # DORA over a 7-day window
```

Everything below interprets its output.

---

## STARTUP (SOD) — `/maintain startup`

Do these in order. **Do not start new work until the board is clean — finish what's in flight first.**

1. **Ground truth.** `git fetch origin` and confirm the primary checkout is on clean `main` synced to
   `origin/main`. Note the `main` HEAD. Don't develop on / dirty the primary branch.
2. **CI health.** Any failing or stuck runs on `main`? `gh run list --branch main --limit 5`. A red
   `main` is the first thing to fix.
3. **In-flight first (the discipline that matters most).** `gh pr list --state open` — triage every PR:
   CI state, mergeable, stale. **Merge anything green. Rebase anything stale.** Finish near-done work
   (green / one fix away) before opening a single new branch. The existing backlog is the cheapest
   progress on the board.
4. **Board picture.** Open issues, their grouping, and the **orphan-story count** (open issues not
   linked to any active epic/milestone; target a small ceiling, e.g. <=10). Close-on-merge stragglers.
5. **Worktree reconcile.** `"${CLAUDE_PLUGIN_ROOT}"/scripts/worktree-reconcile.sh` — surface merged/closed
   worktrees for cleanup; **zero orphans**. Surface ambiguous ones, never force-remove.
6. **Maintenance slot (anti-starvation).** Confirm >=1 maintenance item is in flight. If none, **start
   one before any feature work** (see Anti-starvation below).
7. **Pick the focus** from the roadmap's named next deliverable and **start it** — don't end on
   "standing by".

## SHUTDOWN (EOD) — `/maintain shutdown`

1. **Land + attribute.** Merge green PRs (`--squash --delete-branch`). Every merged PR closes its
   issue (`Closes #N`); update/close the issues it resolved.
2. **Zero orphan worktrees.** Reap merged worktrees. If a branch has unpushed work, **push it first**
   (never reap unpushed work), then remove the worktree.
3. **Board hygiene.** Orphan cap holds, statuses current, no zombie issues.
4. **Record metrics.** Append today's DORA + progress snapshot to `metrics/dora.md` (`/maintain metrics`).
5. **Pass-down.** Leave a short note: `main` HEAD, anything in flight + its branch, open decisions, and
   the exact first move for next session — so a cold session can resume from GitHub + that note alone.

---

## ANTI-STARVATION — maintenance must not starve behind features

Enforce mechanically, not by good intentions:

- **Reserved WIP slot.** At all times there is **>=1 active in-flight maintenance item** (hardening,
  dep-hygiene, tech-debt, docs, test-coverage). SOD step 6 checks this; if empty, the first dispatch
  of the day is a maintenance item, before any feature dispatch.
- **Cadence floor.** Target **>=1 maintenance PR merged per ~3 feature PRs** (a ratio, tracked weekly).
  Don't let it collapse.
- **Stall alarm.** If a maintenance initiative's progress is **flat for 2 consecutive weeks**, it is
  starving — escalate it to the week's focus until it moves.
- **Behaviour-preservation is the gate, not a brake.** Maintenance refactors prove they don't change
  behaviour (regression/characterization tests) — that is *why* maintenance is safe to keep flowing.

## METRICS — DORA from GitHub

Recorded in `metrics/dora.md` (append-only). The goal is to **catch wheel-spinning early** — flat or
declining DORA, or flat maintenance, is the signal. "Merge to `main`" is the deploy unit.

| Key | Definition | Source |
|-----|------------|--------|
| Deployment Frequency | PRs merged to `main` per day/week | `gh pr list --state merged --base main` |
| Lead Time for Changes | median(`mergedAt − createdAt`) over merged PRs | same |
| Change Failure Rate | (revert PRs + post-merge red-`main` runs) / merges | `gh run list --branch main` + revert PRs |
| MTTR | median time `main` broke -> `main` green again | `gh run list --branch main` failure->success spans |

`snapshot.sh --dora <days>` computes the window; paste the line into `metrics/dora.md` at EOD. Don't
let a day pass unmeasured.
