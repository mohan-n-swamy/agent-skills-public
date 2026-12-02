# SHAPE — AI-Native Product Building Process

> Replaces the linear BRD > PRD > Engineering Solution > Execution > QA > UAT > Release cycle (long feedback loops). AI-native: shorter cycle time, better communication, more impact per pass. **Mandatory for Tools & Systems.**

## The five stages

| Stage | Core questions | Artefact | Actors |
|---|---|---|---|
| **S — Specify Impact** | What should change? What metric should move? What should the user feel or do differently? | Impact Document with metrics (objective & subjective) | Builder + Orchestrator |
| **H — Highlight Problem** | What evidence exists that this is a real problem? Who experiences it and when? | Problem Definition with baseline data | Builder + User |
| **A — Articulate Solution** | What is the simplest intervention that creates the impact? What are we intentionally NOT building? | Solution brief: solution in plain English, minimum user experience, data sources, AI capability used, what it does NOT do. Versionize if large. | Builder + Orchestrator + Engineering |
| **P — Prototype & Prove** | Does the solution actually work for users? Do they understand or use it as intended? | Working prototype + documented learnings: what worked, what surprised, whether impact hypothesis still holds. Build AI artifacts. | Builder + Orchestrator |
| **E — Execute, Evaluate & Embed** | Did it create the intended impact? Will the solution last operationally? | Working prototype + updated PRD with proven metric movement | Builder + Orchestrator + Engineering |

## Rules

- SHAPE is **mandatory for Tools & Systems**. At the **A stage**, decide Tool vs System — subsequent engineering involvement depends on the type. A tool can evolve into a system when use cases and/or scale are added.
- **Builder**: anyone who wants a problem solved (ops manager, PM, VP).
- **Orchestrator**: SME bridging problem ↔ engineering solution ↔ existing systems/constraints. PMs and EMs are orchestrators.
- **Most important: no engineering handover without a working prototype.**

## Mapping onto the manuf-product-design pack

| SHAPE | Pack artifact | Gate |
|---|---|---|
| S | `prd.md` §Impact (metrics, objective + subjective) | user LOCK gate #1 |
| H | `prd.md` §Problem (evidence + baseline data) | user LOCK gate #1 |
| A | `prd.md` §Solution + non-goals + **Tool-vs-System decision** · `pr-faq.md` | user LOCK gate #1 |
| P | auteur mocks in `design/` + documented learnings in `ui-flow.md` | user LOCK gate #2 — no design-half handover without it |
| E | pack → `/manufacture assemble` → `verification.md` metric-movement checks traced back to §Impact | assemble gates + ship gate |
