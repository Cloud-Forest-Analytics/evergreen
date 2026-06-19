---
description: Repo self-maintenance — start-of-day ground-truth, end-of-day wrap, or a DORA metrics snapshot. GitHub is the source of truth.
---

Run the **maintain** skill.

Arguments: `$ARGUMENTS`
- `startup` — ground-truth the board (open PRs, issues, CI), finish in-flight work first, hold the maintenance slot, then pick the focus.
- `shutdown` — land green PRs (`Closes #N`), reap merged worktrees, record DORA, leave a pass-down.
- `metrics` — DORA snapshot only.

Read everything from `gh` against the live board, never from recall. When memory and GitHub disagree,
GitHub wins.
