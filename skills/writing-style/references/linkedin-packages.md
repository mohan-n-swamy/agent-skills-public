---
name: linkedin-content-creator
description: Create complete LinkedIn content packages including newsletters, hook posts, and quote images. Use when asked to write a newsletter, create LinkedIn content, make a quote image, or build a content package for a topic/insight. References writing-style skill for voice, resonance, and mechanics.
---

> **BOUND BY THE COMMUNICATION DOCTRINE — `~/.agents/communication-doctrine.md`. Read it before applying anything below.**
> **P** give this reader the answer first, then the depth · **C1** one idea, then a period · **C2** simple words when they are exact; do not decorate · **C3** literal first, parallel only if exact · **C4** pieces and order, do not build the picture · **C5** end on the last thing they need · **C6** write, then pass through the canons, then produce.
> The rules are stated ONCE, in the doctrine. This skill cites the IDs and must not restate them. Writing to the world only. Session replies stay caveman. Any rule below that cannot serve P is decoration — drop it for that case and say so.

# LinkedIn Content Creator

Create content packages with three components: Newsletter (.md), LinkedIn Hook Post, and Quote Image (PNG).

## The GR6 boundary on this skill (Mohan, 2026-08-25)

LinkedIn is a **named, narrow genre exception** to GR6, and the boundary is exact.

**Kept, because the reader genuinely scans:** the newsletter-plus-short-post format, the short post as a distinct artefact, a recognition opening, a pull-quote image.

**Cut, because it serves reach rather than the reader:** curiosity gaps · binary engagement questions · screenshot-bait as a quality test · "hook" openings that delay the subject · closings built to land.

The test that separates them: *does this shape help THIS reader take the message in, or does it help the post travel?* The first is GR1. The second is GR0 inverted, and it goes — however well it performs.

## Permanently banned (Mohan, 2026-08-28)

- The correlation/causation caveat line ("I'm sharing what worked for me... take this with appropriate salt") is **banned in every piece**. Do not include it, do not paraphrase it.
- The closer "Not the only way. Probably not even the best way. Just one practitioner's version that worked." is **NOT banned** — it is the standing Turiya signoff, followed by `~Discovering Turiya@work@life`. (Corrected 2026-09-02: an earlier version of this section wrongly swept it into the caveat ban.)

## Content Package Structure

### 1. Newsletter (Full Article)

**File format:** Markdown with YAML frontmatter

```markdown
---
created: [YYYY-MM-DD]
type: newsletter
status: ready-to-publish
topic: [brief topic description]
---

# Newsletter: [Title]

## Hook Post (for LinkedIn)
[See LinkedIn Hook format below]

---

## Full Newsletter

# [Title]
*[Subtitle - vary the form: a phrase from the piece, a question, a contradiction, a short image. NOT always "An Operator's Guide to..." or "Why [claim]"]*

---

[Opening - structure varies by piece. Options:]
[Option A: Open with a specific scene/story, then widen to the insight]
[Option B: Open with the conclusion, then unpack why]
[Option C: Open with a question the reader is already asking themselves]
[Option D: Open with a contradiction or counterintuitive claim]

[Body - structure varies by piece. NOT always numbered frameworks.]
[Some pieces: extended narrative with no framework]
[Some pieces: single case study explored deeply]
[Some pieces: argument → counterargument → resolution]
[Some pieces: framework with numbered steps]
[The shape should serve the content, not the other way around.]

---

[Closing — GR5 governs. End on the last thing the reader needs, then stop.]
[Default: the final piece of information or the honest caveat about the idea's limits. Then stop.]
[BANNED: a closing built to land — a final image echoing the opening, a quiet declarative punch, an engagement question, a personal callback that "reframes the entire piece". All are mic-drop shapes.]
[The one exception, named per piece: if the GR1 diagnosis is that the reader must CARRY A LINE AWAY and repeat it, a memorable closing is the function. State that need explicitly in the draft. "It makes the ending stronger" is not that need.]

---

~Discovering Turiya@work@life
```

### Voice & Resonance

See writing-style skill for full rules. Key applications for newsletters:

- **Recognition hook:** First paragraph names the specific moment readers lived. "You rehearsed the conversation six times, then said nothing."
- **Their language:** Use the words readers say to themselves, not expert terminology.
- **Stakes early:** By paragraph two, reader knows what they lose if they ignore this.
- **No curiosity gaps.** Banned. Lead with the answer (GR2 precedence). You may withhold the *mechanism*; never the point. "Don't resolve too fast" is the reader waiting for what they came for.
- **Ground in case studies:** Frameworks need specific examples—yours or others'.
- **Trust the reader aggressively:** If the target reader is a mid-senior manager, they know how to have conversations, manage their calendar, and navigate office politics. Cut any section that explains what they already know. The Iceberg principle applies hardest here — your reader senses the depth without needing every detail spelled out.
- **Tables/numbered steps** for frameworks, **prose** for narrative.

### 2. LinkedIn Hook Post

**Target:** <75 words before link. **First sentence carries the answer, not a tease (GR2).**

**Banned (GR6):** the "→ A: / → B:" binary question, "Agree?", "Thoughts?", and every other engagement device. They are written for the algorithm, not the reader — GR0 inverted. End the post when the point is delivered.

```
[ONE sentence hook - the insight that triggers "this is me"]

[2-3 sentences: why it matters / what's at stake]

[Framework teaser - 2 bullets max]

Full [framework/system]: [link]

~Discovering Turiya@work@life
```

**Hook patterns that create recognition:**
- Name the behavior: "You've rewritten that email 4 times."
- Surface the unspoken: "The meeting ended. Nobody said what they were thinking."
- Counterintuitive claim: "The best managers don't give feedback in the moment."

### 3. Newsletter Imagery — hero + section illustrations via `illo`

**(Mohan, 2026-09-01: "this has to be illo. We need a hero and appropriate
illustrations in sections. The Pillow card is a dated format.")** The
black-background typographic quote card (Python/Pillow, 1200×630) is RETIRED —
never generate it.

Every issue gets:
- **A hero** (16:9) — the mascot performing the issue's thesis. Invoke the
  `illo` skill with the thesis and candidate scenes; source routing and the
  quality bar live there.
- **Section anchors** — one image per load-bearing section idea (never one per
  paragraph); mini-comic or explainer registers when the idea's shape calls
  for it.
- **Character/look:** the config-default character pack (mohan) in its look;
  palette per illo resolution.
- **Output:** vault-root `KnowledgeGarden/assets/<issue-slug>-illustrations/` with
  role-carrying names (`00-hero-<issue-slug>.png`, `01-<section-slug>.png`, ...);
  issue frontmatter `hero:` and body embeds reference `assets/<issue-slug>-illustrations/...`.
- A short pull-quote may ride into an image as an illo label (≤3 words), never
  as a typographic card.

## Workflow

1. **Find the recognition moment** → what do readers experience that they haven't named?
2. **Identify stakes** → what do they lose if they don't act?
3. **Write newsletter** → open with recognition, build framework, close with action
4. **Extract hook** → compress to <75 words. Lead with "this is me" moment + binary question
5. **Shot list** → hero + section anchors (illo source routing)
6. **Generate imagery** → invoke `illo` (hero 16:9 + anchors; Pillow card retired 2026-09-01)
7. **Run human-proofing** → see human-proofing skill for all checks. If draft fails 3+ items, stop and coach before delivering.

## The Recognition Test (GR1)

A recognition opening is allowed and useful — it is how you diagnose that this reader has lived this problem. It is NOT allowed to delay the subject. Before publishing, check:
- Does the first paragraph describe a moment the reader has lived?
- Does it state the subject inside the first 60 words?

If no to either, rewrite the opening. **Removed under GR0/GR5:** "would they screenshot the quote" and "is there a line they'd comment 'I felt this' on". Both measure the writer's reach, not the reader's absorption — they select for lines built to be admired and shared, which is the mic-drop ban arriving through the back door.

## The Sign Test (mandatory pre-publish gate)

LinkedIn is where the "make it about me" pull is strongest — a public stage with an audience and a like count. Run the full Sign Test from writing-style before every post. LinkedIn-specific tells to catch:

- **The humblebrag open.** A "failure" story whose real payload is the impressive outcome. If the scar is just decoration for the trophy, cut the trophy.
- **Thought-leader posture.** Writing to be *seen as* wise rather than to make one reader act. If you'd keep the post even when it helps no one but raises your status, that's the tell.
- **The achievement disguised as a lesson.** "Here's what I learned scaling X to Y" where Y is the actual point. Strip the number; if the lesson dies without it, it was never the lesson.

**One-line gate: would you publish this if it carried no byline and earned no likes?** If not, it's a monument. Rewrite until the reader is the hero and your name is optional. If the post fails this gate, stop and coach — do not deliver.

## References

- `references/newsletter_examples.md` - full examples
- `references/hook_patterns.md` - hook patterns
- Human-proofing skill — all AI detection checks (structural tells, sentence-level tells, mess test, severity levels)
