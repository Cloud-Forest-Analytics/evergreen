# Evergreen

**Keep any repo evergreen.** A Claude Code plugin that gives a repository the capability of
*self-maintenance* — a weekly newsletter plus start/end-of-day board and DORA hygiene — with
**zero infrastructure**. No database, no Docker, no compiled binary. Just prompt + `gh` + a
little bash.

> A giant sequoia's cones are *serotinous*: sealed shut with resin until a fire's heat opens
> them and drops the seeds. The fire is the mechanism of renewal. Evergreen works the same way —
> a weekly **editorial burn** (a default-*cut* review where every item must earn its place)
> is what releases the next **weekly-seedling**: a small, viable artifact of new growth.

## What it does

| Capability | Skill | Invoke |
|---|---|---|
| **Weekly newsletter** — GitHub-first research on your repo's domain, run through a default-cut editorial gate, rendered as a self-contained HTML issue and filed to your board. | `weekly-seedling` | `/newsletter` |
| **Self-maintenance** — start/end-of-day discipline: ground-truth the board, finish in-flight work first, keep issues/PRs/worktrees clean, track DORA, stop maintenance from starving behind features. | `maintain` | `/maintain startup\|shutdown\|metrics` |

The newsletter **infers your repo's domain** from its `README` / `CLAUDE.md` — so a data-pipeline
repo gets a data-pipeline newsletter, a game engine gets a game-engine one. Every item ends in an
**{ADOPT · BORROW · WATCH · SKIP}** verdict, hard-capped so it never floods your backlog.

## Install

```bash
/plugin marketplace add Cloud-Forest-Analytics/evergreen
/plugin install evergreen@evergreen
```

Then, in any repo:

```bash
/newsletter            # produce this week's weekly-seedling
/newsletter --dry      # research only, no file/issue
/maintain startup      # ground-truth the board before starting work
/maintain shutdown     # land work, clean the board, record metrics
/maintain metrics      # DORA snapshot
```

## What's in the box

- **Skills** — `weekly-seedling` (the newsletter), `maintain` (the discipline).
- **Commands** — `/newsletter`, `/maintain` (ergonomic front doors to the skills).
- **Agents** — `hygiene-surveyor` (read-only board/PR/worktree survey), `editorial-panel`
  (the newsletter's adversarial default-cut gate), `reviewer` (generic PR review).
- **Hooks** — an opt-in `SessionStart` board ground-truth (disabled by default; see below).
- **Scripts** — `snapshot.sh` (DORA from GitHub), `worktree-reconcile.sh` (surface orphans).

## The opt-in session hook

Evergreen ships a `SessionStart` hook that can greet each session with a one-line board
ground-truth. **It is OFF by default** — the bundled script no-ops unless you opt in:

```bash
export EVERGREEN_SESSION_HOOK=1   # enable the start-of-session board ground-truth
```

Installing the plugin never changes your session behavior until you set that.

## Requirements

- [Claude Code](https://claude.com/claude-code) with plugin support.
- The [GitHub CLI](https://cli.github.com/) (`gh`) authenticated against your repo — that's the
  single source of truth for everything (issues, PRs, CI, DORA). No other dependency.

## Philosophy

- **GitHub is the source of truth.** Every figure is read from `gh` against the live board,
  never from recall.
- **Default-cut editorial gate.** The newsletter's job is to *not* print things. An item earns
  its slot or it's cut. A zero-adopt week is a healthy week.
- **Maintenance must not starve.** `maintain` enforces an always-on maintenance slot and a
  merge-cadence floor, mechanically — not by good intentions.
- **Zero lock-in.** Pure markdown + bash. Read it, fork it, change it.

## License

MIT © Cloud Forest Analytics
