---
description: Autonomous build engine for ANY repo, any time — Plan→Code→Test→HybridReview one feature on an isolated branch, leave a draft PR + a .build/record.json the Control Surface renders. Generalizes /overnight-build (same engine, on-demand trigger). Never main, never merge, never deploy.
pillar: rigor
allowed-tools: Bash(git status:*), Bash(git worktree:*), Bash(git branch:*), Bash(git checkout:*), Bash(git add:*), Bash(git commit:*), Bash(git push:*), Bash(git log:*), Bash(git diff:*), Bash(gh pr create:*), Bash(node:*), Bash(date:*), Bash(mkdir:*), Bash(python3:*), Read, Write, Edit, Glob, Grep
---

# /build — generic autonomous feature builder

Build ONE feature in the **current repo** with the same engine `/overnight-build` uses, but
triggered ON DEMAND (not just the nightly cron). Three triggers, one engine:
- `/build <feature description>` — foreground, watch it live on the Control Surface.
- `/build --bg <feature description>` — background (`run_in_background`), keep working.
- nightly launchd (existing `/overnight-build`) — scheduled, for repos in `~/.build-repos`.

**Hard invariants (ALL triggers — never relaxed):**
- NEVER commit to / merge into `main`/`master`. All work on a `build/<id>` branch in a worktree.
- NEVER deploy. NEVER merge a PR. Leave a draft PR for human review.
- Honor token budget (default 800k) + wall-clock cap (`OVERNIGHT_MAX_WALL_HOURS`, default 5h).
- STOP on a feature's failure; surface it. No retry storms.

## Step 0 — Preconditions
1. `git status` — if working tree dirty, STOP and say so. Don't build on a dirty tree.
2. `git branch --show-current` — record it; assert we will NOT build on it directly.
3. If `.build/` absent, **auto-scaffold** it (this is the generalization — no `.overnight/`-only gate):
   - `mkdir -p .build/<id>`
   - write `.build/<id>/feature.json` = `{id, description, visible_steps[], held_out_checks[], max_loc_estimate}`
     (decompose the user's description into visible acceptance steps + held-out checks the coder won't see).
   - if the repo has no test harness, note it — the Reviewer will BLOCK on no-false-green.

## Step 1 — Build (the engine)
1. `id` = short slug of the feature (e.g. `feat-<kebab>`).
2. `git worktree add ../wt-<id> -b build/<id>` — **assert the new branch != main/master, abort if not.**
3. Stamp `STARTED_EPOCH=$(date +%s)`; `DEADLINE = STARTED_EPOCH + ${OVERNIGHT_MAX_WALL_HOURS:-5}*3600`.
4. Invoke the engine:
   `Workflow({ scriptPath: "~/.claude/workflows/overnight-feature-build.js",
              args: { feature, deadlineEpoch: DEADLINE } })`
   (For `--bg`, launch with `run_in_background: true` and return immediately with the run id.)

## Step 2 — Record (so the Control Surface renders it)
After the engine returns, WRITE `.build/<id>/record.json` — this is what the board's evidence
rail + grade come from:
```json
{ "project": "<repo-basename>", "id": "<id>", "status": "done|blocked",
  "grade": "<SHIP|NEEDS_WORK|BLOCK>", "gradeTrend": null,
  "components": [{"name":"<id>","stage":"Review","artifacts":[...]}],
  "artifacts": [{"label":"PR #N","url":"<pr-url>","kind":"pr"},
                {"label":"<file>","path":"<abs path>","kind":"file"}],
  "issues": [{"text":"<reviewer fix or test failure>","resolved":false}] }
```
Then regenerate the snapshot so it shows immediately: `python3 ~/.claude/scripts/control-surface-scan.py`.

## Step 3 — Surface
- **SHIP:** `git push -u origin build/<id>`; `gh pr create --draft --title "[build] <id>" --body "<verdict + held-out results + test summary>"`. Put the PR url in record.json artifacts.
- **NEEDS_WORK / BLOCK:** leave `passes:false`, push the WIP branch (no PR or draft-needs-work), record the fixes list in record.json issues.
- `git worktree remove ../wt-<id>`.
- Tell Mohan the verdict + the PR link + "see it on the Control Surface."

## Step 4 — Never
Do not merge. Do not deploy. Do not touch main. If unsure, STOP and leave it for the human.

## Notes
- The engine (`overnight-feature-build.js`) is shared with `/overnight-build` — do not fork it.
- The ONLY thing this adds over the nightly path is the on-demand/`--bg` trigger + the
  `record.json` write that wires a build into the Control Surface board.
- `.build/` per repo is the opt-in marker for the nightly launchd path too (add the repo path
  to `~/.build-repos` to schedule it).
