# Doctrine 1 — Product design and PRD

What gets built, for whom, and why. Nothing downstream may exist that the PRD does not imply.

| ID | Rule | Check |
|---|---|---|
| **P1** | **Name the user and the job before anything else.** Who is this for, what job are they hiring it for, what is their flow. A feature with no named persona and no named job does not get designed. | PRD § Users names each role with its jobs-to-be-done. |
| **P2** | **Work backwards — for new product bets.** A new product or a materially new capability gets a PRD then a PR-FAQ before architecture. The announcement and the hard FAQ are written as if it already shipped; if the announcement is not worth writing, the thing is not worth building. **A maintenance change does not need a PRD** — it needs a stated issue, the expected behaviour, and how it was verified. Which of the two a piece of work is, is a judgment made and written down before starting, not after. | New bets: `prd.md` and `pr-faq.md` exist and predate `architecture.md` in git history. Maintenance: the change names its issue, expected behaviour, and verification. |
| **P3** | **State the impact in measurable terms, and the subjective change too.** What moves (numbers, with baselines) and what should feel different for each persona. Unknown baselines are written as "unknown — to be baselined in Phase 1", never invented. | PRD § Impact has objective metrics with baselines or explicit unknowns. |
| **P4** | **Evidence, not assertion, for the problem.** The problem section cites the actual current state, examined this session, not remembered. Prove a claimed gap is real by pointing at the surface. | PRD § Problem cites a file, an audit, a query result, or a dated source. |
| **P5** | **Non-goals are as sharp as goals.** What this is explicitly not, so scope creep has a documented wall to hit. | PRD § Non-goals is populated and specific. |
| **P6** | **Depth before breadth.** Ship the whole end-to-end product for a narrow scope, then stabilise, then add slivers. A broad shallow surface that does nothing end to end is the failure mode. | PRD § Phasing names Phase 1 scope, stabilise exit criteria, and later slivers. |
| **P7** | **Stabilise is a phase with exit criteria, not a pause.** Define what "stable" means numerically before starting the next phase. | Exit criteria are listed and measurable. |
| **P8** | **The user locks the product.** PRD and PR-FAQ are not locked by the author. Surface your own weakest points first, take at least one critique round, then stamp only on explicit approval. | `Locked: YYYY-MM-DD by <user>` present, and it was the user who said it. |
| **P9** | **Open questions stay open.** Anything genuinely undecided is listed as an open question, never resolved by invention. | PRD § Open questions exists and nothing in the doc silently answers one. |
| **P11** | **Adoption ships with the product, so it is scoped in the PRD.** Three artifacts are part of the deliverable, not a follow-up: an in-product walkthrough, a video walkthrough, and a one-page flyer explaining what it is and what it lets us do (doctrine 6, H13–H15; doctrine 3, U11). Scope them in the PRD with the feature, or they will be dropped at the first schedule squeeze and the product will land unadopted. | PRD § Full functionality lists all three, per audience. |
| **P10** | **One decision, one home.** Every scoping, phasing, or product decision made in conversation is written into the PRD the same day. Decisions that live only in a transcript do not exist. | Decisions taken this session appear in the PRD. |

## Pipeline this doctrine governs

`manuf-product-design` Phase 0: PRD + PR-FAQ → user lock → taste brief → design packs → user lock → vendored design. See doctrine 3 for the design half.

## Changelog

- 2026-08-21 — created; P6/P7 added from an asset-tracking product's scoping decision (whole product for laptops + software, then stabilise, then slivers).
- 2026-08-21 — P2 scoped to new product bets after the Codex adversarial review; maintenance changes need issue + expected behaviour + verification, not a PRD.
