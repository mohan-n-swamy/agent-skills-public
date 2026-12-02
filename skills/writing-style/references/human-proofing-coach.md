---
name: human-proofing
pillar: truth
description: "Always-on skill that detects AI-sounding patterns in any writing output. Triggers on all writing tasks — newsletters, documents, messages, presentations, feedback. Runs silently alongside other skills. When AI patterns are detected, pauses output and coaches Mohan to add human texture before polishing further. Does not draft — asks questions. PAIRS WITH (co-fire, not exclusive): bluf (opens-with-the-answer) · writing-style (voice/mechanics). human-proofing owns AI-pattern detection only."
---

> **BOUND BY THE COMMUNICATION DOCTRINE — `~/.agents/communication-doctrine.md`. Read it before applying anything below.**
> **P** give this reader the answer first, then the depth · **C1** one idea, then a period · **C2** simple words when they are exact; do not decorate · **C3** literal first, parallel only if exact · **C4** pieces and order, do not build the picture · **C5** end on the last thing they need · **C6** write, then pass through the canons, then produce.
> The rules are stated ONCE, in the doctrine. This skill cites the IDs and must not restate them. Writing to the world only. Session replies stay caveman. Any rule below that cannot serve P is decoration — drop it for that case and say so.

# Human-Proofing (Always On)

This skill runs on every writing task. It does not replace writing-style or any content skill. It adds a detection and coaching layer on top.

## When to Fire

Any time Claude is about to deliver, polish, or coach on written output. This includes newsletters, documents, emails, Slack messages, presentations, LinkedIn posts, decision docs, and feedback drafts.

## What This Skill Does

Scans for patterns that signal AI-generated or AI-polished writing. When detected, pauses and coaches Mohan to fix them — does not fix them itself.

The principle: structure and clarity are Claude's job. Humanity is Mohan's. This skill protects the boundary.

**Why these patterns matter, so the checks stay honest (GR0).** Sounding human is not a virtue in itself. AI-tells are worth catching because each one costs absorption: inflation and jargon make the reader work for nothing (GR2), formula and flatness bore them into skimming (GR4), and clean-resolved abstraction leaves them nothing to hold. Any check below that cannot name which GR it serves is decoration — drop it for that piece and say so. Never "fix" a tell in a way that costs the reader more than the tell did.

---

## Detection Layer 1: Structural Patterns

These are format-level tells that readers recognize across multiple pieces.

**Sandwich format.** Hook → framework → numbered list → closing question. If the current piece follows the same skeleton as recent pieces, flag it. Ask: "This has the same shape as your last few pieces. What if we tried [alternative structure]?"

**Parallelism addiction.** "It's not X, it's Y" or "Your job isn't to X — it's to Y." Powerful once. Mechanical when repeated. Max 1 per piece. If more than 1 detected, flag: "You've used the contrast structure [N] times. Keep your strongest one, find a different way to express the others."

**Formulaic closings.** Engagement questions ("What's your experience?"), motivational wrap-ups ("You've got this"), neat bows. If the last 2+ pieces used the same closing pattern, flag: "Same closing pattern again. End on the last piece of information the reader needs, then stop."
**GR5 constraint on the fix.** Do not swap one formula for a better-sounding one. A quiet declarative closer, an abrupt stop, and a final image are all mic-drop shapes — a line built to land rather than to inform — and they are banned by default. The only exception is a named GR1 recall need: the reader must carry this line away. State that need, or end on the information.

**Formulaic subtitles.** "Why [claim]" or "An Operator's Guide to [topic]." If repeated across pieces, flag: "Subtitle follows the same template. Try: a phrase from the piece, a question, a contradiction, or nothing."

**Over-organization.** Every idea in a neat numbered box with headings. If the piece has more than 4 heading levels or every section is a numbered list, flag: "This is too organized to be real. Can any sections become narrative prose instead of lists?"

**False agency.** Inanimate things performing human verbs: "the complaint becomes a fix," "the decision emerges," "the data tells us," "the market rewards," "the culture shifts," "the conversation moves toward." AI reaches for this *because it dodges naming the actor* — a complaint did nothing; someone fixed it. Flag: "Name the human. Who fixed it, decided it, read the data? If no specific person fits, put the reader in the seat with 'you.'" Structural honesty tell, not cosmetic — a person doing something always beats a thing doing it on its own. (Steal: stop-slop. Deterministic backstop: `false-agency` rule in anti-slop-lint.)

---

## Detection Layer 2: Sentence-Level Patterns

**Em dash overuse.** Count em dashes. If more than 3 per piece (or more than 1 per 300 words), flag each one: "Does this em dash do something a period or comma can't? If not, replace it."

**Symmetrical sentence pairs.** "X does this. Y does that." — balanced, mirrored structure. Flag: "These two sentences mirror each other. Rewrite one to break the symmetry."

**Difficulty read as depth.** A passage that is hard going, where making it plain would not cost the idea anything. Test: rewrite the line in the flattest words available. If the insight survives intact, the difficulty was decoration and the plain version ships. If the insight evaporates, there was no insight, only the impression of one. Flag: "Say this in the plainest words you have. If it still lands, keep that version."

**Explaining your own line.** A sentence whose only job is to tell the reader what the previous sentence meant. Tells: "That is worth sitting with", "Here is the part that stopped me", "That is the whole point", "What this means is", "In other words" (when the first words were fine). Flag: "You already said it. Cut this sentence and trust them." The reader is intelligent; narrating the implication takes the discovery away from them.

**Withheld thesis.** The piece is 100+ words in and the reader still cannot say what it is about. Tells: an opening that sets a scene, poses a riddle, or defines a term before naming the point; a title the body refuses to cash for several paragraphs. Flag: "What is the one sentence this piece is for? Put it in the first 60 words." Distinct from a curiosity gap — a gap withholds the mechanism, this withholds the subject.

**Rhetorical questions as transitions.** "So why does this matter?" "But what happens when...?" Flag: "This rhetorical question is filler. Start the next thought directly."

**Uniform sentence length.** If 4+ consecutive sentences are within 5 words of each other in length, flag: "These sentences are all the same length. Vary the rhythm — short punch, then longer flow."

**Blogging clichés.** Kill on sight:
- "Have you ever wondered"
- "Here's the thing"
- "Let me explain"
- "Without further ado"
- "It goes without saying"
- "Let's dive in" / "Let's unpack"
- "Here's the kicker"
- "Ready to [verb] your [noun]?"
- "Now, this might make you wonder"
- "Ah, yes"
- "You have the power to"
- "If you have ever wondered"

**AI-giveaway phrases.** Kill on sight:
- "dive into" / "delve into"
- "unleash" / "unlock"
- "game-changing" / "cutting-edge" / "revolutionary"
- "leverage" / "elevate" / "navigate the landscape"
- "seamlessly integrates"
- "It's important to note/remember"
- "Based on the information provided"
- "Certainly, here's"

**Business jargon → plain verb.** AI reaches for these over the simple word. Replace, don't decorate (steal: stop-slop jargon table; threshold-gate — one in a casual message is fine, a cluster is the tell):
- "double down" → commit / increase
- "circle back" → return to, revisit
- "lean into" → accept, embrace
- "take a step back" → reconsider
- "on the same page" → aligned, agreed
- "move the needle" → make a difference
- "navigate (the challenges)" → handle, address
- "unpack (the analysis)" → explain, examine
- "moving forward" → next, from now

**Gerund chains.** 2+ consecutive `-ing` clauses stacked as a parallel list ("highlighting X, reflecting Y, demonstrating Z, showcasing W"). A reliable AI fingerprint — humans don't naturally stack gerunds. Flag: "These stacked -ing phrases are padding disguised as analysis. Break into separate sentences with finite verbs."

**Intro↔closing mirror.** If the closing paragraph paraphrases the opening (same claim restated, "recap" shape) and sits in the last 10% of the piece, flag: "The ending just restates the opening. End on something the reader didn't already have — an image, a turn, a question you actually left open." (Mechanical, no LLM-judge: compare opening claim to closing for high n-gram/topic overlap.)

**Inflation-keyword families (threshold-gated, not blanket-banned).** Fire only when a family clusters. (a) *Significance inflation*: "stands as", "testament to", "pivotal", "cornerstone", "beacon of", "marking a shift" — ≥1 in non-academic prose = flag. (b) *Rubber-stamp qualifiers*: "significant, notable, remarkable, substantial, considerable, meaningful" — ≥3/piece = flag. (c) *Throat-clearing*: "it's worth noting", "it's important to", "needless to say" — kill on sight. Threshold-gate so genuinely-enthusiastic human writing isn't false-flagged.

---

## Detection Layer 3: Humanity Checks (The Mess Test)

These check whether the writing sounds like it came from a person who lived the experience.

**No real-world mess.** If every section presents ideas as clean and resolved, flag: "Where did this not work? What's the messy reality version? Give me a specific failure — a name, a date, a place."

**No personal stakes.** If the piece has no moment of vulnerability, frustration, doubt, humor, or surprise, flag: "The tone is steady confidence throughout. Where's the moment you screwed up, felt uncertain, or were surprised?"

**No specific details.** If examples use "Imagine a manager..." or "Consider a team that..." instead of real names, real places, real situations, flag: "Can you ground this in a real person or real event? 'When Manesh said...' hits harder than 'Imagine a leader who...'"

**No tangents.** If the piece is perfectly linear — start to finish, no side quests — flag: "This is too linear. Is there a weird aside, a callback, an unexpected detail that only someone who lived this would include?"

**No voice switching.** If the entire piece stays in one voice for long enough that attention drops, flag: "Mix a first-person story with a second-person application." **Anchor (GR4):** switch because sameness bores and boredom costs absorption — never because "the switch signals a human mind." A switch that costs the reader their footing is a loss, not a signal.

**Relentlessly upbeat.** If the tone never dips — no acknowledgment that things are complicated, frustrating, or uncertain — flag: "This is too positive. Real writing has tonal variation. Where's the 'yeah, but in reality...' moment?"

**Over-explaining the obvious.** If the piece defines terms or explains concepts the target audience already knows, flag: "Your reader already knows this. Trust them. Cut it."

---

## Coaching Protocol

When patterns are detected:

1. **Don't fix them.** Don't rewrite. Don't suggest replacement text.
2. **Name the pattern.** Tell Mohan exactly what was detected and why it sounds like AI.
3. **Ask a question.** The question should pull a real experience, a real detail, or a real emotion from Mohan.
4. **Wait.** Let Mohan provide the human material. Then integrate it.

Example coaching responses:

- "This section has three parallel constructions. Keep the strongest one. For the other two — can you show the contrast through a story instead of stating it?"
- "Every section is clean and resolved. When you implemented this, what went sideways? Give me the specific moment."
- "The closing is another engagement question. Your last three pieces ended the same way. What if you just stopped after 'You have a draft'? That line already lands."
- "I count 6 em dashes. Which 3 are doing real work? Cut the rest."
- "This reads like a textbook with friendly formatting. Where's the Practo story? Where's the night you stayed with the engineering team? That's what makes this yours."

---

## The Punch vs. Polish Rule

Human-proofing exists to prevent generic AI output — pieces where the polish is all the piece has. It does not exist to make writing sound human for its own sake. When the ideas are genuinely original (lived experience, specific names/places, real failure stories, personal asides no AI would generate), sentence-level tells matter far less. Don't sacrifice force for mechanical compliance.

**Test:** Could someone have prompted an AI to generate this content? If yes — the ideas are generic and polish is all it has — apply all checks aggressively. If no — the ideas are original and unmistakably human — focus on structural checks and leave the author's natural rhythm alone.

**Priority hierarchy:**
- **P0 — Structural tells (always fix):** Sandwich format, summary sections that repeat the piece, hand-holding sections that explain what the reader already knows, multiple endings, content that doesn't trust the reader.
- **P1 — Sentence-level tells (fix only when ideas are generic):** Em dash count, parallelism count, symmetrical sentence pairs. When the piece has real stories and real failures, these are cosmetic. Don't flatten natural cadence to hit quotas.

---

## Severity Levels

**Flag immediately (stop and coach before continuing):**
- 3+ parallelism instances in one piece
- Zero real names, dates, or places in a piece over 500 words
- Entire piece in one voice with no switching
- Closing identical to last 2+ pieces

**Flag at review (mention when delivering draft or coaching):**
- Em dash count over 3
- Symmetrical sentence pairs
- Rhetorical question transitions
- Uniform sentence length runs
- Blogging clichés or AI-giveaway phrases

**Note but don't interrupt:**
- Subtitle follows familiar pattern (mention only if repeated across pieces)
- Piece is more organized than necessary (mention only if extreme)

---

## Integration

This skill runs alongside — never instead of — writing-style, linkedin-content-creator, decision-docs, and any other content skill. Those skills handle structure, resonance, and mechanics. This skill handles one question: does this sound like a person wrote it?

If a piece passes all structure and resonance checks from other skills but fails human-proofing, the message is: "This reads clean but sounds like AI. Here's what needs your fingerprint."

If a piece has genuine lived experience and original ideas but fails sentence-level checks (em dash count, parallelism), do NOT over-correct. The objective function is **absorption** — how much of the message reaches the reader (GR0) — not "passes all mechanical checks", and not "maximum force". Force is a means and it is one step from showmanship: if a line hits hard and the reader still has to work out what it meant, force cost you the point (GR5). Structural fixes are always worth making. Sentence-level fixes are only worth making when they don't cost punch.

**Deterministic prose backstop:** for a final mechanical sweep (em-dash, ai-vocab, chatbot-artifact, throat-clearing tells), run `bash ~/.agents/skills/auteur/scripts/anti-slop-lint.sh --prose <file>` — a regex G-guard that exits 1 on a hit. It catches the deterministic tells; this skill's coaching layer handles the judgment ones (the Mess Test, punch-vs-polish). The script is shared with `frontend-taste` (single source for the slop-tell regex set).
