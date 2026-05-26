---
name: code-review-google
description: Use when reviewing a pull request, merge request, CL, patch, or any code change for a teammate — or when authoring one for peer review (writing a description, splitting a CL, responding to reviewer comments). Applies to both reviewer and author perspectives. Trigger keywords include "PR", "MR", "CL", "LGTM", "code review", "코드 리뷰", "PR 리뷰". Based on Google's open-source eng-practices code review guide.
---

# Code Review (Google Style)

## Overview

Code review is the team's primary mechanism for maintaining long-term code health without blocking developer velocity. The standard is **not** "is this perfect?" — it's:

> **Approve once the CL definitely improves the overall code health of the system, even if it isn't perfect.**

"There is no such thing as 'perfect' code — there is only *better* code." Perfectionism is the enemy of progress; rubber-stamping is the enemy of quality. This skill is how to stay in the middle.

Two roles, two responsibilities:
- **Reviewer**: protect long-term code health without blocking the team
- **Author**: make the review cheap, focused, and fast for the reviewer

## When to Use

Use this skill when you are:
- Reviewing a pull request, merge request, CL, patch, or any peer code change
- Asked to "review", "look at", "take a pass on", or "approve" a code change
- About to write `LGTM` or leave review comments
- Authoring a PR/MR/CL that will be reviewed
- Writing a CL/PR description, title, or commit message intended for review
- Responding to reviewer feedback on your own change
- Splitting a large change into reviewable pieces
- Disagreeing with a reviewer or with an author and unsure how to proceed

Symptom keywords (English + Korean): `PR`, `MR`, `CL`, `LGTM`, `patch`, `pull request`, `merge request`, `code review`, `peer review`, `PR description`, `commit message`, `rubber-stamp`, `nitpick`, `Nit`, `drive-by review`, `pushback`, `코드 리뷰`, `PR 리뷰`, `MR 리뷰`.

## The Standard (one rule that resolves most arguments)

**Approve once the change definitely improves overall code health, even if it isn't perfect.**

Corollaries:
- Style-guide rules are authoritative on style; personal preference is not.
- Software design is *almost never* pure style — disagreements there are technical, not aesthetic, and need principled reasoning.
- Consistency with existing code is acceptable *unless that existing code is wrong*.
- Never let a review stall on disagreement — discuss, then escalate.

## Reviewer Workflow

### 1. Navigate the CL (in this order)

1. **Read the description first.** Does the change even make sense? If the premise is wrong, say so *now* — don't waste a full review on a CL that shouldn't exist.
2. **Read the most important file first.** Usually where the core logic lives. If you find a major design problem, surface it immediately; don't wait for the full pass to mention it.
3. **Read the rest in a sensible order.** Tests first can be useful — they tell you what the change is *supposed* to do. Don't follow alphabetical/file order blindly.

### 2. Run the checklist (in priority order)

| # | Look at | What you're checking |
|---|---------|---------------------|
| 1 | **Design** | Does the change belong in this codebase? Do the pieces fit together? Is this the right layer / abstraction? |
| 2 | **Functionality** | Does it actually do what it claims? Edge cases, concurrency, user-visible behavior. Verify UI changes with a demo when possible. |
| 3 | **Complexity** | Is anything more complex than it needs to be? Includes speculative future-proofing ("we might need this later" = no). "Too complex" = the next reader will struggle. |
| 4 | **Tests** | Are tests present, correct, and would they actually *fail* if the code regressed? Test code is real code — same quality bar. |
| 5 | **Naming** | Do names convey what each thing is and does, without being unnecessarily long? |
| 6 | **Comments** | Do comments explain the *why*, not the *what*? If the code needs a comment to be understood, can the code be made clearer instead? Exception: complex algorithms / regex / non-obvious tradeoffs deserve comments. |
| 7 | **Style** | Does it follow the project's style guide? Style guides are authoritative; reviewer preferences are not. |
| 8 | **Consistency** | Does it match surrounding code, unless that code is wrong? Inconsistency needs justification. |
| 9 | **Documentation** | If build, deploy, usage, or public API changes, do the docs change with it? |
| 10 | **Every line** | Read every line of human-written code. Glance at generated / data files. Ask for help if the area is unfamiliar — don't pretend to review what you can't read. |
| 11 | **Context** | Open the file, not just the diff. Does the change still make sense in surrounding context? |
| 12 | **Good things** | Tell the author what they did well. Mentorship is part of review, not optional. |

### 3. Speed: respond within one business day

- **One business day maximum** to respond — not necessarily approve, just respond.
- Optimize for **team velocity**, not your own focus time. Slow reviews cost the team more than they save you.
- Acceptable to **LGTM with unresolved nits** if the author will handle them and you trust them to (typos, minor refactors, import order, etc.).
- Don't interrupt your own deep work for an inbound review — wait for a natural break (task completion, meal, meeting).
- If a CL is too big to review well, **ask for it to be split**. Rubber-stamping a 2,000-line CL is worse than asking the author to redo the split.

### 4. Write comments that land well

- **Talk about the code, never the developer.** "This function is hard to follow" — not "you wrote this poorly."
- **Explain the *why*.** A request without reasoning is harder to accept and harder to learn from. Link to style guide / design doc / past incident when possible.
- **Label severity explicitly** so the author can prioritize:
  - `Nit:` — minor, non-blocking polish (whitespace, naming preference, ordering)
  - `Optional:` / `Consider:` — suggestion, take it or leave it
  - `FYI:` — informational, no action needed
  - *(unlabeled = please address before merge)*
- **Prefer questions to commands** when you're unsure. "Why this approach over X?" beats "Don't do this."
- **Ask for clarification in the code, not in the review thread.** If you can't understand it, neither can the next reader. Have the author fix the *code* so the question doesn't recur — don't accept a chat-only explanation.

### 5. Handle pushback

- The author is often closer to the code. If their reasoning holds up, **let it go and say so plainly**: "Fair, you're right, dropping this."
- If the disagreement is about code health, **stay firm but kind**: "I hear you, I still disagree, here's why."
- **Insist on cleanup before submit.** "I'll do it in a follow-up" almost always means *never*. If a cleanup truly must wait, require a tracked bug + TODO in the code referencing it.
- If you can't resolve it after a good-faith round or two, **escalate** — to a tech lead, the style guide, or team standard. Never let a CL stall indefinitely in disagreement.

## Author Workflow

### 1. Keep the CL small

| Heuristic | Threshold |
|-----------|-----------|
| Sweet spot | ~100 lines of meaningful change |
| Getting large | ~300 lines |
| Almost certainly too big | >1000 lines, or >50 files |
| One CL = | one self-contained thing |

Small CLs review faster, get better feedback, are easier to roll back, conflict less on merge, and let you keep coding on the next layer while waiting.

**Split strategies:**
- **Stack**: submit CL A, immediately start CL B on top of A
- **By file/module**: independent sub-areas → different reviewers in parallel
- **Horizontally**: by abstraction layer (data → service → handler)
- **Vertically**: independent end-to-end feature slices

**Don't bundle** a refactor with a feature, or unrelated style fixes with a bug fix. Split them.

### 2. Write a real description

**First line:** an imperative sentence stating what the change does, complete enough to stand alone in a changelog.
- ✅ "Delete the FizzBuzz RPC and replace it with the new BuzzService."
- ❌ "Fix bug", "Phase 1", "Address comments", "WIP", "Patch", "Update code"

**Body:** explain the *why*. Cover:
- The problem being solved
- The approach chosen and alternatives considered (briefly)
- Known shortcomings or follow-ups
- Links to: bug, design doc, benchmark, screenshots

### 3. Make the review cheap

- **Self-review the diff** before sending. Reading it cold catches half of what a reviewer would.
- **Include tests** with the production change, not promised in a follow-up.
- **One concern per CL.** Don't bundle a refactor with the feature it enables — split it.
- **Anticipate the obvious questions** in the description so the reviewer doesn't have to ask.

### 4. Respond to comments well

- **Don't take it personally.** Review is about the code, not you. Never reply in anger — close the laptop if you have to.
- **Fix the code first, the comment second.** If a reviewer is confused, the next reader will be too. Rewrite the code so the question doesn't arise, then reply pointing at the new version.
- **Address every comment** — either by changing the code or by replying. A silent unresolved comment is a failed review.
- **Disagree productively.** Explain your reasoning, ask what they're worried about. If you still disagree after good-faith back-and-forth, defer to the style guide or tech lead, not stubbornness.

## Quick Reference: Common Mistakes

| Mistake | What good looks like |
|---------|---------------------|
| Demanding perfection / endless review rounds | Approve once code health improves, even with minor points outstanding |
| Long silences between rounds | Respond within one business day, even if just "looking now" |
| Comments about the developer | Comments about the code |
| Drive-by nits without `Nit:` label | Label minor issues so author can deprioritize |
| Skimming a 2,000-line CL and approving | Ask the author to split — don't rubber-stamp |
| "Fix in a follow-up" for cleanups in the same CL | Insist on cleanup before submit, or require a tracked bug + TODO |
| "Fix bug" / "Phase 1" / "WIP" as CL description | First line is an imperative sentence; body explains why |
| Bundling refactor + feature in one CL | Split: refactor CL first, feature CL on top |
| Explaining in the review thread instead of the code | Fix the code so it explains itself, then point reviewer at the fix |
| Letting disagreement stall the review indefinitely | Escalate to tech lead / style guide; never leave a CL in limbo |
| Reviewing in alphabetical file order | Read description → most-important file → rest in a sensible order |
| Treating test code as second-class | Test code is real code — same quality bar |

## Red Flags — Stop and Reconsider

You are about to violate the spirit of this skill when you catch yourself thinking:

- "I'll just LGTM, it's mostly fine" → did you actually look at the design and tests?
- "It's not perfect but I don't want another round" → that's the right call only if it improves code health *as is*
- "They can clean it up in a follow-up" → no, insist now or file a tracked bug
- "I don't have time to give detailed comments today" → at least respond within one business day, even partially
- "This CL is huge but I'll just power through" → ask for a split instead
- *(as author)* "I'll explain in the chat, the code is fine" → fix the code so it's self-explanatory
- *(as author)* "This reviewer is being annoying" → focus on the technical point, not the messenger

## Application Flow

When this skill is invoked:

1. **Identify your role** — reviewer, author, or both (e.g. responding to a review).
2. **As reviewer:** navigate the CL → run the checklist (design first, every line read) → write comments with explicit severity labels → respond within one business day → handle pushback by either letting go gracefully or escalating, never stalling.
3. **As author:** keep the CL small → write a real description → self-review → include tests → respond to every comment by fixing the code first.
4. **Hold the line on the non-negotiables**: small CLs, real descriptions, cleanup before submit, code-not-developer comments, one-business-day response, every-line-read.

## References

Based on Google's open-source [eng-practices](https://github.com/google/eng-practices) code review guide:

**Reviewer-side:**
- [The Standard of Code Review](https://google.github.io/eng-practices/review/reviewer/standard.html)
- [What to look for in a code review](https://google.github.io/eng-practices/review/reviewer/looking-for.html)
- [Navigating a CL in Review](https://google.github.io/eng-practices/review/reviewer/navigate.html)
- [Speed of Code Reviews](https://google.github.io/eng-practices/review/reviewer/speed.html)
- [How to write code review comments](https://google.github.io/eng-practices/review/reviewer/comments.html)
- [Handling pushback in code reviews](https://google.github.io/eng-practices/review/reviewer/pushback.html)

**Author-side:**
- [Small CLs](https://google.github.io/eng-practices/review/developer/small-cls.html)
- [Writing good CL descriptions](https://google.github.io/eng-practices/review/developer/cl-descriptions.html)
- [How to handle reviewer comments](https://google.github.io/eng-practices/review/developer/handling-comments.html)

License of the source guide: CC-BY 3.0 (Google). This skill is a derivative summary intended for AI-agent consumption.
