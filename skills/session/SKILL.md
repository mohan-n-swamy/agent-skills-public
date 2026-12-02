---
name: session
description: >
  Session continuity ladder (park, save, resume, wrap-up), lesson capture, single next physical action (/next),
  and session safety gates (/careful, /freeze) across Claude, Grok, and Antigravity.
  Triggers: "/session", "/park", "park this", "/save", "checkpoint this", "/resume", "pick up where we left off",
  "/wrap-up", "we're done here", "/capture-lesson", "remember this lesson", "/next", "what now?",
  "/careful", "careful mode", "/freeze", "freeze mode", "read-only mode".
---

> **BOUND BY THE COMMUNICATION DOCTRINE — `~/.agents/communication-doctrine.md`. Read it before applying anything below.**
> **P** give this reader the answer first, then the depth · **C1** one idea, then a period · **C2** simple words when they are exact; do not decorate · **C3** literal first, parallel only if exact · **C4** pieces and order, do not build the picture · **C5** end on the last thing they need · **C6** write, then pass through the canons, then produce.
> The rules are stated ONCE, in the doctrine. This skill cites the IDs and must not restate them. Writing to the world only. Session replies stay caveman. Any rule below that cannot serve P is decoration — drop it for that case and say so.

# Session — Continuity Ladder, Next Action & Safety Modes

Pick the requested mode and read **only** its reference file before acting:

| Mode | Triggers | Reference to Read | Summary |
|---|---|---|---|
| **park** | `/park`, "park this", "pause at next logical point" | `references/park.md` | Rung 1: local `.session/<slug>/resume.md` + thin pointer only (no doc/wiki/OB churn). |
| **save** | `/save`, "checkpoint this", "commit and push" | `references/save.md` | Rung 2: verify repo, stage named files, commit, push, stamp `.session/`, 1-line pointer in docs/wiki/OB. |
| **resume** | `/resume`, "pick up where we left off" | `references/resume.md` | Local-first `.session/<slug>/resume.md` reader; surfaces branch, worktree, and exact resume point. |
| **wrap-up** | `/wrap-up`, "close this out", "we're done here" | `references/wrap-up.md` | Rung 3: parallel git + live VPS probe (`unverified` if unreachable), rebase CLAUDE/STATUS/wiki/OB. |
| **capture-lesson** | `/capture-lesson`, "save this lesson" | `references/capture-lesson.md` | Distill non-obvious incident/bug root cause into `gotchas-index.md` / OB. |
| **next** | `/next`, "what now?", "next action" | `references/next.md` | GTD discipline: surface the single next concrete physical action, not a backlog. |
| **careful** | `/careful [on\|off\|status]`, "careful mode" | `references/careful.md` | Run `bash ~/.claude/scripts/mode-toggle.sh careful <toggle\|on\|off\|status>` (gates destructive Bash across providers). |
| **freeze** | `/freeze [on\|off\|status]`, "freeze mode", "read-only mode" | `references/freeze.md` | Run `bash ~/.claude/scripts/mode-toggle.sh freeze <toggle\|on\|off\|status>` (blocks file writes/edits across providers). |
