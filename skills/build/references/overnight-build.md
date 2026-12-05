---
description: Unattended overnight feature-build loop — reads .overnight/ queue, runs branch-isolated Plan→Code→Test→HybridReview per feature, leaves draft PRs + a morning verdict note. Never merges, never deploys.
pillar: rigor
allowed-tools: Bash(git status:*), Bash(git worktree:*), Bash(git branch:*), Bash(git checkout:*), Bash(git add:*), Bash(git commit:*), Bash(git push:*), Bash(git log:*), Bash(git diff:*), Bash(gh pr create:*), Bash(node:*), Read, Write, Edit, Glob, Grep
---

# /overnight-build — autonomous overnight feature builder

Run the unattended build loop for the repository in the current working directory.
**Hard invariants — violating any is a failure, not a judgment call:**
- NEVER commit to, or merge into, `main`/`master`. All work on `overnight/<feature-id>` branches.
- NEVER deploy. There is no deploy step.
- NEVER merge a PR. Leave draft PRs for human review.
- STOP on a feature's failure; advance to the next. No in-stage retry storms.
- Honor the token budget cap (default 800k). Stop queuing new features under 150k remaining.
- Honor the wall-clock cap (default 5h, env `OVERNIGHT_MAX_WALL_HOURS`). Token cap ≠ time cap: an I/O-heavy night (slow `init.sh`, test suites, worktree churn) burns hours on few tokens. The morning surface must land before you wake — a loop still running at 09:00 breaks "review from phone at coffee." Stop queuing new features past the cap.

## Step 0 — Preconditions
1. `git status` — if the working tree is dirty, STOP and write a note saying so. Do not build on a dirty tree.
2. Confirm `.overnight/` exists in the repo root. If absent → this repo has not opted in; log "no .overnight/ — skipping" and exit cleanly.
3. Read `.overnight/queue.md` (free-text feature requests, one per line/section).

## Step 1 — Initializer (only if `.overnight/feature_list.json` is absent)
Act as the initializer (one-time scaffolding; do NOT build features yet):
1. Write `.overnight/init.sh` — boots the dev env deterministically (install deps, start servers/db) and runs one basic end-to-end smoke. Idempotent.
2. Write `.overnight/feature_list.json` — decompose the queue into features (schema: `~/.claude/workflows/overnight/feature_list.example.json`). Each feature: `id`, `description`, `visible_steps[]`, `held_out_checks[]` (criteria the Coder will NOT see), `max_loc_estimate`, `passes:false`. **Split any feature estimated >10K LOC into sub-features.**
3. Write `.overnight/claude-progress.txt` (initial state) and make a baseline `git commit` on the current branch.
4. Run `.overnight/init.sh`; if the smoke fails, STOP and write a note — do not proceed on a broken baseline.

## Step 2 — Startup orientation (every run)
`pwd` → read `claude-progress.txt` → `git log --oneline -15` → read `feature_list.json` → run `.overnight/init.sh` → run the basic e2e smoke. If the baseline is broken, fix the breakage before any new feature.

**Stamp the wall-clock start NOW** (before the loop): run `date +%s` once, remember it as `STARTED_EPOCH`. Read the cap: `MAX_WALL_HOURS = ${OVERNIGHT_MAX_WALL_HOURS:-5}`. These define the deadline the loop checks each iteration. (Token budget is the harness's own counter; wall-clock is the one the harness does NOT track for you — you must measure it.)

## Step 3 — Build loop (per incomplete feature, while token budget remaining > 150k **AND** wall-clock under cap)
**Before starting each feature**, check BOTH gates — stop queuing new features (clean exit to Step 4) if EITHER trips:
- Token: budget remaining < 150k.
- Wall-clock: run `date +%s` → `ELAPSED_H = (now − STARTED_EPOCH) / 3600`. If `ELAPSED_H ≥ MAX_WALL_HOURS`, stop. A feature already in-flight finishes its current stage and writes a partial verdict (per the existing budget-exhaustion failure mode); next night resumes from `claude-progress.txt`. Never start a new feature past the cap.

For each `feature` where `passes == false` (and both gates still open):
1. `git worktree add ../wt-<id> -b overnight/<id>` (isolated branch). **Assert the branch is NOT main/master — abort the feature if so.**
2. Invoke the per-feature pipeline:
   `Workflow({ scriptPath: "~/.claude/workflows/overnight-feature-build.js", args: { feature: <feature with held_out_checks INCLUDED — the workflow strips them from the Coder>, sampleN: 1, deadlineEpoch: STARTED_EPOCH + MAX_WALL_HOURS*3600 } })`
   (`deadlineEpoch` lets the workflow abort BETWEEN its own stages if a single feature runs long — the within-feature backstop to this loop's between-feature gate. A `BLOCK` with `stoppedAt: pre-code|pre-review` means the deadline tripped mid-feature; surface it as partial, don't retry.)
3. On result:
   - `verdict == "SHIP"` → set `passes:true` in `feature_list.json`; `git add -A && git commit -m "overnight: <id> — <desc>"`; `git push -u origin overnight/<id>`; `gh pr create --draft --title "[overnight] <id>" --body "<verdict + held-out results + test summary>"`.
   - `NEEDS_WORK` / `BLOCK` → leave `passes:false`; commit WIP to the branch; push branch (no PR, or draft PR labeled needs-work); record the fixes list in the result note.
4. Append to `claude-progress.txt`: feature id, verdict, what was done, state left.
5. `git worktree remove` the worktree.

## Step 4 — Morning surface
Write a verdict note summarizing the night: per-feature verdict (SHIP/NEEDS_WORK/BLOCK), draft-PR links, held-out-check results, budget spent, **wall-clock elapsed** (`date +%s` − `STARTED_EPOCH`), **why the loop stopped** (queue-empty | token-floor | wall-clock-cap), and any feature left partial. Destination: the operator's vault (`KnowledgeGarden/1.field/` daily-adjacent) OR `<repo>/.overnight/results/<date>.md`. Then send a PushNotification with the one-line tally (e.g. "3 features: 2 SHIP, 1 BLOCK — 4.2h, stopped: wall-clock").

## Step 5 — Never
Do not merge. Do not deploy. Do not touch main. Do not delete the queue. If unsure, STOP and leave it for the human.


---
---
name: overnight-build
description: Run or prepare the unattended "/overnight-build" feature loop when the user asks for overnight build, autonomous overnight work, or processing a .overnight queue. Never merges, never deploys, never works on main/master.
metadata:
  short-description: Overnight feature-build loop
---

# /overnight-build - Codex bridge

Use the Claude command source as the canonical workflow: `~/.claude/commands/overnight-build.md`.

Hard invariants:

- Never commit to or merge into `main`/`master`.
- Never deploy.
- Never merge PRs.
- Stop on a feature failure and record state.
- Require a clean working tree before starting.

If `.overnight/` is absent, report that the repo is not opted in. If `.overnight/feature_list.json` is absent, initialize the queue and smoke script before building features.
