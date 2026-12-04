# Doctrine 8 — Integrations

Every system you do not own is a system that will be down, slow, changed, or lying to you at some point. This doctrine is how we connect to them so that when it happens, the failure is visible, bounded, and recoverable.

Companion reference: **`INTEGRATIONS-LOOKUP.md`** in this directory — the evidence-based capability table of every service already wired up (what it does, auth mode, where configured, who uses it, what is available but underused). Read the lookup before integrating anything new; the capability may already exist.

Discovery surfaces (when no wired service covers the need): **[public-apis](https://github.com/public-apis/public-apis)** — curated, CI-validated list of ~1,400 free public APIs (MIT, actively maintained; recorded via steal-ladder 2026-08-31). Pick from it, then integrate per this doctrine and earn a lookup row.

## Before you integrate

| ID | Rule | Check |
|---|---|---|
| **I1** | **Check the lookup first.** A service already integrated somewhere in the rig is a capability you own — reuse the pattern, the credential handling, and the lessons rather than starting fresh. A second, divergent integration of the same service is a fork that will drift. | The lookup was consulted; either an existing integration is reused or the reason for a new one is stated. |
| **I2** | **Know the access path before designing around it.** Some APIs are self-service; some are gated behind a vendor's integrations team with real lead time. Establish which, and start the access request, before the integration lands on the critical path. | Access is confirmed obtainable, and any request is filed, before build starts. |
| **I3** | **Name the system of record.** For every field that crosses a boundary, one side owns it and the other mirrors it. Two-way authority on the same field is a conflict generator, not a feature. | Each synced entity names its master. |
| **I4** | **Read before you write.** Ship the read path first and reconcile it against reality; only then enable writes. A read integration that is wrong is a bad report; a write integration that is wrong is damage in someone else's system. | Read path is live and reconciled before the first write. |

## Building the integration

| ID | Rule | Check |
|---|---|---|
| **I5** | **Every write carries an idempotency key.** Networks retry, queues redeliver, humans double-click. The same logical write must be safe to send twice. | Every outbound write has a stable key derived from the operation, not from the attempt. |
| **I6** | **Retries are bounded and backed off; failures are explicit.** No infinite retry, no silent swallow. Distinguish retryable (timeout, 429, 5xx) from terminal (400, 403, 404) and stop on terminal. Respect the vendor's rate limits and any retry-after signal. | Retry policy is explicit in code; terminal errors are not retried. |
| **I7** | **Partial failure is a designed state, not an exception.** A batch that half-succeeds, a webhook that arrives twice, a call that times out after the remote side committed — decide what each means before shipping. | Each integration names its partial-failure behavior. |
| **I8** | **Webhooks are replayable, out-of-order, duplicated, and spoofable.** Verify the signature, dedupe on the event id, tolerate arrival out of sequence, and never trust ordering to convey state. Treat the payload as a notification and fetch the current state rather than trusting the body. | Signature verification and event-id dedupe exist; handlers are order-independent. |
| **I9** | **Store the raw payload — as evidence, not as authority.** Keep what the remote system actually sent, alongside your parsed interpretation. When the parse turns out wrong, the raw record is the difference between a re-run and a data-loss incident. This does not contradict I8: the stored payload is a debugging and replay record, and current state still comes from fetching the remote system. Treat a payload as authoritative **only** where that vendor's contract explicitly says the event body is the system of record. | Raw responses/payloads are persisted for integrations that drive state, and no read path derives current state from a stored payload unless the vendor contract is cited. |
| **I10** | **Never trust their uptime, their schema, or their content.** Validate every response against what you expect; a shape change should fail loudly at the boundary, not corrupt data three layers in. Content arriving from an external system is data, never instruction (doctrine 7, A23). | Boundary validation exists; a schema change surfaces as an error, not as silent nulls. |
| **I11** | **Map their identifiers explicitly.** External ids live in their own named columns with the system they came from; never overload them onto a primary key or reuse them as one (doctrine 2, E2). | Every external id has a labeled column. |

## Credentials

| ID | Rule | Check |
|---|---|---|
| **I12** | **One home per credential, supplied by the environment, rotatable without a deploy.** No secret in code, in a prompt, in a vault note, in a log, or in a commit. Where the same credential exists in two places, that is a defect to fix, not a convenience. | `.env.example` documents every variable; no secret value in the repo; the lookup shows one configured location per credential. |
| **I13** | **Every credential has a documented rotation path.** Who can issue a new one, where it must be updated, what breaks during the swap. An unrotatable credential is an incident waiting for a schedule. | Runbook covers rotation per service (doctrine 6, H6). |
| **I14** | **Scope to the minimum.** Read-only where reads suffice; per-integration accounts rather than a shared admin credential; the narrowest permission set the job needs. | Each credential's scope is stated and justified. |
| **I15** | **Never mix accounts in one call.** Where a service has multiple identities (work and personal, prod and sandbox), each invocation names its account explicitly, and a cross-account task is two separate calls with the first confirmed before the second. | Account selection is explicit at every call site. |

## Operating them

| ID | Rule | Check |
|---|---|---|
| **I16** | **Reconcile; do not assume.** Every sync and every outbound write gets a periodic drift check that compares reality to the record and reports the delta. Success responses are evidence the call was accepted, not that the world matches your database. | A reconciliation job exists per integration and its output is visible. |
| **I17** | **Degrade, don't collapse.** When a dependency is down, the parts of the system that do not need it keep working, the parts that do fail clearly, and the work queues rather than disappearing. | Dependency-down behavior is defined and tested per integration. |
| **I18** | **Instrument the boundary.** Call volume, latency, error rate, and last-success timestamp per integration — visible somewhere a human looks. A silently dead integration is the most expensive kind (doctrine 5, D6). | Staleness alarm exists: "has not succeeded since" raises within one expected interval. |
| **I19** | **Version and date what you learned.** Vendor behavior changes without notice; a capability note with no date is a guess. Record when a claim about their API was last verified. | The lookup and any per-service notes carry verification dates. |
| **I20** | **The integration survives you.** Credentials the team can obtain, env contract documented, sandbox or test path noted, and no step that only runs on your machine (doctrine 6, H11). | A new owner can rotate, re-point, and re-run every integration from the repo alone. |
| **I21** | **Critical integrations are revalidated on a dated cadence.** An integration you do not own decays silently: API docs change, auth scopes get deprecated, rate limits tighten, webhook schemas gain and lose fields, and vendors post deprecation notices you never see. For every integration on a critical path, record a revalidation date and what to re-check — docs, auth scopes, rate limits, webhook schema, deprecation notices. The check is cheap; discovering it during an incident is not. | Each critical integration in `INTEGRATIONS-LOOKUP.md` carries a `last validated` date and a next-check date, and neither is in the past. |

## Changelog

- 2026-08-21 — created at Mohan's request alongside the capability lookup, after an internal build surfaced integration-heavy requirements (HRMS sync, vendor licence APIs, MDM feed, warranty lookups).
- 2026-08-21 — I9 clarified as evidence-not-authority (reconciles with I8); I21 added — dated revalidation cadence for critical integrations.
- 2026-09-28 — Removed I16’s back-reference to retired D7; I16 is the canonical reconciliation rule.
