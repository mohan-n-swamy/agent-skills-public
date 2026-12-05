---
name: learning
description: |
  Learn a hard skill fast + crack a hard problem cleanly (Ultralearning — Young; How to Solve It — Polya). SKIP: deciding WHAT to learn (strategy/decide); data analysis (data-fluency); software-design (engineering). Triggers: "/learning", "how do I learn X fast", "make a study plan", "I'm stuck on this problem", "Polya", "ultralearning", "deliberate practice".
pillar: effectiveness

---

> **BOUND BY THE COMMUNICATION DOCTRINE — `~/.agents/communication-doctrine.md`. Read it before applying anything below.**
> **P** give this reader the answer first, then the depth · **C1** one idea, then a period · **C2** simple words when they are exact; do not decorate · **C3** literal first, parallel only if exact · **C4** pieces and order, do not build the picture · **C5** end on the last thing they need · **C6** write, then pass through the canons, then produce.
> The rules are stated ONCE, in the doctrine. This skill cites the IDs and must not restate them. Writing to the world only. Session replies stay caveman. Any rule below that cannot serve P is decoration — drop it for that case and say so.

# learning

**Two lenses, one front door.** Pick by the verb:

| You are trying to… | Lens | First move |
|---|---|---|
| **Learn** a skill / tool / language / domain fast | **Ultralearning** (Young) | Metalearning: ask Why / What / How; split Concepts·Facts·Procedures; benchmark the field |
| **Solve** a specific hard problem you're stuck on | **Polya** (How to Solve It) | Name the principal parts (unknown · data · condition), then search for a related problem |

When in doubt: *acquiring a capability* → Ultralearning. *Cracking one problem* → Polya. They chain — Ultralearning's **Drill** principle is "find the bottleneck subskill"; Polya is how you then crack that subskill when it resists.

---

## Ultralearning — the 9 principles (Scott Young)

Intense, self-directed skill acquisition. Run as a *project*: map it, then attack it directly.

1. **Metalearning** — first draw a map (field, standards, resources, bottlenecks). Spend ~10% of total time researching *how* to learn it before diving in.
2. **Focus** — protect attention; unfocused time doesn't count. Five-minute rule to start; Pomodoro to sustain.
3. **Directness** — practice the actual task, not a convenient proxy. Transfer is weak; skip the inert intermediary.
4. **Drill** — isolate the weakest subskill, improve it, reintegrate. (This is where Polya plugs in.)
5. **Retrieval** — test yourself *before* you feel ready. Recall is a learning method, not just assessment.
6. **Feedback** — get correction early and often; separate signal from ego-pain and noise.
7. **Retention** — schedule review + real use so it survives the sprint. Spacing beats cramming.
8. **Intuition** — dig into *why* via the Feynman technique (explain it simply); don't fake understanding.
9. **Experimentation** — treat methods as hypotheses; when you plateau, test new tactics.

## Polya — the 4-phase method (How to Solve It)

Convert stuckness into structured search. Ask the canonical question at each phase.

| Phase | Ask yourself |
|---|---|
| **Understand the Problem** | What is the unknown? The data? The condition? Can I restate it plainly? Can I draw it? |
| **Devise a Plan** | Do I know a *related* problem? Can I use its result/method? Can I solve an easier/special case first? Did I use all the data? |
| **Carry Out the Plan** | Is each step correct? Can I *prove* each step, not just believe it? |
| **Look Back** | Can I check the result? Derive it differently? **Reuse the method elsewhere?** (Most people skip this — it's where the compounding is.) |

Heuristic devices when the direct attack stalls: **analogy · auxiliary problem · specialization · generalization · working backwards · decompose-and-recombine · reductio ad absurdum.** (Full set in `how-to-solve-it/chapters/ch02-03`.)

---

## Maps to Mohan's doctrine

- **Metalearning ≈ Sharpen the axe** (40:10) + Design-First — map before you march.
- **Directness ≈ V-gate verifies outcome** — practice/measure the real thing, not the proxy.
- **Drill ≈ hypothesis-graph** — isolate the failing node before fixing the whole.
- **Polya "Understand the Problem" ≈ probe-real-data** — name unknown/data/condition before solving.
- **Polya "Look Back" ≈ capture-lesson / G-guard** — turn one solve into a reusable method.
- **Retrieval/Feedback ≈ mechanism-not-intention** — test, don't assume it stuck.

Pairs with: `engineering` (software-design heuristics), `data-fluency` (how to learn statistics), `/study` (runs a deliberate session), `systems-thinking` (modeling a hard problem).

---

## Book-Grounded Reference Layer

On-demand depth. SKILL.md above is the front door; load a chapter only when you need the full tactics.

### Chapter Index

**Ultralearning** (`ultralearning/chapters/`)

| File | Covers |
|---|---|
| `ch00-framing.md` | What ultralearning is · the MIT Challenge · when to run a project |
| `ch01-metalearning.md` | Why/What/How · Concepts·Facts·Procedures · Expert Interview · 10% rule · Emphasize/Exclude |
| `ch02-focus.md` | Starting (5-min rule) · sustaining (Pomodoro) · flow vs deliberate practice |
| `ch03-directness.md` | Transfer problem · project-based / immersive / overkill methods |
| `ch04-drill.md` | Direct-then-drill · time-slicing · cognitive-component drills |
| `ch05-retrieval.md` | Testing effect · free recall · the Question-Book method |
| `ch06-feedback.md` | Outcome/informational/corrective feedback · how to not dodge punches |
| `ch07-retention.md` | Spacing · proceduralization · overlearning · mnemonics |
| `ch08-intuition.md` | Feynman technique · don't fool yourself · concrete examples |
| `ch09-experimentation.md` | Beyond mastery · experiment with resources, technique, style |
| `ch10-running-a-project.md` | The step-by-step: research → schedule → execute → review |

**How to Solve It** (`how-to-solve-it/chapters/`)

| File | Covers |
|---|---|
| `ch01-four-phase-method.md` | The 4 phases + canonical questions + the teacher's role |
| `ch02-heuristics-a-g.md` | Analogy · Auxiliary Problem/Elements · Decompose-Recombine · Definition · Generalization |
| `ch03-heuristics-h-z.md` | Induction · Specialization · Working Backwards · Variation · Setting up Equations · Reductio |
| `ch04-looking-back-and-problem-types.md` | Looking Back deep · Problems to Find vs Problems to Prove |
| `ch05-self-coaching.md` | Using the question-list as your own teacher · applying to non-math (debug/design/decisions) |

### Supporting Files

- `cheatsheet.md` — decision tables: which lens, 9 principles, 4 phases + questions, quick rules
- `glossary.md` — every named term/principle/heuristic, alphabetical, sourced
- `patterns.md` — actionable techniques (when / how / trade-off), grouped by book

### Topic Index (term → chapter)

- **10% rule, Expert Interview, Emphasize/Exclude** → UL `ch01`
- **Analogy, Auxiliary Problem, Generalization** → Polya `ch02`
- **Drill, time-slicing, bottleneck** → UL `ch04`
- **Feynman technique, intuition** → UL `ch08`
- **Five-minute rule, Pomodoro, flow** → UL `ch02`
- **Looking Back, Problems to Find/Prove** → Polya `ch04`
- **Retrieval, testing effect, Question-Book** → UL `ch05`
- **Spacing, overlearning, proceduralization** → UL `ch07`
- **Specialization, Working Backwards, Reductio** → Polya `ch03`
- **Transfer problem, directness** → UL `ch03`
- **Why/What/How, Concepts·Facts·Procedures** → UL `ch01`

---

---

## Examples

**Learning a new tool fast** — *"I need to get good at Polars in two weekends."*
→ Ultralearning. Metalearning first: ask Why (instrumental — replace pandas in a real pipeline), split Concepts (lazy frames, expressions) · Facts (API names) · Procedures (write+run real queries). Spend ~10% benchmarking the docs + one expert thread. Then **Directness**: port an actual pipeline, don't grind tutorial toy data. Drill the bottleneck (expression API), retrieve by closing the docs and reconstructing queries from memory.

**Stuck on a hard problem** — *"This dedup is O(n²) and I can't see how to make it linear."*
→ Polya. *Understand*: unknown = linear dedup; data = the records + key fn; condition = preserve first-seen order. *Devise a plan*: do I know a related problem? (set membership = hashing). Can I solve an easier case first? (dedup ignoring order). *Carry out*: hash-set pass. *Look Back*: can I reuse the method? → yes, this is the generic "seen-set" pattern; capture it.

**Coaching, not solving for them** — a teammate is stuck. Don't hand the answer — ask Polya's questions: *"What's the unknown? Do you know a related problem?"* The `ch05-self-coaching.md` question-list is the script.

## Troubleshooting

| Symptom | Fix | Source |
|---|---|---|
| Researched the topic for days, learned nothing | You blew the 10% rule. Stop; start direct practice now. | UL `ch01` |
| Can't make yourself start | Five-minute rule (commit to 5 min). If you start but quit → Pomodoro. | UL `ch02` |
| Studied a lot, can't do the real task | Proxy-practice trap. Switch to **Directness** — practice the actual task. | UL `ch03` |
| Rereading, nothing sticks | Switch to **Retrieval** — close the source, recall/solve/explain. | UL `ch05` |
| Same mistake repeatedly | **Drill** the bottleneck subskill in isolation, then reintegrate. | UL `ch04` |
| Forgot it a month later | **Retention** — space reviews + use it for real. | UL `ch07` |
| Pushing harder on a problem, no progress | Stop pushing — you're skipping **Devise a Plan**. Search for a related problem; try a special case. | Polya `ch01` |
| Problem statement feels slippery | Name the principal parts: unknown · data · condition (or hypothesis · conclusion). | Polya `ch04` |
| Got an answer but no confidence | **Look Back** — check the result, rederive it differently, prove each step. | Polya `ch04` |

---

**Sources**: Ultralearning (Scott Young, 2019) · How to Solve It (George Polya, 1945). Distilled via /book-distill 2026-06-14. Art of Statistics (Spiegelhalter) — separately distilled into `data-fluency/art-of-statistics/`, not duplicated here.
