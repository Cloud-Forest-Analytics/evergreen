---
name: weekly-seedling
description: >-
  Produce "the weekly-seedling" — this repo's weekly newsletter on the state of the art in its
  own domain. GitHub-first research (repos/papers/techniques relevant to THIS repo) run through a
  default-cut editorial gate, rendered as a self-contained HTML issue and filed to the board. Each
  item ends in an {ADOPT/BORROW/WATCH/SKIP} verdict, hard-capped so it never floods the backlog.
  Use weekly, or when asked to "write the newsletter", "do the weekly-seedling", "what's new in our
  space", or run `/newsletter` (`--dry` = research only, no file/issue).
---

# The weekly-seedling

A once-a-week, self-contained HTML newsletter surveying the state of the art **in this repo's own
domain** — relevant releases, research, techniques, and an opinionated read on what's worth
adopting. It is the renewal artifact of the maintenance loop: research -> an editorial **burn**
(default-cut review) -> this newsletter -> a few board items -> measure.

**The through-line — read first:** every issue answers ONE question: **"what should this repo adopt,
borrow, watch, or skip this week?"** It is the repo's scouting dispatch for its own roadmap, not a
trade magazine. If an item doesn't change what this repo could build or borrow, it doesn't run.

**Cadence:** weekly. One issue per ISO week; the issue id IS the ISO `YYYY-WW` (e.g. `2026-25`).
An intra-week revision appends `.1`, `.2` and keeps the same identity. Output: a fully self-contained
`.html` (inline CSS, no CDN/JS/web-font fetches) saved under `newsletter/issues/` and filed as one
GitHub issue.

---

## 0 · Infer the domain (do this first, every run)

This skill is repo-agnostic. Before researching, establish **what this repo is about** from its own
artifacts — `README.md`, `CLAUDE.md`/`AGENTS.md`, the top-level package manifest, and the dominant
languages/dirs. Write a one-sentence domain statement ("this repo is a <X> that does <Y>"). Every
research query and every verdict is scoped to THAT domain. Never drift into general AI/tech news.

## 1 · Research (fresh every week — GitHub-first, not press-release-first)

- **Source from REPOS, not corporate blogs.** Lead with GitHub repo search, `awesome-*` lists,
  papers-with-code, and actual implementations you can read in the repo's domain. Cite the repo URL
  + stars/recency. Minimize vendor/lab press announcements; when one matters, reframe it as *"what's
  the open-source equivalent, and what could we build or borrow?"*
- **Domain-specific.** Only developments that change a technique, library, or approach relevant to
  THIS repo. A general model benchmark is out of scope unless it changes something here.
- **Diff against last issue** (read the previous `newsletter/issues/` file). **Cite every claim;
  adversarially sanity-check** — no hallucinated repos, stars, or results.
- **Watchlist feed (read the board, not just the web).** Pull open waves the team is already tracking:
  ```bash
  gh issue list --label watchlist --state open --json number,title,body
  gh issue view <N> --json comments --jq '.comments[-1].body'   # latest scan digest per wave
  ```
  Each `watchlist`-labeled issue is one wave; its newest comment is that wave's latest digest. These
  feed the Watchlist section below — not a fresh web hunt.

## 2 · Editorialize into fixed sections

Consistent masthead, variable content. **Every item ends in a verdict {ADOPT · BORROW · WATCH · SKIP}.**

- **Cover Story** — the single most significant development in the repo's domain this week + what it
  means here.
- **The Stack** — 4-6 repos / libraries / techniques: what it does · repo URL + stars · the gap it
  fills · verdict.
- **Frontier** — 1-2 papers *with open implementations* (arXiv + papers-with-code/GitHub) —
  techniques this repo could actually adopt, not abstract results.
- **Teardown** — a deep read of ONE project's architecture: what to learn or borrow.
- **The Watchlist** — the standing radar of open waves the team monitors but hasn't resolved (fed by
  step 1, not a fresh hunt). Each row: **{the wave/question · our current best answer · what the
  community found this scan · status ∈ open | lead-to-probe | resolved -> #N}**. A `resolved -> #N`
  item graduates (shown once with the issue it became), then drops next week.
- **The Verdict Sheet** — the editorial burn's signed output, a **ranked** roundup.
  **HARD CAP: <=2 `Adopt (new dependency)` per issue, force-ranked — only ranks #1-2 are Adopt;
  #3+ auto-demote to Watch. <=3 new board items total. A zero-adopt week is healthy.**
  `Borrow (pattern)` / `Adopt (feature, no new dep)` don't consume an adopt slot; `Watch` is the
  unlimited re-litigable list.
- **Repo Dispatch** — one honest line on where this repo stands versus what the issue surfaced.

**The editorial burn (default-CUT).** The newsletter's job is to *not* print things. Before rendering,
run each item past the `editorial-panel` agent (or the same adversarial lens yourself): *does this item
earn its slot — does it change what this repo could do?* Cut anything that doesn't. Hype, padding, and
"interesting but irrelevant" all burn. What survives the burn is the seedling.

## 3 · Render

A single **fully self-contained** `.html` (inline CSS only; font-stacks, no external fetches):
masthead with the `YYYY-WW` id + date + a clean editorial aesthetic, cover story, section columns,
pull-quotes, a footer colophon. Rotate the visual treatment issue-to-issue (a tasteful editorial /
magazine look) so it stays fresh; record the look in `newsletter/styles-used.md` to avoid repeats.
Responsive enough to read on a phone. Run a final adversarial pass (every claim sourced; the
default-cut held) before publishing.

## 4 · Publish + govern

1. Save `newsletter/issues/<YYYY-WW>[.N]-<short-slug>.html`; refresh `newsletter/index.html` (running list).
2. **File it to the board** as one GitHub issue:
   ```bash
   gh issue create --title "weekly-seedling <YYYY-WW> — <cover headline>" \
     --label newsletter --body "<2-3 line digest + the Verdict Sheet + link to the HTML in the PR/commit>"
   ```
   Open one tracked board item per adopt-rank #1-2 (respect the <=3-new-items cap); reference existing
   work rather than re-creating it.
3. Commit: `docs(newsletter): <YYYY-WW> — <cover headline>`.
4. `SendUserFile` the HTML to the operator.

## Discipline

- **Honesty over hype.** A newsletter that prints a hallucinated release is worse than useless. Every
  item cites a verifiable source; verify before print.
- **Default-cut, always.** Ranks #1-2 adopt; everything else is Watch or cut. Never flood the backlog.
- **Domain-scoped.** Research and verdicts stay inside THIS repo's domain (step 0). No general tech news.
- **The Watchlist is the durable radar**, sourced from the board (`watchlist`-labeled issues), never
  hand-authored. A wave graduates exactly when its lead lands as a board item (`resolved -> #N`).
