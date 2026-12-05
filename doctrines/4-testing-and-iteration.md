# Doctrine 4 — Testing and iteration

How we prove it works, keep proving it, and improve it without breaking what already worked.

| ID | Rule | Check |
|---|---|---|
| **T1** | **Done means verified end to end, in the real system.** Run the affected flow and observe it. Compiling, passing unit tests, or a green build is not done. Probe the running system, not the source on disk. | A tool result in this session shows the flow working. |
| **T2** | **Evidence in the transcript, or the claim is not made.** "Works / deployed / verified / exists in the data" requires output from a command run now. Absent that, say "not verified" and go verify. | Every completion claim traces to a command output. |
| **T3** | **Report failures verbatim.** Never soften, summarise away, or omit a red result. A skipped step is stated as skipped. | Failure output is quoted, not paraphrased. |
| **T4** | **Test what is expensive to get wrong, not what is easy to test.** In a system with state machines, permissions, money, dates and reclaim logic, those five are where tests earn their keep: legal and illegal state transitions, the permission matrix per role, money arithmetic and rounding, timezone and fiscal-boundary edges, and any automated grant or revoke. Coverage of trivial getters is theatre. | Each of those areas has tests; a wrong transition and a wrong-role access both fail. |
| **T5** | **Every fix starts with a failing test or a reproduction.** Reproduce first, then fix, then keep the reproduction as a regression test. A fix with no reproduction is a guess. | The regression exists in the suite. |
| **T6** | **A failure mode with no detection is a future incident.** Every named risk gets a guard: a test, a lint, an alert, or a scheduled check. Naming a risk without a detector does not count as mitigation. | Risk register rows each name their detector. |
| **T7** | **Two failures of the same approach means the approach is wrong.** Stop, state the hypothesis of the real cause, and restructure. A cosmetic variant of a failed fix is the same fix. Three patches on one surface means the structure is wrong. | No third attempt on the same line of attack. |
| **T8** | **Adversarial review at the right gate, once.** Design gets stress-tested at plan approval; code gets an independent reviewer before merge. Not adversarial everywhere, not adversarial nowhere. | Review artefact exists at each gate. |
| **T9** | **Checkpoint before risky work, not after.** Commit before a migration, a mass edit, or a live flip, so rollback is one command. | Clean commit precedes the risky change. |
| **T10** | **Iterate against the metric the PRD named.** Each iteration states which PRD metric it moves and measures it after. Iteration without a metric is redecoration. | Iteration notes cite a PRD metric and its before/after. |
| **T11** | **Retired → H1** ([6-docs-and-handover.md](6-docs-and-handover.md)). | — |

## Changelog

- 2026-08-21 — created. T11 added from Mohan's rule that everything lives in one place.
- 2026-09-28 — Retired T11; superseded by H1. H1 review names test results and verification recipes; T11 citations resolve to H1.
