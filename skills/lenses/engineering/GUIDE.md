---
name: engineering
pillar: effectiveness
description: |
  Software engineering excellence — manage complexity, design data systems, ship fast & stable, pragmatic craft (Philosophy of SW Design, DDIA, Accelerate/DORA, Pragmatic Programmer). SKIP: product discovery (product); non-software ops (operations). Triggers: "/engineering", "software design", "complexity", "deep modules", "DDIA", "replication", "DORA metrics", "DRY", "technical debt", "architecture".

---

> **BOUND BY THE COMMUNICATION DOCTRINE — `~/.agents/communication-doctrine.md`. Read it before applying anything below.**
> **P** give this reader the answer first, then the depth · **C1** one idea, then a period · **C2** simple words when they are exact; do not decorate · **C3** literal first, parallel only if exact · **C4** pieces and order, do not build the picture · **C5** end on the last thing they need · **C6** write, then pass through the canons, then produce.
> The rules are stated ONCE, in the doctrine. This skill cites the IDs and must not restate them. Writing to the world only. Session replies stay caveman. Any rule below that cannot serve P is decoration — drop it for that case and say so.

# Engineering — complexity · data systems · delivery · craft

Manage complexity, design for scale, ship fast-and-stable. Answer from the spine; load a chapter for depth.

## Fast-reference frameworks (the spine)
- **Philosophy of Software Design (Ousterhout)**: complexity = the enemy (**dependencies + obscurity**). **Deep modules** (simple interface, powerful implementation) > shallow; **information hiding**; **pull complexity downward** (into the module, away from users); **define errors out of existence**; **design it twice**; comments capture the *why*; strategic > tactical programming.
- **DDIA (Kleppmann)**: build for **reliability · scalability · maintainability**. Data models & storage (LSM vs B-trees); **replication** (leader/multi-leader/leaderless); **partitioning/sharding**; **transactions & isolation levels**; the **trouble with distributed systems** (faults, clocks); **consistency & consensus** (linearizability, quorums); batch vs **stream processing**.
- **Accelerate (DORA)**: speed AND stability are not a tradeoff. The **4 key metrics**: deployment frequency · lead time for changes · MTTR · change-fail rate. Driven by CI/CD, trunk-based dev, loosely-coupled architecture, and a **Westrum generative culture**.
- **Pragmatic Programmer**: **DRY**; orthogonality; **tracer bullets**; fix **broken windows**; good-enough software; design by contract; decoupling; care about your craft; provide options, not excuses.

## Book-Grounded Reference Layer (on-demand)
- **A Philosophy of Software Design** (`a-philosophy-of-software-design/`, 21 ch) — key: [complexity](a-philosophy-of-software-design/chapters/ch02-the-nature-of-complexity.md) · [deep modules](a-philosophy-of-software-design/chapters/ch04-modules-should-be-deep.md) · [information hiding](a-philosophy-of-software-design/chapters/ch05-information-hiding-and-leakage.md) · [pull complexity down](a-philosophy-of-software-design/chapters/ch08-pull-complexity-downwards.md) · [define errors out of existence](a-philosophy-of-software-design/chapters/ch10-define-errors-out-of-existence.md) · [design it twice](a-philosophy-of-software-design/chapters/ch11-design-it-twice.md) · _(full 21 in dir)_ · [glossary](a-philosophy-of-software-design/glossary.md)·[patterns](a-philosophy-of-software-design/patterns.md)·[cheatsheet](a-philosophy-of-software-design/cheatsheet.md)
- **Designing Data-Intensive Applications** (`designing-data-intensive-applications/`, 12 ch) — [reliable/scalable/maintainable](designing-data-intensive-applications/chapters/ch01-reliable-scalable-maintainable-applications.md) · [data models](designing-data-intensive-applications/chapters/ch02-data-models-and-query-languages.md) · [storage](designing-data-intensive-applications/chapters/ch03-storage-and-retrieval.md) · [encoding](designing-data-intensive-applications/chapters/ch04-encoding-and-evolution.md) · [replication](designing-data-intensive-applications/chapters/ch05-replication.md) · [partitioning](designing-data-intensive-applications/chapters/ch06-partitioning.md) · [transactions](designing-data-intensive-applications/chapters/ch07-transactions.md) · [distributed trouble](designing-data-intensive-applications/chapters/ch08-trouble-with-distributed-systems.md) · [consistency & consensus](designing-data-intensive-applications/chapters/ch09-consistency-and-consensus.md) · [batch](designing-data-intensive-applications/chapters/ch10-batch-processing.md) · [stream](designing-data-intensive-applications/chapters/ch11-stream-processing.md) · [future](designing-data-intensive-applications/chapters/ch12-future-of-data-systems.md) · [glossary](designing-data-intensive-applications/glossary.md)·[patterns](designing-data-intensive-applications/patterns.md)·[cheatsheet](designing-data-intensive-applications/cheatsheet.md)
- **Accelerate** (`accelerate/`, 16 ch) — [the 4 metrics](accelerate/chapters/ch02-measuring-performance.md) · [culture](accelerate/chapters/ch03-measuring-and-changing-culture.md) · [technical practices](accelerate/chapters/ch04-technical-practices.md) · [architecture](accelerate/chapters/ch05-architecture.md) · [management practices](accelerate/chapters/ch07-management-practices-for-software.md) · _(full 16 in dir)_ · [glossary](accelerate/glossary.md)·[patterns](accelerate/patterns.md)·[cheatsheet](accelerate/cheatsheet.md)
- **The Pragmatic Programmer** (`the-pragmatic-programmer/`, 8 ch) — [philosophy](the-pragmatic-programmer/chapters/ch01-a-pragmatic-philosophy.md) · [approach (DRY/orthogonality)](the-pragmatic-programmer/chapters/ch02-a-pragmatic-approach.md) · [bend or break](the-pragmatic-programmer/chapters/ch05-bend-or-break.md) · [while coding](the-pragmatic-programmer/chapters/ch06-while-you-are-coding.md) · _(full 8 in dir)_ · [glossary](the-pragmatic-programmer/glossary.md)·[patterns](the-pragmatic-programmer/patterns.md)·[cheatsheet](the-pragmatic-programmer/cheatsheet.md)

## Maps to Mohan's doctrine
- **Complexity = dependencies + obscurity** = restructure-over-patch + DRY (efficiency pillar); **deep modules** = the right substrate.
- **DORA 4 metrics** = data-fluency (measure) + deploy-vgate (stability); **Westrum generative** = Culture Code safety.
- **Design it twice / tracer bullets** = decision-making (multitrack) + rigor (V-gate before commit).

> Built via `/book-distill` 2026-06-07 (Codex synthesis).
