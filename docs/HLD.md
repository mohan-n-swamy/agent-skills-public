# High-Level Design (HLD) — Agent Skills & Engineering Doctrines Library

A cross-provider library of 31 production `SKILL.md` workflows and 9 engineering/product doctrines for Claude Code, OpenAI Codex, Cursor, Grok, and Antigravity — covering product-walk discovery, zero-decision manufacturing specs, 5-step process cutting, multi-advisor councils, plain-English writing canons, and zero-leak open-source publishing.

## 1. System Topology

```mermaid
flowchart LR
    Boot["Session Boot"] -->|"reads YAML frontmatter (~12% tokens)"| Index["31 Skill Triggers"]
    Prompt["User Task"] --> Index
    Index -->|"matches trigger"| Skill["Selected SKILL.md + references/"]
    Skill -->|"executes"| Gates["Bundled scripts/ (skill-lint, anti-slop, leak-gate)"]
    Doctrines["doctrines/ (9 Golden Rules)"] --> Skill
```

## 2. Architectural Decisions and Rejected Alternatives

| Decision | Why It Holds | Rejected Alternative |
|---|---|---|
| Progressive disclosure per skill folder | Keeps session startup lean while giving triggered workflows full checklists and reference guides. | Single 2,000-line global CLAUDE.md |
| Shared `~/.agents/skills` canonical tree with harness symlinks | One edit updates Claude Code, Codex, Grok, and Antigravity simultaneously without drift. | Separate per-provider copies |
| Working syntheses only inside `lenses/` | Transfers actionable book rules cleanly while respecting authors' copyright on chapter text. | Republishing raw book chapter notes |

## 3. Data Flow and Failure Boundaries

1. **Configuration Boundary:** Startup validates `.env` variables and declarative config schemas before accepting traffic or running scheduled jobs.
2. **Adapter Boundary:** External services (databases, chat channels, HRMS, warehouses, or LLM providers) sit behind explicit adapter modules so failures stay isolated and testable with local mocks.
3. **Observability and Audit:** State transitions and job executions emit structured logs and deterministic status records rather than mutating state silently.

## 4. Scaling Notes

- **1x to 10x load:** Single-node Docker Compose or process supervisor handles standard team workloads with indexed database queries and bounded worker concurrency.
- **First bottleneck at 10x+:** High-frequency webhook or batch ingestion queues; mitigate by separating the stateless HTTP receiver from background worker processes sharing Redis or PostgreSQL locks.
