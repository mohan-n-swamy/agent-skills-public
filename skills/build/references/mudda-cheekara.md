---
description: Ultracode loop-to-goal engine. Asks for a goal, derives checkable success criteria, then loops Workflow-orchestrated Claude attempts + Codex adversarial review on an isolated branch until EVERY criterion verifiably passes AND Codex can't refute. Branch-isolated, never main/merge/deploy. Caps on iterations + token budget + wall-clock.
pillar: rigor
allowed-tools: Bash(git status:*), Bash(git branch:*), Bash(git checkout:*), Bash(git worktree:*), Bash(git add:*), Bash(git commit:*), Bash(git log:*), Bash(git diff:*), Bash(codex exec:*), Bash(codex review:*), Bash(date:*), Bash(mkdir:*), Bash(python3:*), Bash(npm test:*), Bash(curl:*), Read, Write, Edit, Glob, Grep, Workflow, AskUserQuestion, TaskCreate, TaskUpdate, TaskList
---

> **BOUND BY THE COMMUNICATION DOCTRINE — `~/.agents/communication-doctrine.md`. Read it before applying anything below.**
> **P** give this reader the answer first, then the depth · **C1** one idea, then a period · **C2** simple words when they are exact; do not decorate · **C3** literal first, parallel only if exact · **C4** pieces and order, do not build the picture · **C5** end on the last thing they need · **C6** write, then pass through the canons, then produce.
> The rules are stated ONCE, in the doctrine. This skill cites the IDs and must not restate them. Writing to the world only. Session replies stay caveman. Any rule below that cannot serve P is decoration — drop it for that case and say so.

# /mudda-cheekara — get to the heart of it: ultracode loop-to-goal

> *Mudda-cheekara* = "get to the heart of the matter." Point this at a goal; it loops, Workflow-orchestrated and adversarially Codex-checked, on an isolated branch until the goal is **verifiably** met — not "looks done."

This is **ultracode mode for one goal**: orchestrate with `Workflow`, adversarially verify with **Codex as an independent agent**, and **loop until DONE**. Token cost is not the constraint — correctness is.

## DONE is a conjunction (both must hold)
```
DONE  ⇔  (every success criterion verifiably PASSES)
         AND (Codex adversary cannot refute any pass-claim)
```
Anything less → the failed criteria + Codex's objections become the **next iteration's worklist**. No false-green exits the loop.

## Hard invariants (never relaxed)
- Work ONLY on a `loop/<id>` branch (worktree if the loop mutates files). **Assert branch != main/master; abort if not.**
- NEVER merge, NEVER deploy, NEVER touch main.
- Honor caps: `MAX_ITERS` (default 8) · token budget (default 800k) · wall-clock (`MUDDA_MAX_WALL_HOURS`, default 4h). Hit a cap → STOP, surface honest status, leave the branch for the human.
- Codex is an **independent** verifier. Its sign-off is required; Claude's own "it works" never closes the loop (claim-vgate discipline — evidence, not assertion).

---

## Step 0 — Goal + success criteria (the heart)
1. **Goal**: if `$ARGUMENTS` is empty, use `AskUserQuestion` to get the goal. One sentence, concrete.
2. **Derive checkable success criteria** from the goal — each must be *verifiable by a tool*, not vibes: a passing test, a `grep` that returns/doesn't, a `curl` with an expected status/body, a metric threshold, a build that compiles. Write them to `.mudda/<id>/criteria.json`:
   ```json
   { "goal": "<one-line>", "id": "<slug>",
     "criteria": [ {"id":"c1","check":"npm test -- foo","pass_when":"exit 0 + '12 passed'"},
                   {"id":"c2","check":"grep -c X src/y.ts","pass_when":">=1"} ] }
   ```
   If a criterion can't be made tool-checkable, say so and ask the user to sharpen the goal — an uncheckable goal can't have a verifiable DONE.
3. **Surface the criteria to the user before looping** (cheap to fix now). One nod, then go.

## Step 1 — Isolate
1. `git status` — dirty tree → STOP, say so.
2. `id` = kebab slug of the goal.
3. `git worktree add ../wt-<id> -b loop/<id>` (or `git checkout -b loop/<id>` if no parallel file mutation). **Assert new branch != main/master, else abort.**
4. Stamp `STARTED=$(date +%s)`; `DEADLINE = STARTED + ${MUDDA_MAX_WALL_HOURS:-4}*3600`.

## Step 2 — The loop (Workflow-orchestrated, ultracode)
Drive the loop through `Workflow` so each iteration fans out / verifies deterministically. Per iteration `n` (1..MAX_ITERS):

1. **Attempt** — Claude (or a Workflow fan-out for independent sub-parts) does the work toward the open criteria + last iteration's worklist. Ultracode: decompose, parallelize independent pieces, be exhaustive.
2. **Self-check** — run every criterion's `check`. Record pass/fail per criterion with the actual tool output (claim-vgate: output in the transcript, not "it passes").
3. **Adversarial Codex pass** — for the criteria that self-check says PASS, hand the diff to Codex to *refute*:
   ```bash
   git diff main...HEAD > .mudda/<id>/iter-<n>.diff
   codex exec review --base main 2>&1 | tee .mudda/<id>/iter-<n>-codex.md
   # or, targeted: codex exec "Adversarially review this diff against goal: <goal>.
   #   For each success criterion, try to find a case where it FAILS or is falsely green.
   #   List blocking issues only. If none, say 'NO BLOCKING ISSUES'." < iter-<n>.diff
   ```
4. **Gate**:
   - If **all criteria PASS** (self-check) **AND** Codex returns **NO BLOCKING ISSUES** → **DONE**, break.
   - Else → build the next worklist = (failed criteria) + (Codex's blocking objections). Log it. Continue to iteration `n+1`.
5. **Cap check** — `now > DEADLINE` or `n == MAX_ITERS` or token budget exhausted → STOP (NOT done), surface honestly.

**Shared engine (not installed — stop here until it is restored):**
`~/.claude/workflows/mudda-cheekara.js` does not exist; an archived copy is at `~/.claude/workflows/_archive/mudda-cheekara.js`. Do NOT re-author the loop inline. The intended engine runs an Attempt agent, a self-check agent for each criterion, and an independent Codex review; it finishes only when all criteria pass and Codex reports no blocking issues, or stops at the iteration, wall-clock or budget cap. Until it is restored, no engine enforces this. Do not report an engine verdict.

## Step 3 — Surface (human reviews — never auto-merge)
Write `.mudda/<id>/record.json`: `{goal, id, status:"done|capped", iterations:n, criteria:[{id,pass}], codexVerdict, branch:"loop/<id>"}`.
Then tell Mohan:
- Verdict: **DONE** (all criteria pass + Codex clean) or **CAPPED at iter N** (which criteria still fail + Codex's open objections).
- The branch (`loop/<id>`) + the final `git diff main...HEAD` summary + the per-iteration Codex notes.
- Explicit: *not merged, not deployed* — your review + call.
- `git worktree remove ../wt-<id>` (leave the branch).

## Step 4 — Never
No merge. No deploy. No main. Codex sign-off is non-negotiable — a green self-check alone never closes the loop. Hit a cap → STOP honest, don't grind past the budget.

## Notes
- **Ultracode here = behavior, not a hidden toggle.** This command instructs workflow-orchestrated, adversarial, loop-to-goal operation for the duration of the goal. It does not flip a global session flag.
- **Codex independence is the point.** Claude grading its own work is the failure mode this guards against (single-judge bias + honor-system DNA). The adversary must come from outside Claude's context.
- Caps are the anti-grind mechanism. A goal that can't be met in MAX_ITERS is a goal that needs re-scoping — surface it, don't loop forever.
- Pairs with `/stress-test` (pre-loop: is the goal well-formed?) and `/build` (shares the branch-isolation + record.json discipline).
