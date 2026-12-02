# Elements of Style — the named authority for GR6

**Why this file exists.** GR6 says authority comes from convention, not novelty. *The Elements of Style* (Strunk & White) is the canonical statement of those conventions in English. Naming it turns GR6 from a preference into a citable standard.

**How to read it.** Punctuation is first and fullest, because punctuation is where convention actually bites — it is the machinery the reader already owns, and every deviation makes them build something new (GR6). Composition and style follow, each mapped to the golden rule it serves.

**What is mechanised.** The checkable rules are enforced by `~/.agents/skills/auteur/scripts/anti-slop-lint.sh --prose` (rules prefixed `strunk-`). The judgment rules cannot be regexed and live here as a checklist.

---

## I. Punctuation — the conventions, in full

### 1. Form the possessive singular of nouns by adding `'s`

Whatever the final consonant. *Charles's friend. Burns's poems. the witch's malice.*

Exceptions Strunk allows: ancient proper names ending in `-es`/`-is` (*Jesus'*, *Moses'*), and forms like *for conscience' sake*. Pronominal possessives take no apostrophe: **its**, hers, theirs, yours, ours, whose. *It's* is always "it is" or "it has".

### 2. In a series of three or more terms with a single conjunction, use a comma after each term except the last

*red, white, and blue* · *gold, silver, or copper*

This is the serial (Oxford) comma. It is the house standard. In business names, follow the company's own form (*Brown, Shipley and Company*).

### 3. Enclose parenthetic expressions between commas

*The best way to see a country, unless you are pressed for time, is to travel on foot.*

The commas come in **pairs**. One without the other is the commonest punctuation error there is:
- Wrong: *My brother you will be pleased to hear, is now in perfect health.*
- Right: *My brother, you will be pleased to hear, is now in perfect health.*

Sub-rules that follow from this:
- **Dates and addresses** are parenthetic: *February to July, 1992* · *Wilmington, Delaware, is the place.* (The comma after *Delaware* is required.)
- **Non-restrictive clauses** are parenthetic and take commas. **Restrictive clauses take none** — this is a meaning distinction, not a style choice:
  - *People who live in glass houses should not throw stones.* (restrictive — no commas; only those people)
  - *My cousin Bob, who lives in Boston, is a doctor.* (non-restrictive — commas; the clause could be dropped)
- **Abbreviations** after names take commas both sides: *Rachel Simonds, Esq.* · *Letitia Baldrige, the arbiter of protocol, wrote…*
- **`etc.`, `i.e.`, `e.g.`** and similar are parenthetic and take commas.
- If the interruption is slight, the commas may be omitted — but be consistent within a piece.

### 4. Place a comma before a conjunction introducing an independent clause

*The early records of the city have disappeared, and the story of its first years can no longer be reconstructed.*

Two-part rule with a common exception: when the clauses are short and closely related, the comma may go — *Man proposes, God disposes.* Note also that a comma is **not** used when the conjunction joins two verbs of one subject: *He has had several years' experience and is thoroughly competent.*

### 5. Do not join independent clauses with a comma

The **comma splice**, and it is an error, not a variation.

- Wrong: *Mary Shelley's works are entertaining, they are full of engaging ideas.*
- Right (semicolon): *Mary Shelley's works are entertaining; they are full of engaging ideas.*
- Right (period): *Mary Shelley's works are entertaining. They are full of engaging ideas.*
- Right (conjunction): *Mary Shelley's works are entertaining, for they are full of engaging ideas.*

This holds even when the second clause opens with an adverb — **accordingly, besides, then, therefore, thus, however, nevertheless**. Those are not conjunctions: *It is nearly half past five; we cannot reach town before dark.*

The one exception Strunk grants: a comma is permissible when the clauses are very short and alike in form — *Man proposes, God disposes.*

**Not mechanised, and here is why.** A splice requires the clause *before* the comma to be independent, and regex cannot tell that from a subordinate clause — *If you want the rubric, it is in the appendix* is correct English and trips every naive pattern. This one is checked by reading. Test: cover everything before the comma. If what remains is a complete sentence, and what you covered was also a complete sentence, you have a splice.

### 6. Do not break sentences in two

Do not use a period where a comma belongs. The **sentence fragment** is the failure GR6 names as social-media-ese when it is used as a rhythm device.

- Wrong: *I met them on a Cunard liner many years ago. Coming home from Liverpool to New York.*
- Right: *I met them on a Cunard liner many years ago, coming home from Liverpool to New York.*

Strunk's own caveat, and it is the honest one: an occasional emphatic fragment is legitimate — *Again and again he called out. No reply.* The rule stands against the **habit**, not the single deliberate use. Under GR5, a fragment reached for because it sounds punchy is showmanship; a fragment that is genuinely the clearest form is fine.

### 7. Use a colon after an independent clause to introduce a list, an appositive, or an amplification

The colon's distinctive job: it tells the reader that **what follows proves, explains, or lists** what came before.

*Your dedicated whittler requires three props: a knife, a piece of wood, and a bench.*
*Understanding is that penetrating quality of knowledge that grows from theory, practice, conviction, assertion, error, and humiliation.*

The clause **before** the colon must be able to stand alone. A colon after a fragment is wrong:
- Wrong: *Your dedicated whittler requires: a knife, a piece of wood, and a bench.*

A colon may also introduce a quotation, and it follows the salutation of a formal letter.

### 8. Use a dash to set off an abrupt break, or an interruption, and to announce a long appositive or summary

**The governing sentence, and the whole of the rule:** *"Use a dash only when a more common mark of punctuation seems inadequate."*

The dash is a mark of separation **stronger than a comma, less formal than a colon, and more relaxed than parentheses**. That is its entire niche.

*His first thought on getting out of bed — if he had any thought at all — was to get back in again.*

**The failure is frequency, not existence.** A single well-placed dash is correct English and GR6 protects it. A page of dashes is a writer who would not choose between a comma, a colon, and parentheses, and has handed that work to the reader (GR2). Strunk also warns that a sentence carrying **two dashes on unrelated business** is confused.

*Enforcement:* `anti-slop-lint.sh` reports `emdash-density` (more than 31 em/en dashes per 1,000 words) and `emdash-crowded` (three or more in one sentence), only for files of at least 200 words. Both INFO nudges, never blocking — the decision is per sentence and belongs to the writer.

### 9. The number of the subject determines the number of the verb

Words that intervene do not change it: *The bittersweet flavor of youth — its trials, its joys, its adventures — is not soon forgotten.* (subject is *flavor*, verb is *is*)

*None* takes a singular verb when it means "no one". *Either, each, everyone, everybody, neither, nobody, someone* take singular verbs. A compound subject with *and* takes a plural; with *or*/*nor*, the verb agrees with the nearer subject.

### 10. Use the proper case of pronoun

*Will Jane or he be hired?* (subject) · *Give this work to whoever looks idle.* (subject of *looks*, so *whoever*, not *whomever*)

A pronoun in a comparison after *than* takes the case it would have if the clause were completed: *He is taller than I [am].*

A gerund takes the possessive: *Do you mind my asking a question?* — not *me asking*.

### 11. A participial phrase at the beginning of a sentence must refer to the grammatical subject

The **dangling modifier**, and it is the error that makes a sentence briefly absurd.

- Wrong: *Walking slowly down the road, he saw a woman accompanied by two children.* (who is walking?)
- Wrong: *Being in a dilapidated condition, I was able to buy the house very cheap.*
- Right: *Being in a dilapidated condition, the house was very cheap.*

The same holds for any introductory phrase that implies an actor: *On arriving in Chicago, his friends met him at the station* → *his friends* did not arrive.

---

## II. Principles of composition — mapped to the golden rules

| Strunk | Rule | Serves |
|---|---|---|
| 12 | Choose a suitable design and hold to it | GR1 — the design follows the reader's need |
| 13 | Make the paragraph the unit of composition | GR2 · GR6 |
| 14 | Use the active voice | GR2 — but GR0 overrides where passive lands easier |
| 15 | Put statements in positive form | GR2 — say what is, not what is not |
| 16 | Use definite, specific, concrete language | **GR3** — this is exactness |
| 17 | Omit needless words | **GR2** — cut out of kindness, and only that far |
| 18 | Avoid a succession of loose sentences | **GR4** — this is the anti-boredom rule |
| 19 | Express coordinate ideas in similar form | GR2 — parallel construction; but see GR5 on parallelism reached for as display |
| 20 | Keep related words together | GR2 — the reader should not have to reassemble |
| 21 | In summaries, keep to one tense | GR6 |
| 22 | Place the emphatic words at the end | GR4 — **bounded by GR5**: emphasis that informs, never a punchline |

**Rule 17 in full, because it is the one that carries GR2:** "Vigorous writing is concise. A sentence should contain no unnecessary words, a paragraph no unnecessary sentences, for the same reason that a drawing should have no unnecessary lines and a machine no unnecessary parts. This requires not that the writer make all sentences short, or avoid all detail and treat subjects only in outline, but that **every word tell**."

The last clause is the one people drop. Strunk's rule is *every word tell*, not *use fewer words* — which is exactly GR2's "the budget is ideas per sentence, not words".

---

## III. An approach to style — the 21 reminders, mapped

| Strunk | Reminder | Serves |
|---|---|---|
| 1 | Place yourself in the background | **GR0** — this is the apex rule, stated in 1959 |
| 2 | Write in a way that comes naturally | GR5 — no affect |
| 3 | Work from a suitable design | GR1 |
| 4 | Write with nouns and verbs | GR3 |
| 5 | Revise and rewrite | — the craft that makes GR0 possible |
| 6 | Do not overwrite | **GR5** |
| 7 | Do not overstate | **GR5** |
| 8 | Avoid the use of qualifiers | GR3 — *"rather, very, little, pretty — these are the leeches that infest the pond of prose, sucking the blood of words"* |
| 9 | Do not affect a breezy manner | **GR6** — this is the social-media-ese ban, written before social media |
| 10 | Use orthodox spelling | GR6 |
| 11 | Do not explain too much | GR4 — the explainer sentence |
| 12 | Do not construct awkward adverbs | GR6 |
| 13 | Make sure the reader knows who is speaking | GR2 |
| 14 | Avoid fancy words | **GR5** — but read with GR3: the exact word is not a fancy word |
| 15 | Do not use dialect unless your ear is good | GR6 |
| 16 | Be clear | **GR2** |
| 17 | Do not inject opinion | GR0 |
| 18 | Use figures of speech sparingly | GR5 |
| 19 | Do not take shortcuts at the cost of clarity | GR2 |
| 20 | Avoid foreign languages | GR6 |
| 21 | **Prefer the standard to the offbeat** | **GR6** — the rule, exactly |

**Reminder 1, in full, because it is GR0:** "Write in a way that draws the reader's attention to the sense and substance of the writing, rather than to the mood and temper of the author. To achieve style, begin by affecting none — that is, **place yourself in the background**."

---

## The reconciliation you will need

**Strunk 14 (active voice) vs GR0.** Strunk's rules are proxies too. If the passive lands easier for this reader, the passive wins — the doctrine's root rule ("a rule can be followed correctly and still be wrong") governs Elements of Style as it governs everything else.

**Strunk 8 (avoid qualifiers) vs GR3 (be exact).** A qualifier that is *measured* is exactness — "roughly 40%" is precise about its own imprecision. A qualifier that is *hedging* is the leech. The test is the same GR3 test: does it buy precision, or does it buy cover?

**Strunk 22 (emphatic words last) vs GR5 (no mic-drop).** Placing the emphatic word at the end of a sentence is structure and it aids absorption. Building a *closing line* to land is performance. The first is Strunk; the second is banned.

---

## Related

- `~/.agents/communication-doctrine.md` — GR0–GR6, the rules this file serves
- [`mechanics.md`](mechanics.md) — the working cut list
- `~/.agents/skills/auteur/scripts/anti-slop-lint.sh` — the `strunk-*` rules, mechanised
