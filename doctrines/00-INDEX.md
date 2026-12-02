# Golden Rules — the eight doctrines

**Binding on every project, every provider, every session.** Loaded via `~/.agents/AGENTS.md`, so Claude · Codex · Grok all carry them. Together they cover the whole arc: what we build, how we build it, how it looks, how we prove it, how we run it, how someone else takes it over, and how we use AI inside what we build.

| # | Doctrine | Governs | File |
|---|---|---|---|
| 1 | Product design and PRD | What gets built and why; PRD, PR-FAQ, scope, phasing | `1-product-and-prd.md` |
| 2 | Engineering design and coding standards | Data model, architecture, code; the decisions that are expensive to reverse | `2-engineering-and-code.md` |
| 3 | UI and UX design | Every human-facing surface | `3-ui-and-ux.md` |
| 4 | Testing and iteration | How we prove it works and keep proving it | `4-testing-and-iteration.md` |
| 5 | Deployment, scaling and maintenance | Getting it live and keeping it alive | `5-deploy-scale-maintain.md` |
| 6 | Documentation and handover | Someone who does not know the stack owns and runs it without you | `6-docs-and-handover.md` |
| 7 | AI usage design and prompt engineering | When to use a model, caching tiers, classification, prompts | `7-ai-usage-and-prompts.md` |
| 8 | Integrations | Connecting to systems we don't own, and their credentials | `8-integrations.md` |

**Companion reference:** `INTEGRATIONS-LOOKUP.md` — the single, evidence-based table of every service already integrated: URLs, vendor docs, capabilities in use, where the key lives, which project uses it and how, and a fresh-integration recipe per service. Consult it before integrating anything; add a row as part of integrating anything new.

## Compliance — touched-surface, not universal

"Everything compliant everywhere, always" is the version of this that fails: legacy projects are non-compliant the moment the doctrines exist, exception-writing outgrows shipping, and the whole set decays into background guilt that gets ignored. The model that actually holds:

1. **New work complies from the first commit**, against the doctrines it touches.
2. **Existing projects get a dated baseline** — per doctrine, one of `compliant` / `exception` / `unknown`, recorded once in the project.
3. **Any change must not worsen the baseline**, and must bring the surfaces it touches into compliance — or record a dated exception with a reason and an owner.
4. **Nine gates are mandatory always**, on every project regardless of age or baseline, because these are where the money and the damage are: secrets handling · destructive operations · database migrations · authorization · external writes · production deploys · money arithmetic · personal-data handling · what gets sent to an LLM provider.

Supporting rules of the road:

- Every rule carries a stable ID (`P1`, `E4`, `U2`, `T3`, `D5`, `H1`, `A9`, `I7`) cited in specs, PRs, and reviews. IDs are permanent; retired rules are marked retired, never renumbered or reused.
- Each rule states its **check**. A rule with no runnable or reviewable check is an intention, not a rule — and a document full of intentions teaches the reader to treat all of it as aspirational.
- **Proportionality is built in, not a loophole.** A trivial maintenance change does not need a PRD, a design pack, or an adoption kit; the gates above still apply. Where a doctrine's rule has a scope threshold, that threshold is part of the rule.
- Before claiming work is done: walk the checks for the doctrines it touched.
### How the rig enforces this

| Mechanism | What it does | When |
|---|---|---|
| `doctrine-check.sh --staged` | **The commit gate — this is what makes the doctrine load-bearing rather than advisory.** Wired into `~/.config/git/hooks/pre-commit` (global, step 2) and `engineering hub/.git/hooks/pre-commit` (that repo overrides `core.hooksPath`, so it needs its own copy). Greps **only the staged content** and blocks the commit on a finding. Structural rules (README, runbook, env contract, vendored `design/`, baseline) are deliberately skipped here — they describe pre-existing state, and a gate that fires on old debt gets bypassed by reflex, which would take the gitleaks secret scan down with it. | **Every commit**, on every repo |
| `doctrine-check.sh <repo>` | Greps one repo for the mechanically checkable rules — hardcoded credentials, float money columns, text-typed state columns, naive timestamps, unescaped `innerHTML`, missing env contract, missing README/runbook, outbound writes with no idempotency, scheduled work with no run-tracking, default-named design projects, missing vendored `design/`. Exits non-zero on a blocking finding. | On demand, and before claiming work done |
| `doctrine-baseline.sh <repo>` | Writes the project's dated `DOCTRINE.md` — per-doctrine baseline, the nine mandatory gates, and the declared-exceptions table. | Once per project |
| `doctrine-sweep.sh` | Runs the check across every project and writes a dated report to `engineering hub/wiki/claude/doctrine-reports/`. | **Sundays 18:00**, launchd `in.operator.doctrine-sweep` — before the weekly retro, so drift is on the table when the week is reviewed |

The check is a **floor, not the audit**. It catches what a grep can catch; the judgment rules — module depth, scan path, taxonomy quality, whether the walkthrough actually teaches — need a human walking the checks for the doctrines the work touched.

## What belongs here versus elsewhere

| Level | Home | Example |
|---|---|---|
| **Decisions** — silent when wrong, expensive to reverse | these eight documents | states stored as integers, money as integers, UTC storage |
| **Incidents** — operational, per-project, discovered by breaking something | `~/engineering hub/wiki/gotchas-index.md` (Linux: `~/work/engineering-hub/wiki/`) | nginx does not pick up new certs on reload |
| **Researched lore** — the corpus behind doctrine 2 | `~/engineering hub/wiki/software-design-lore.md` (Linux: `~/work/engineering-hub/wiki/`) | notebook-backed reasoning for the rules in `2-engineering-and-code.md` |

## Rules stated on the run

Rules Mohan states mid-session are written into the relevant doctrine **immediately**, dated in its changelog. Never leave a stated rule in a transcript.

## Related

- `~/.agents/AGENTS.md` — core operating instructions, loads this set
- `KnowledgeGarden/4.reference/design/2026-08-17-knowledge_garden-style/GOLDEN-RULES.md` — the full 17-rule design system that doctrine 3 points at
- `manuf-product-design` / `manufacture` / `manuf-qa` skills — the pipeline these doctrines govern
- `capture-lesson` skill — for incident-level lessons, which go to gotchas-index, not here

## 9 · EVIDENCE — conform first, build it in, prove it (`V*`)

`EVIDENCE-DOCTRINE.md` — **read §8, the Coda, before claiming anything is done.**

The order that matters: **build quality in, do not inspect it in** (§3 — the guide rail
that makes a defect impossible, and the micro loop that catches it at unit 1 rather than
unit 44). Then the three gates: **CONFORM** — pause and write what flawless looks like,
what it conforms to, and the checklist that makes it provable, *before starting*;
**BUILD** — one unit verified before the batch; **PROVE** — run the check written at
Gate 1.

Load-bearing few: **V1** name the claim type before making the claim — existence,
structure, conformance, behaviour, completeness, absence each have exactly one
admissible evidence form, and judgement has none · **V3** no work starts without its
check already written, because a check authored afterwards was shaped by the artifact ·
**V6** inquiry is the weakest evidence and never sufficient — a subagent's report is
inquiry · **V7** a visual claim is settled by rendering and diffing properties against
the design, never by reading the code that produced it · **V-A** before producing N of
anything, produce one and verify it · **V-C** an end-audit finding is a rail that was
missing.

The target state: **the first write is self-grading, and the external grade only
validates it.** If the grade surprises you, the write was not self-grading.

Forced by `~/.claude/hooks/evidence-gate.sh` on Stop. Applies to designing, coding,
auditing, QA, specs — everything.
