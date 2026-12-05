---
name: build
pillar: rigor
description: >
  Autonomous worktree-isolated feature builder across three modes: on-demand single feature (/build),
  unattended queue loop (/overnight-build, .overnight/ queue), and adversarial loop-to-goal (/mudda-cheekara, --ultracode).
  Consolidates build + overnight-build + mudda-cheekara. Never commits/merges to main/master, never deploys, leaves draft PRs.
---

> **BOUND BY THE COMMUNICATION DOCTRINE — `~/.agents/communication-doctrine.md`. Read it before applying anything below.**
> **P** give this reader the answer first, then the depth · **C1** one idea, then a period · **C2** simple words when they are exact; do not decorate · **C3** literal first, parallel only if exact · **C4** pieces and order, do not build the picture · **C5** end on the last thing they need · **C6** write, then pass through the canons, then produce.
> The rules are stated ONCE, in the doctrine. This skill cites the IDs and must not restate them. Writing to the world only. Session replies stay caveman. Any rule below that cannot serve P is decoration — drop it for that case and say so.

# /build — Autonomous Worktree Build Engine

Shared engine: `Workflow({ scriptPath: "~/.claude/workflows/overnight-feature-build.js", args: { feature, deadlineEpoch: DEADLINE } })`.

**Hard invariants (ALL modes — never relaxed):**
- NEVER commit to / merge into `main`/`master`. All work on a `build/<id>` branch in a worktree (or `overnight/<id>` / `loop/<id>`).
- Assert `git branch --show-current`: assert the new branch != main/master, abort if not.
- NEVER deploy. NEVER merge a PR. Leave a draft PR for human review.
- Honor token budget + wall-clock cap (`OVERNIGHT_MAX_WALL_HOURS`, default 5h).

## Pick the Mode & Read Its Full Procedure

| Mode | Trigger | Reference to Read |
|---|---|---|
| **On-Demand Feature** (`/build [--bg] <desc>`) | Default `/build` in any repo | `references/on-demand.md` |
| **Overnight Queue** (`/build --overnight`, `/overnight-build`) | Scheduled or `.overnight/queue.md` batch | `references/overnight-build.md` |
| **Ultracode Loop-to-Goal** (`/build --ultracode`, `/mudda-cheekara`) | Multi-iteration criteria + cross-provider adversary sign-off | `references/mudda-cheekara.md` |
