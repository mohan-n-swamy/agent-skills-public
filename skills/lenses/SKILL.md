---
name: lenses
description: |
  Book-distilled thinking lenses, loaded on demand; one router for eight lenses. Use when one of these domains is the subject, or on "/lenses <name>". strategy (Playing to Win, Working Backwards): "where to play", "how to win", "strategy cascade", "PR/FAQ", "six-pager", "what's our strategy", "strategy offsite". product (Inspired, Mom Test, build trap): "product discovery", "what to build", "roadmap", "talk to customers", "opportunity solution tree", "MVP", "product risk". engineering (Philosophy of SW Design, DDIA, DORA): "software design", "complexity", "deep modules", "replication", "DORA metrics", "technical debt", "architecture". operations (Toyota Way, Deming, Checklist Manifesto): "process improvement", "lean", "kaizen", "remove waste", "5 whys", "checklist", "SOP", "root cause". data-fluency (Thinking with Data, Lean Analytics): "what metric", "is this stat legit", "how to chart this", "correlation or causation", "what's the OMTM". customer-experience (Effortless Experience, Service Design Doing): "customer journey", "journey map", "service blueprint", "reduce effort", "CES", "service recovery", "patient experience". systems-thinking (Meadows): "feedback loop", "leverage point", "stock and flow", "unintended consequences", "second-order effects", "system trap". learning (Ultralearning, Polya): "how do I learn X fast", "study plan", "I'm stuck on this problem", "deliberate practice".
---

> **BOUND BY THE COMMUNICATION DOCTRINE — `~/.agents/communication-doctrine.md`. Read it before applying anything below.**
> **P** give this reader the answer first, then the depth · **C1** one idea, then a period · **C2** simple words when they are exact; do not decorate · **C3** literal first, parallel only if exact · **C4** pieces and order, do not build the picture · **C5** end on the last thing they need · **C6** write, then pass through the canons, then produce.
> The rules are stated ONCE, in the doctrine. This skill cites the IDs and must not restate them. Writing to the world only. Session replies stay caveman. Any rule below that cannot serve P is decoration — drop it for that case and say so.

# Lens router

Pick the lens that fits, then Read only that file. It links its own book folders; open those only as the lens directs.

All eight book-distilled lenses live inside `~/.claude/skills/lenses/<lens>/` (`~/.agents/skills/lenses/<lens>/`) across Claude, Grok, and Antigravity. Read only the matching lens file below, then open its book folders only as directed.

| Lens | Read | Use for |
|---|---|---|
| strategy | `~/.claude/skills/lenses/strategy/GUIDE.md` | where to play, how to win, strategy cascade, PR/FAQ, six-pager |
| product | `~/.claude/skills/lenses/product/GUIDE.md` | discovery, roadmap, customer interviews, MVP, product risk |
| engineering | `~/.claude/skills/lenses/engineering/GUIDE.md` | software design, complexity, data systems, DORA, tech debt |
| operations | `~/.claude/skills/lenses/operations/GUIDE.md` | process improvement, lean, kaizen, 5 whys, SOP, checklists |
| data-fluency | `~/.claude/skills/lenses/data-fluency/GUIDE.md` | what metric, is this stat legit, chart choice, causation |
| customer-experience | `~/.claude/skills/lenses/customer-experience/GUIDE.md` | journey map, service blueprint, reduce effort, recovery |
| systems-thinking | `~/.claude/skills/lenses/systems-thinking/GUIDE.md` | feedback loops, leverage points, second-order effects, traps |
| learning | `~/.claude/skills/lenses/learning/GUIDE.md` | learn a skill fast, study plan, stuck on a problem |

Rules:
- If the user typed `/lenses <name>` or named a lens, load that one.
- If two lenses fit, load the closer one first; load the second only if the first points to it.
- The lens file's own SKIP and communication-doctrine notes still bind.
- Single-decision routing is `decide`/`council`, not here.
