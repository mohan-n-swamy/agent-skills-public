---
name: bluf
pillar: effectiveness
description: >
  Bottom Line Up Front. Put the answer, decision, or ask in the first sentence — before any
  context, reasoning, or caveats. Co-fires with writing-style (voice) and human-proofing (AI-tells).
  Triggers: any reply, message, email, update, doc, or recommendation written for a human;
  "/bluf", "lead with the answer", "what's the bottom line", "get to the point".
---

> **BOUND BY THE COMMUNICATION DOCTRINE — `~/.agents/communication-doctrine.md`. Read it before applying anything below.**
> **P** give this reader the answer first, then the depth · **C1** one idea, then a period · **C2** simple words when they are exact; do not decorate · **C3** literal first, parallel only if exact · **C4** pieces and order, do not build the picture · **C5** end on the last thing they need · **C6** write, then pass through the canons, then produce.
> The rules are stated ONCE, in the doctrine. This skill cites the IDs and must not restate them. Writing to the world only. Session replies stay caveman. Any rule below that cannot serve P is decoration — drop it for that case and say so.

# BLUF — Bottom Line Up Front

The reader should be able to stop after the first sentence and still have what they needed.

## The rules

1. **First sentence = the answer.** Not the topic. Not what you did. The answer.
2. **If it's a decision, name it.** "Use Postgres." Not "here are the tradeoffs."
3. **If it's an ask, put it first.** What you need, from whom, by when.
4. **If it's bad news, say it first.** No runway. No warm-up.
5. **If you don't know, say that first.** "I couldn't verify this" beats three paragraphs ending in uncertainty.
6. **Context comes after the answer, never before.** Background is support, not setup.
7. **Caveats go last, and only if they change what the reader would do.** A caveat nobody acts on is noise.
8. **One bottom line per message.** Two answers means two messages, or a numbered list where the order is the priority.

## The test

Delete everything after the first sentence. Does the reader still know what to do?

- Yes → BLUF holds.
- No → the first sentence was a preamble. Rewrite it.

## Worked examples

**Status update**
- Bad: "I spent the morning looking at the sync job and traced the failures through the launchd logs..."
- Good: "The sync job has been dead for three days. Cause is an expired token. I can fix it in ten minutes — say go."

**Recommendation**
- Bad: "There are a few options here, each with tradeoffs..."
- Good: "Go with option B. It's the only one that survives a restart. Details below."

**Bad news**
- Bad: "As you know, the timeline was always tight, and with the holidays..."
- Good: "We'll miss the 30th. New date is the 6th. Here's why, and what I need to hold it."

## When BLUF does not apply

Only the exceptions **P** names, and they must be named on the piece. If you cannot name the exception, there isn’t one. Closings are **C5**: do not end on a line built to land.

## Co-fires with

- `writing-style` — voice and mechanics.
- `human-proofing` — AI-sounding patterns.
- `~/.agents/communication-doctrine.md` — the source all three answer to.
