---
name: data-fluency
pillar: effectiveness
description: |
  Data lifecycle lens — frame the question, analyse honestly, pick the metric, communicate the insight (Thinking with Data, Art of Statistics, Lean Analytics, Storytelling with Data). SKIP: pure ETL/SQL plumbing; non-data decision (decide/council). Triggers: "/data-fluency", "what metric", "is this stat legit", "how to chart this", "correlation or causation", "what's the OMTM".

---

> **BOUND BY THE COMMUNICATION DOCTRINE — `~/.agents/communication-doctrine.md`. Read it before applying anything below.**
> **P** give this reader the answer first, then the depth · **C1** one idea, then a period · **C2** simple words when they are exact; do not decorate · **C3** literal first, parallel only if exact · **C4** pieces and order, do not build the picture · **C5** end on the last thing they need · **C6** write, then pass through the canons, then produce.
> The rules are stated ONCE, in the doctrine. This skill cites the IDs and must not restate them. Writing to the world only. Session replies stay caveman. Any rule below that cannot serve P is decoration — drop it for that case and say so.

# Data Fluency — frame · analyse · metricize · communicate

A working lens over the full data lifecycle. Four complementary books, each owning one phase. Answer from the lens for speed; load a chapter when you need the source-grounded detail (Truth pillar: source→claim).

## The lifecycle (which book for which question)

| Phase | Question | Book |
|---|---|---|
| **Frame** | What are we actually asking? What's the deliverable? | Thinking with Data — **CoNVO** (Context · Need · Vision · Outcome) |
| **Analyse** | Is this true? How sure? What could fool me? | The Art of Statistics — correlation≠causation, intervals, p-values, Bayesian updating |
| **Metricize** | Which number matters now? | Lean Analytics — **OMTM**, vanity vs actionable, 5 stages, 6 models |
| **Communicate** | How does the audience see it instantly? | Storytelling with Data — context, preattentive attributes, declutter, the Big Idea |

## Fast-reference frameworks (the spine)
- **CoNVO** (frame any data request): Context · Need · Vision · Outcome. No analysis until all four are named.
- **OMTM — One Metric That Matters**: pick the single metric for your current stage; everything else is secondary. Beware **vanity metrics** (go-up-and-feel-good, not actionable).
- **Correlation ≠ causation**: a relationship is not a cause; hunt confounders before claiming why.
- **Signal vs noise / how sure**: never a point estimate without an interval; a p-value is not the probability you're right.
- **Storytelling**: lead with the **Big Idea** (one sentence), build a **storyboard**, use **preattentive attributes** (colour/size/position) to direct the eye, **declutter** ruthlessly.

---

## Book-Grounded Reference Layer (on-demand)

Each book is a sub-module: `<book>/chapters/*.md` + `<book>/{glossary,patterns,cheatsheet}.md`. Distilled via `/book-distill` (Codex synthesis) 2026-06-07.

### Thinking with Data — Max Shron (framing)
`thinking-with-data/` · CoNVO · arguments · patterns of reasoning · causality
- [ch01 scoping: why before how](thinking-with-data/chapters/ch01-scoping-why-before-how.md) · [ch02 what next](thinking-with-data/chapters/ch02-what-next.md) · [ch03 arguments](thinking-with-data/chapters/ch03-arguments.md) · [ch04 patterns of reasoning](thinking-with-data/chapters/ch04-patterns-of-reasoning.md) · [ch05 causality](thinking-with-data/chapters/ch05-causality.md) · [ch06 putting it together](thinking-with-data/chapters/ch06-putting-it-all-together.md)
- [glossary](thinking-with-data/glossary.md) · [patterns](thinking-with-data/patterns.md) · [cheatsheet](thinking-with-data/cheatsheet.md)

### The Art of Statistics — David Spiegelhalter (analysis)
`art-of-statistics/` · PPDAC · regression · probability · hypothesis testing · Bayes
- [ch01 proportion](art-of-statistics/chapters/ch01-getting-things-in-proportion.md) · [ch02 summarizing numbers](art-of-statistics/chapters/ch02-summarizing-and-communicating-numbers.md) · [ch03 populations & measurement](art-of-statistics/chapters/ch03-populations-and-measurement.md) · [ch04 what causes what](art-of-statistics/chapters/ch04-what-causes-what.md) · [ch05 regression](art-of-statistics/chapters/ch05-modelling-relationships-using-regression.md) · [ch06 algorithms & prediction](art-of-statistics/chapters/ch06-algorithms-analytics-and-prediction.md) · [ch07 estimates & intervals](art-of-statistics/chapters/ch07-estimates-and-intervals.md) · [ch08 probability](art-of-statistics/chapters/ch08-probability.md) · [ch09 probability + statistics](art-of-statistics/chapters/ch09-putting-probability-and-statistics-together.md) · [ch10 answering questions / claiming discoveries](art-of-statistics/chapters/ch10-answering-questions-and-claiming-discoveries.md) · [ch11 the Bayesian way](art-of-statistics/chapters/ch11-bayesian-way.md) · [ch12 how things go wrong](art-of-statistics/chapters/ch12-how-things-go-wrong.md) · [ch13 doing statistics better](art-of-statistics/chapters/ch13-how-we-can-do-statistics-better.md) · [ch14 in conclusion](art-of-statistics/chapters/ch14-in-conclusion.md)
- [glossary](art-of-statistics/glossary.md) · [patterns](art-of-statistics/patterns.md) · [cheatsheet](art-of-statistics/cheatsheet.md)

### Statistics Done Wrong — Alex Reinhart (analysis — the failure modes)
`statistics-done-wrong/` · how analyses mislead: power, p-hacking, base-rate fallacy, researcher freedom. Companion to Art of Statistics — read when vetting a claim for how it could be wrong.
- [ch00 intro](statistics-done-wrong/chapters/ch00-introduction.md) · [ch01 significance](statistics-done-wrong/chapters/ch01-statistical-significance.md) · [ch02 power](statistics-done-wrong/chapters/ch02-statistical-power.md) · [ch03 pseudoreplication](statistics-done-wrong/chapters/ch03-pseudoreplication.md) · [ch04 p-value & base rate](statistics-done-wrong/chapters/ch04-p-value-base-rate.md) · [ch05 bad judges of significance](statistics-done-wrong/chapters/ch05-bad-judges-of-significance.md) · [ch06 double-dipping](statistics-done-wrong/chapters/ch06-double-dipping.md) · [ch07 continuity errors](statistics-done-wrong/chapters/ch07-continuity-errors.md) · [ch08 model abuse](statistics-done-wrong/chapters/ch08-model-abuse.md) · [ch09 researcher freedom](statistics-done-wrong/chapters/ch09-researcher-freedom.md) · [ch10 everybody makes mistakes](statistics-done-wrong/chapters/ch10-everybody-makes-mistakes.md) · [ch11 hiding the data](statistics-done-wrong/chapters/ch11-hiding-the-data.md) · [ch12 what can be done](statistics-done-wrong/chapters/ch12-what-can-be-done.md)
- [glossary](statistics-done-wrong/glossary.md) · [patterns](statistics-done-wrong/patterns.md) · [cheatsheet](statistics-done-wrong/cheatsheet.md)

### Lean Analytics — Croll & Yoskovitz (metrics)
`lean-analytics/` · OMTM · vanity vs actionable · 5 stages · 6 business models
- [ch01-02 foundations / lean thinking](lean-analytics/chapters/ch01-02-foundations-lean-thinking.md) · [ch03 methodology](lean-analytics/chapters/ch03-lean-methodology.md) · [ch04 data-driven approach](lean-analytics/chapters/ch04-data-driven-approach.md) · [ch05 metric types](lean-analytics/chapters/ch05-metric-types.md) · [ch06 business models & good metrics](lean-analytics/chapters/ch06-business-models-good-metrics.md) · [ch07 OMTM](lean-analytics/chapters/ch07-omtm.md) · [ch08 correlation & causation](lean-analytics/chapters/ch08-correlation-causation.md) · [ch09 lean analytics cycle](lean-analytics/chapters/ch09-lean-analytics-cycle.md) · [ch10-14 implementation](lean-analytics/chapters/ch10-14-benefits-drawbacks-implementation.md)
- [glossary](lean-analytics/glossary.md) · [patterns](lean-analytics/patterns.md) · [cheatsheet](lean-analytics/cheatsheet.md)

### Storytelling with Data — Cole Nussbaumer Knaflic (communication)
`storytelling-with-data/` · context · preattentive attributes · declutter · Big Idea · storyboard
- [ch01 importance of context](storytelling-with-data/chapters/ch01-the-importance-of-context.md) · [ch02 choosing an effective visual](storytelling-with-data/chapters/ch02-choosing-an-effective-visual.md) · [ch03 clutter is your enemy](storytelling-with-data/chapters/ch03-clutter-is-your-enemy.md) · [ch04 focus attention](storytelling-with-data/chapters/ch04-focus-your-audiences-attention.md) · [ch05 think like a designer](storytelling-with-data/chapters/ch05-think-like-a-designer.md) · [ch06 dissecting model visuals](storytelling-with-data/chapters/ch06-dissecting-model-visuals.md) · [ch07 lessons in storytelling](storytelling-with-data/chapters/ch07-lessons-in-storytelling.md) · [ch08 pulling it together](storytelling-with-data/chapters/ch08-pulling-it-all-together.md) · [ch09 case studies](storytelling-with-data/chapters/ch09-case-studies.md) · [ch10 final thoughts](storytelling-with-data/chapters/ch10-final-thoughts.md)
- [glossary](storytelling-with-data/glossary.md) · [patterns](storytelling-with-data/patterns.md) · [cheatsheet](storytelling-with-data/cheatsheet.md)

### Information Dashboard Design — Stephen Few (communication — dashboards)
`information-dashboard-design/` · at-a-glance monitoring · 13 mistakes · visual perception · eloquence through simplicity. Companion to Storytelling with Data for monitoring surfaces.
- [ch01 clarifying the vision](information-dashboard-design/chapters/ch01-clarifying-the-vision.md) · [ch02 uses & data](information-dashboard-design/chapters/ch02-variations-in-dashboard-uses-and-data.md) · [ch03 thirteen common mistakes](information-dashboard-design/chapters/ch03-thirteen-common-mistakes-in-dashboard-design.md) · [ch04 visual perception](information-dashboard-design/chapters/ch04-tapping-into-the-power-of-visual-perception.md) · [ch05 eloquence through simplicity](information-dashboard-design/chapters/ch05-eloquence-through-simplicity.md) · [ch06 display media](information-dashboard-design/chapters/ch06-effective-dashboard-display-media.md) · [ch07 designing for usability](information-dashboard-design/chapters/ch07-designing-dashboards-for-usability.md) · [ch08 putting it together](information-dashboard-design/chapters/ch08-putting-it-all-together.md)
- [glossary](information-dashboard-design/glossary.md) · [patterns](information-dashboard-design/patterns.md) · [cheatsheet](information-dashboard-design/cheatsheet.md)

---

## Maps to Mohan's doctrine
- **CoNVO** = rigor-protocol Map step + Design-First (frame before building); also bluf (Outcome first).
- **OMTM** = cost-gate (smallest sufficient) + Drucker's concentration (the one priority).
- **Correlation≠causation / confounders** = hypothesis-graph + probe-real-data.
- **Vanity metrics** = brutal-honesty (measure what's actionable, not what flatters).
- **Storytelling Big Idea** = BLUF; **declutter** = caveman.

> Built via `/book-distill` 2026-06-07. Fold-by-domain: 4 data books → 1 skill, not 4. Add future data books as new `<book>/` sub-modules; keep this lens as the front door.
