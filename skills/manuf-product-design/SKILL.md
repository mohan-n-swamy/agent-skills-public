---
name: manuf-product-design
pillar: rigor
description: |
  Use WHEN planning a non-trivial build BEFORE any code — so any `coder` role worker can assemble it without inventing UI or data. STARTS with a hard-gated PRODUCT phase: PRD + PR-FAQ drafted WITH the user, then **the two walks** (each person backward, each step forward, a second read by another provider, done as counts checked by a script), then the user's LOCK, then the brief (kit by audience; frontend-taste for marketing pages only), then **auteur packs** worked backward from the PRD flow (user-locked; vendored into design/; data file = state contract). Only then authors the executor-proof PRODUCT-DESIGN PACK (HLD/LLD/decomposition) that **implements those packs faithfully** — no hand-rolled CSS, no dummy values for production paths. All delegated passes route through `mcp-brain-router` roles (`thinker` / `adversary` / `coder` / `qa`) — never hardcode model names. Pack lands in specs/NNN-feature/, consumed by `/manufacture assemble`. SKIP WHEN: trivial change (/manuf-change-request) or pack exists (/manufacture assemble). Also the way in for a large product whose PRD already exists and carries the owner's rulings: it starts at the walk, not at PRD authoring. Triggers: "walk the PRD", "backward and forward walk", "/manufacture product-design", "author a product-design pack", "design pack", "executor-proof plan", "HLD LLD spec this", "PRD this", "product pass".
---

> **BOUND BY THE COMMUNICATION DOCTRINE — `~/.agents/communication-doctrine.md`. Read it before applying anything below.**
> **P** give this reader the answer first, then the depth · **C1** one idea, then a period · **C2** simple words when they are exact; do not decorate · **C3** literal first, parallel only if exact · **C4** pieces and order, do not build the picture · **C5** end on the last thing they need · **C6** write, then pass through the canons, then produce.
> The rules are stated ONCE, in the doctrine. This skill cites the IDs and must not restate them. Writing to the world only. Session replies stay caveman. Any rule below that cannot serve P is decoration — drop it for that case and say so.

# manuf-product-design — author a executor-proof product-design pack

> The **planning half** of the Manufacturing Protocol. Where `/manufacture` (§9 change-mode) starts at Diagnose assuming a design exists, THIS produces that design — the full HLD/LLD/decomposition/UI-flow/risk pack — so granular the executor is a typist, not a thinker. Companion: `/manufacture assemble` (the build half). Canon: `~/.claude/rules/design-discipline.md` §8 (end-first) + §9 (manufacturing).
>
> **Shared skill tree:** this file lives under `~/.agents/skills/` (hardlinked to `~/.claude/skills/`). Claude · Codex · Grok all load it — edit here once.

## Canonical UI pipeline (HARD — named failure modes 2026-07-19)

```
PRD + PR-FAQ DRAFTED WITH THE USER  ⇄  revisions write BACK here all the way down
        ↓
FLOWS, MECE, per stakeholder   (3a — the primary artifact)
        ↓
ENTITIES + SCENARIO MATRIX     (3b)    ACTOR CATALOGUES (3c)
        ↓
SCREEN LIST                    (derived from flows — never authored directly)
        ↓
THE TWO WALKS + SECOND READ    (3d — reads the flows and the screen list, in words; eight counts at zero before any screen is drawn)
        ↓
USER LOCK #1                   (3e — PRD + PR-FAQ, only after `walk-check.py` exits 0)
        ↓
BRIEF           (kit by audience, U0; product UI: from the step sheets · marketing: frontend-taste §0 Design Read + three dials → design/TASTE-BRIEF.md)
        ↓
PROMPT AUDIT    (adversarial, BEFORE any slot is spent — see §Prompt audit)
        ↓
auteur          (or the Claude Design route for the login in use — step 4b; every prompt embeds TASTE-BRIEF **and binds the design system**)
        ↓
USER LOCK #2    (review packs; iterate auteur until LOCKED)
        ↓
vendor → specs/NNN-feature/design/   (mocks + data contract — NOT optional)
        ↓
HLD / LLD / components / ui-flow     (implement design/ FAITHFULLY on first pass)
        ↓
/manufacture assemble                (code from pack only — NEVER re-design or invent CSS)
```

**Three failure modes this kills (observed when shipping to production):**

| Failure | Ban |
|---|---|
| **Auteur pack never lands in specs** | Gate #2 incomplete until files exist under `design/` and `manifest.json` `ui_screens[].mock` points at them under `design/`. Prompt-only without vendored files = REJECT. |
| **Specs invent hand-rolled UI** | HLD/LLD/CODE for any UI surface MUST cite `design/<file>` and implement structure/tokens from that pack. No parallel CSS system invented in the planner. |
| **Design system attached but unused** (2026-08-22, cost 8 screens) | A bound design system is NOT enough. If the prompt does not name it, the generator hand-rolls something brand-*flavoured* and `_ds/` never materialises in the project. Every prompt MUST say: use the bound components and tokens under `_ds/`, copy them in if that folder is empty, style with `var(--*)` and never guessed hex. Verify by `list_files(project,"_ds")` returning files — an empty `_ds/` means every screen in that project is hand-rolled, whatever it looks like. |
| **Slots spent on prompts already known to be wrong** (2026-08-22) | A generation slot is 5–20 min of serialised browser time and cannot be parallelised. A prompt defect costs nothing to fix before, and a full re-run after. Audit every prompt against the pack BEFORE generating. Never generate from a prompt with an open confirmed defect. |
| **Dummy values on production paths** | Data contract uses **real SoT field names** (API/DB/OB). Placeholder/dummy/sample/lorem requires `NEEDS_LIVE_WIRE` + component STOP — never silently ship as production. |

## The core idea (read this first)

**Intelligence lives in the PLAN, not the executor.** (Ousterhout: pull complexity downward — into the deep module, away from the caller.) The planner brain (Fable → Opus) absorbs ALL the design complexity so each component's interface becomes trivially shallow: exact file, verbatim code, exact command, expected output. A component spec is **executor-proof** when it has *zero degrees of freedom* — every decision pre-made, every check pre-written. If the executor must *decide* anything, the plan failed → split the component smaller.

## Swappable brain — one job, one contract, different model

Use the **maximum effort each tier supports**. Order is fixed: Fable → Opus.

**A30 (Mohan, 2026-11-23): two providers only, Grok and Claude.** Codex, GLM, DeepSeek and Kimi are out of every role, so Codex left this order and the worker tiers below. A30 is in pull request dotagents#49 and the router change in mcp-brain-router#19, both his to merge. Until he merges them, A30 is his ruling in a pull request and not yet doctrine on main. This skill follows the ruling.

| Brain | Runs | Prompt style | When |
|---|---|---|---|
| **`thinker` role** | `mcp-brain-router delegate --role thinker` | goal-level planning & architecture | primary |
| **`adversary` role** | `mcp-brain-router delegate --role adversary` | cross-provider critique (A28) | review |

The **output contract is identical** — Opus at assemble-time can't tell (and doesn't care) which brain authored the pack. Fable is a delegation model: rigid step-by-step prompts DEGRADE it and can trigger `stop_reason:"refusal"`. So this skill states the JOB and the OUTPUT CONTRACT at goal level; the granularity is enforced on the DELIVERABLE (the executor-proof validator), never by micro-scripting the planner's reasoning.

**Fable API runner must:** delete `temperature`/`top_p`/`top_k`/`budget_tokens`/`thinking:disabled` (all 400 on Fable 5.2); use `effort` param (max); handle `stop_reason:"refusal"` (headless = no auto-reroute) → on refusal/exhaustion, go to **Opus 5.5** in-session. A review of the planner's work still crosses providers (A28): it goes to Grok.

## Where to start (2026-11-23)

Start where the product is. Do not redo what the owner already ruled.

| You have | Start at | Skip | Still required |
|---|---|---|---|
| An idea, no PRD | Phase 0 step 0 | nothing | everything below |
| A PRD that exists and carries the owner's rulings, not locked (adopted from someone else, or generated from a model) | Step 0, with the PRD and each ruling as TRACE rows. Then 3a. | Step 1, and the solution brief in step 2. Do not rewrite the PRD. `pr-faq.md` is still written, from the PRD. | The principles file, locked. Steps 3a to 3c as a map of that PRD. Step 3d. Then lock gate #1. |
| A locked PRD, with step 3d's counts at zero (`walk-check.py` exits 0) | Step 4 | Steps 0 to 3e | Lock gate #2 and everything after |

**An adopted PRD is not a locked PRD.** Only the owner locks it, and he locks it after the walk, not before.
The owner's rulings keep their ids. What this skill adds is a draft with a draft id, never shown as his.
`pr-faq.md` is still written, from the PRD, because `manuf-pack-validate.sh` checks both stamps.

**A product too big for one `specs/NNN-feature/` folder is sliced, and the skill runs once per slice.**
Keep one folder for the whole product: its PRD, principles, map (3a to 3c) and walk (3d). Run steps 0 to 3d there once, because one person's needs cross slices.
Then slice for design and build. The first slice is a thin path: one life stage end to end, with every actor, step and screen it touches, down to real data.
Run steps 4 to 13 once per slice, each in its own `specs/NNN-slice/` pack. Its TRACE rows point at the product folder. Step 11b and `specs/golden-thread.json` are then mandatory.
The validator checks each pack on its own, so a slice's `prd.md` is that slice's part of the locked PRD, extracted and not rewritten, and stamped by the owner.
No slice pack had been built this way when this was written.

## Phase 0 — PRODUCT (hard-gated, interactive, before ANY architecture)

The failing pattern this kills: designing architecture off a fuzzy goal, generating UI at assemble-time, discovering the product was wrong after components are built. Instead: **work backward from the product.** Phase 0 implements the **SHAPE** framework (S Specify-Impact · H Highlight-Problem · A Articulate-Solution · P Prototype-&-Prove; E Execute-Evaluate-Embed = the design half + assemble). Full framework, actor roles, and stage table: `references/shape.md`. SHAPE is mandatory for Tools & Systems; the Tool-vs-System call is made at A and recorded in prd.md. **For packs with UI screens, no engineering handover without a working prototype. Backend-only packs hand over without one.** Phase 0 always runs in-session (needs the user); the swappable planner brain takes over only AFTER the locks.

0. **TRACE — before the PRD (HARD, 2026-09-27).** Write `TRACE.md`: every approved upstream item (concept pages, PR-FAQ, decisions, research, Mohan's notes) as one row `| C-NN | source path:line | item | CARRY |`. Every later artifact that implements an item carries its ID literally: `prd.md`, then the design prompts (`ui-flow.md`, `design/*.md`, `design/prompts/`), then the contract (`lld.md`, `architecture.md`, `components/`). If the pack keeps prompts or contracts elsewhere (`prompts/*.txt`, `pack/*/lld.md`), declare them: `Stage design: prompts/*.txt, ui-flow.md`. A backend-only pack says `Stage design: none — <reason>`. An item can leave a stage only as `DROPPED at <stage>: <reason> — approved by Mohan YYYY-MM-DD, decision: <file>`, and the decision file needs the line `Approved: drop <ID> at <stage> by Mohan <same date>`. Only Mohan approves a drop. A second model (A28) checks that the extraction missed nothing. Its report is the `Extraction review:` file, with `Result: PASS` and `Table: <sha>` (print it with `trace-check.py <spec> --table-sha`), so any later change to the table needs a new review. Enforced by `~/.claude/scripts/trace-check.py`. The trace-lock gate refuses a PRD `Locked:` stamp while an ID is missing, and after the lock it refuses any edit that would leave an approved ID out of that file's stage. `manuf-pack-validate.sh` §7 refuses assemble. Why: spec 219's PRD collapsed the approved station-level lab floor (§7.5), and every design prompt came from that PRD, so the concept never reached a screen. Limit: the gate catches a silent drop, not a deliberate one. An ID pasted into a comment passes, so carry the ID where the item is actually specified.
1. **S+H — PRD** — `prd.md`: §Impact (objective + subjective metrics — what should change, move, feel different), §Problem (evidence + baseline data — who, when), FULL functionality, end-to-end flow, non-goals. Nothing downstream may exist that the PRD doesn't imply.
2. **A — Solution brief + PR-FAQ** — prd.md §Solution (plain English · minimum UX · data sources · AI capability used · what it does NOT do · **Tool-vs-System decision**) + `pr-faq.md`: working-backwards announcement + FAQ (customer + internal hard questions).
3. **REVIEW THE DRAFT WITH THE USER (forced iteration, no stamp yet)** — present PRD + PR-FAQ via AskUserQuestion. Minimum ONE critique round — never accept first-pass approval without surfacing your own weakest points. Loop revise→re-present until the user says the draft is ready to walk. Nothing is stamped here. The lock is step 3e, after the walk (2026-11-23, at Mohan's word: the PRD is complete when the two walks meet, so it is locked after them).
3a. **FLOW ENUMERATION FOR EVERY STAKEHOLDER (HARD — the FIRST derivation, before entities, before screens).**

   **The flows are the primary artifact. The screen list is derived from them, never the other way round.** A screen inventory written straight from the PRD narrative covers the moments the narrative happened to mention. Flows enumerated per stakeholder cover the work people actually do.

   **Go MECE, by stage in the thing's life, not by feature area.** Feature-area grouping hides gaps because it mirrors how the team is organised; life-stage grouping exposes them because a thing must pass through every stage. A worked set of eleven groups that has survived contact:

   > **Acquire · Hold · Service · Software & services · People · Release · Money · Truth · Governance · Push · Observe**

   `Truth` (reconciliation, corrections, sync health, legacy import), `Push` (digests, reminder ladders, send history) and `Observe` (leadership views, portfolio, catalogues) are the three groups teams almost always omit, because none of them is a feature anybody asked for — they are what keeps the other eight honest.

   **Enumerate per stakeholder, not in the abstract.** Walk each actor and ask what jobs they come to do. The same flow reached by two actors is one flow with two entry points, not two flows — but a job only one actor has is the one most likely to be missed entirely.

   **Two checks, both written into the pack and both provable:**
   - **A flow with no screen is a gap.** Something has to carry it.
   - **A screen in no flow is dead weight.** Cut it, or find the flow it serves.

   Every flow names the screens that carry it, and a cross-check section proves both directions. Expect the count to grow through consolidation: fifty flows became fifty-nine on the second pass, and the nine were not new scope, they were things nobody had named.

   Only once the flows are MECE do you derive entities (3b) and actor catalogues (3c). Order matters: flows say what happens, entities say what it happens to, catalogues say who it happens for. Deriving entities first produces a data model with no verbs.

3b. **ENTITY MODEL + SCENARIO MATRIX (HARD, before any screen is named).** A screen inventory written from the PRD narrative covers the moments the narrative happened to describe. That is recall, not coverage, and its gaps are findable only by someone happening to think of them. Derive the inventory instead. Two artifacts, both in the pack:

   **`ENTITY-MODEL.md` — stop at each entity.** Enumerate every entity (test: does it have its own identity, its own lifecycle, and can something else refer to it). For EACH, exhaust four questions and do not move on until all four are answered: (1) what is it and what gives it identity · (2) what does it NEED, every attribute, to exist and be useful · (3) what does it DO, the complete set of things that happen to it or through it · (4) what STATES can it be in, as a closed vocabulary. Then declare **one universal status model** used by every entity, so no screen improvises its own words. It must distinguish: **Provisional · Active · Inactive · Suspended · Archived · Superseded · Purged.** Three rules that carry their weight: *inactive is not archived* (a paused subscription and a sabbatical seat are still owned and still counted) · *archived is not deleted* (an archived record still answers what it was, who held it, what it cost, how it ended) · *renewal produces a chain, never an overwrite* (the prior period is superseded and points forward, because "what did we pay last time" is the question at every negotiation).

   **`SCENARIO-MATRIX.md` — generate, do not recall.** Scenarios are the cross-product of orthogonal axes: **ENTITY × PHASE × MODE.** Phases are universal (Acquire · Prepare · Assign · Operate · Move · Recover · Retire · **Archive**). Modes are Normal · Exception · **Correction** · Bulk. Every cell is filled or explicitly marked not-applicable **with a reason** — that is what makes a gap visible as an empty cell rather than as something nobody thought of.

   **Two axes are always forgotten and must be checked by name.** **Archive** is a phase, not an endpoint: the disposed asset, the cancelled contract, the departed person and the closed site all keep answering questions. **Correction** is a mode: if state is derived from an append-only log, a wrong fact needs a superseding row, and if no screen offers one the only route is a database write — precisely the side channel the design exists to prevent.

   Then derive the screen inventory from the model: every attribute needs a capture surface and a display surface · every action needs a screen · every state needs something that moves records into and out of it · every relationship needs a screen that establishes it. **Prefer folding into an existing screen over inventing a new one; a screen per action is a failure, not thoroughness.** No two screens may WRITE the same attribute — name the owner, the rest read.


> **Progressive load (2026-11-28):** Detailed procedures, edge cases, and templates moved to [`references/detailed-guide.md`](references/detailed-guide.md) — **Read `references/detailed-guide.md` before executing the steps below.**
