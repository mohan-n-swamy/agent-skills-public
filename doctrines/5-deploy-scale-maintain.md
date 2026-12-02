# Doctrine 5 — Deployment, scaling and maintenance

Getting it live, keeping it alive, and knowing when it is not.

## Deploy

| ID | Rule | Check |
|---|---|---|
| **D1** | **Deployed means the served artefact matches the intended one, proven from inside the running system.** Read the commit from the running container or a health endpoint, not from git on disk. A cached build can false-green a deploy. | `served commit == intended <sha>`, read from the running system. |
| **D2** | **One canonical deploy path per surface.** A wrapper script, used every time, by everyone. Ad-hoc deploys are how environments drift apart. | Deploy ran through the repo's `ops/` wrapper. |
| **D3** | **Migrations are additive; expand, migrate, contract, in separate deploys.** Never rename or drop a column the running app still reads. Lookup tables are seeded by migration. Every migration is reversible or declares why not. | Migration plan shows separate expand and contract steps. |
| **D4** | **Configuration comes from the environment and is rotatable without a code change.** No credentials, hostnames, or machine-specific paths in code. Anything an admin should change lives in a table with an admin surface (doctrine 2, E14). | `.env.example` is complete and current; no secrets in the repo. |
| **D5** | **Rollback is decided before the flip, not during the incident.** Know the previous good artefact and the command that restores it. | Rollback step named in the execution plan. |

## Run

| ID | Rule | Check |
|---|---|---|
| **D6** | **A job that dies silently is worse than no job.** Every scheduled job reports success and failure somewhere a human sees, with a staleness alarm for "has not run". At-least-once semantics, no overlapping runs, poison records quarantined rather than blocking the queue. | Job health is visible; a stopped job raises an alert within one interval. |
| **D7** | **Retired → I16** ([8-integrations.md](8-integrations.md)). | — |
| **D8** | **Measure the thing that would embarrass you.** State the performance budget for anything latency-visible before building it, then check it after. | Budget stated in the spec; measured number recorded. |
| **D9** | **Backups are only real once a restore has been tested.** An untested backup is a belief. | A restore has been performed and dated. |
| **D10** | **Destructive operations state their blast radius and wait for an explicit yes.** Mass deletes, force pushes, schema drops, production flips. Silence is not consent. Checkpoint first. | Confirmation recorded before the operation. |
| **D11** | **Data on personal or interim infrastructure is a declared decision with a raised bar and a stated exit.** Who owns it, what it holds, what protects it, and when it moves. | Declared in the PRD constraints with an exit plan. |

## Scale

| ID | Rule | Check |
|---|---|---|
| **D12** | **Design for the next order of magnitude, build for today.** Know which query, table, or job breaks first at 10x and write it down. Do not build the machinery until it is needed, but never be surprised by it. | Scaling note names the first thing that breaks and at what volume. |
| **D14** | **No production data migration without a verified restorable backup.** Take or confirm a recent backup immediately before, record its id and timestamp in the migration record, and where data loss is possible, rehearse the migration and its rollback against a copy first. "There is a nightly backup" is not the check — a backup whose restorability you have not confirmed for *this* migration is a belief (D9). | Migration record names the backup id and time; risky migrations were rehearsed on a copy. |
| **D15** | **Single-VPS deployments declare their resource budget before go-live.** One box means one service can starve every other: disk, memory, CPU, and connection limits are stated per service, logs rotate, every process runs under a supervisor with a restart policy, and thresholds alert before exhaustion rather than after. The classic outage here is a log file filling the disk and taking down everything co-located. | Budgets and rotation configured; a disk/memory threshold alerts before saturation. |
| **D16** | **Scheduled jobs are locked, idempotent, and have somewhere for poison to go.** A durable lock so a slow run and its successor cannot overlap; idempotent work units so a retry is safe; a per-record retry count; and a dead-letter or quarantine table with replay tooling so one bad record cannot wedge the queue. Reprocessing must be a command someone can run, not an archaeology project. | Lock, retry count, and dead-letter table exist per job; replay is a documented command. |
| **D13** | **Growing tables get pagination and indexes from day one.** Append-only logs and event tables are the ones that grow; unbounded scans in a report are a time bomb. | No unbounded fetch on a growing table. |

## Changelog

- 2026-08-21 — created. D11 added from the ITAM decision to run on personal infrastructure with a planned handover.
- 2026-09-28 — Retired D7; superseded by I16.
