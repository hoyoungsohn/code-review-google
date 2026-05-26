---
name: code-review-google
description: Use when reviewing a pull request, merge request, CL, patch, or any peer code change — or when authoring one (writing a description, sizing the CL, responding to reviewer comments, pushing back, handling disagreement). Applies to both reviewer and author. Also covers emergency CLs and pair-programming as review. Trigger keywords include "PR", "MR", "CL", "LGTM", "code review", "코드 리뷰", "PR 리뷰". Faithful summary of Google's open-source eng-practices guide.
---

# Code Review (Google eng-practices style)

## Overview

The **primary purpose** of code review is to make sure that the overall code health of the codebase is improving over time. Every rule below is a trade-off in service of that goal: developers must make progress (or the codebase never improves), but each merged CL must not degrade code health (or the codebase rots through accumulated shortcuts).

Reviewers carry **ownership and responsibility** over the code they review — they want the codebase to stay consistent, maintainable, and to keep meeting the bars described below.

The single most important rule, which resolves most arguments:

> **In general, reviewers should favor approving a CL once it is in a state where it definitely improves the overall code health of the system being worked on, even if the CL isn't perfect.**

"In general" is a real qualifier: a reviewer can deny a well-designed CL that adds a feature they don't want in their system. But absent that kind of objection, "improves code health" — not "is perfect" — is the bar.

Google's standard puts it directly: **"A key point here is that there is no such thing as 'perfect' code — there is only *better* code."** Pursue continuous improvement, not perfection. A CL that improves maintainability, readability, and understandability should not be delayed for days because it isn't "perfect." Reviewers are always free to leave comments expressing that something could be better — prefix non-essential polish with `Nit:`.

Nothing here justifies merging CLs that *worsen* code health. The only exception is an [emergency](#emergencies).

## When to Use

Use this skill when you are:
- Reviewing a pull request, merge request, CL, patch, or any peer code change
- Asked to "review", "look at", "take a pass on", or "approve" a code change
- About to write `LGTM` or leave review comments
- Authoring a PR/MR/CL that will be reviewed
- Writing a CL description, title, or commit message intended for review
- Splitting a large change into reviewable pieces
- Responding to reviewer feedback, or pushing back on a comment
- Stuck in disagreement with a reviewer or author
- Considering whether something qualifies as an emergency CL
- Pair-programming or doing in-person review

Trigger keywords (EN/KO): `PR`, `MR`, `CL`, `LGTM`, `patch`, `pull request`, `merge request`, `code review`, `peer review`, `nitpick`, `Nit`, `drive-by review`, `pushback`, `rubber-stamp`, `emergency CL`, `코드 리뷰`, `PR 리뷰`, `MR 리뷰`.

## Principles (use these to resolve disagreement)

1. **Technical facts and data overrule opinions and personal preferences.**
2. **On matters of style, the style guide is the absolute authority.** Whitespace and similar with no style-guide rule = personal preference; be consistent with what's there; accept the author's choice if there's no prior style.
3. **Aspects of software design are almost never a pure style issue or just a personal preference.** Design is technical. If the author can demonstrate (data or principle) that several approaches are equally valid, accept the author's choice. Otherwise the choice follows standard software-design principles.
4. **If no other rule applies**, the reviewer may ask the author to be consistent with the existing codebase — as long as that doesn't worsen overall code health.

These principles explicitly resolve most pushback. Re-read them when stuck.

## Mentoring is part of review

Code review has an important **function of teaching** — sharing knowledge of a language, framework, or general software-design principle is part of improving long-term code health. Treat reviews as a teaching opportunity, especially with newer engineers. **If a comment is purely educational and not critical to meeting the standard, prefix with `Nit:`** (or otherwise mark optional) so the author knows it isn't mandatory for this CL.

## Reviewer Workflow

### Picking reviewers (if you're triaging)

The best reviewer is whoever can give the most thorough and correct review *and* respond within a reasonable time — typically the actual code owner, who may or may not match the OWNERS file. Different parts of a CL may go to different reviewers. If the ideal reviewer is unavailable, at least CC them.

**In-person review or pair programming with a qualified peer counts as review.** You can also do in-person reviews where the reviewer asks questions and the author only speaks when spoken to.

### Step 1: Navigate the CL

1. **Take a broad view of the change.** Does it make sense? **Does it have a good description?** If the premise is wrong, respond *immediately* with an explanation of why — and, courteously, suggest what the author should have done instead. Don't waste a full review on a CL that shouldn't exist. **If you keep getting CLs that represent changes you don't want, re-work your team's development process** (or external-contributor process) so unwanted work is caught with conversation *before* the CL is written.
2. **Examine the main parts first.** Find the file(s) with the largest logical change. **If the CL is too large for you to identify which parts are major, ask the author what to look at first — or ask them to [split](#splitting-strategies) the CL.** If you spot major design problems, send those comments immediately, even before reviewing the rest — because (a) the author is likely already building follow-up work on top of this CL and (b) major rework takes time; they need to start now.
3. **Read the rest in a sensible order.** After the major files, file-order is usually fine. Sometimes reading **tests first** helps — it tells you what the change is *supposed* to do.

### Step 2: Run the checklist (priority order)

**Design is the most important thing to cover in a review** — start there.

| # | Aspect | What you're checking |
|---|--------|----------------------|
| 1 | **Design** *(most important)* | Do the pieces interact sensibly? Does this belong in your codebase or in a library? Does it integrate well with the rest of the system? Is now a good time to add this functionality? |
| 2 | **Functionality** | Does it do what the author intended? Is the intent good for end-users *and* future developers (who'll "use" this code)? Think edge cases, concurrency, deadlocks, race conditions. For **UI changes**, check that they're sensible and look good — if you can't tell from the code, ask for a demo. For parallel/concurrent code, both author and reviewer must think through deadlock/race-condition risk carefully. |
| 3 | **Complexity** | At every level (line, function, class). **"Too complex" *usually* means "can't be understood quickly by code readers"** — and can also mean "developers will introduce bugs when they call or modify this code." Watch for **over-engineering** — solving speculative future problems, or making code more generic than needed. Solve the problem you have *now*; future problems get solved once you can see their actual shape. |
| 4 | **Tests** | Unit / integration / e2e as appropriate. **Tests live in the *same CL* as production code unless the CL is handling an [emergency](#emergencies).** Are they correct, sensible, and useful? Will they actually fail when the code breaks? Will they false-positive when the code changes underneath? Are assertions simple and useful? Test code is real code — same quality bar. Pure refactoring CLs should also be covered by tests (ideally pre-existing; if none exist, add them). |
| 5 | **Naming** | Long enough to fully communicate meaning, short enough to read easily. |
| 6 | **Comments** | Clear English, explain *why*, not *what*. If code needs a comment to be understood, can the code be made simpler instead? Exception: regex, complex algorithms, non-obvious trade-offs benefit from comments. Also look at *pre-existing* comments — is there a stale TODO to remove, or an old caveat warning against this change? **Note:** comments differ from **documentation** of classes, modules, and functions — documentation expresses *purpose, usage, and behavior* of a piece of code. |
| 7 | **Style** | Follow the project style guide. `Nit:` for non-style-guide polish. Author should not bundle large style/reformat changes with functional changes — send formatting as a separate CL. |
| 8 | **Consistency** | If style guide *requires* X, follow it. If it only *recommends*, judgment call: bias toward the style guide unless local inconsistency would be confusing. If no rule applies, match the surrounding code. Encourage the author to file a bug + TODO to clean up the inconsistent existing code. |
| 9 | **Documentation** | If the CL changes how users build, test, interact with, or release the code → update READMEs and generated reference docs accordingly. If code is deleted or deprecated, delete the docs too. |
| 10 | **Every line** | Read **every line** of human-written code you've been assigned. Scan data files / generated code. If a block is too hard to understand, **ask the author to clarify** *before* you continue reviewing it — if you can't read it, future readers can't either; asking helps them too. If you don't feel qualified for some part (privacy, security, concurrency, accessibility, internationalization), make sure a qualified reviewer is also on the CL. |
| 11 | **Context** | Open the whole file, not just the diff. Four new lines may live inside a 50-line method that now needs to be broken up. Think about the system-wide effect too — **don't accept CLs that degrade the code health of the system**, even via small additions that quietly compound. |
| 12 | **Good things** | If you see something great — a clean algorithm, exemplary tests, an elegant fix, learning something new yourself — *tell the author*. Reinforcement is part of mentoring, sometimes more valuable than corrections. Include *why* you liked it. |

If you're one of several reviewers and only reviewing part of the CL, **note in a comment which parts you reviewed**, and prefer LGTM with comments. **If your LGTM depends on other reviewers covering other parts**, state that explicitly so expectations are clear.

### Step 3: Speed — respond within one business day

- **If you're not in the middle of a focused task, do the review shortly after it comes in.** **One business day is the *maximum* response time** (first thing the next morning at the latest), not the target. Typical CLs should get multiple rounds within a single day.
- Optimize for **team velocity, not individual velocity**. Slow reviews → team velocity drops, developers protest the process, pressure to merge worse code increases. *Most complaints about the code review process are actually resolved by making the process faster.*
- **Don't interrupt deep focused coding** to do a review. Interrupting a coder costs the team more than making a reviewer wait. Wait for a natural break (task completion, lunch, post-meeting).
- **Fast individual responses > fast overall process.** Even if a CL takes many rounds, quick replies each round defuse frustration. Too busy for a full pass? Send a quick note: when you'll get to it, suggest other reviewers, or leave initial broad comments.
- **Reviewers must spend enough time that LGTM means "this code meets [our standards](#principles-use-these-to-resolve-disagreement)."** Don't trade quality for speed.
- **Cross-timezone:** finish your review before the author's next work day starts.
- **Long-term loop:** strict, fast reviews compound — developers learn what makes a healthy CL and send better ones; reviewers learn to respond quickly; review time per CL drops over time. **But don't compromise on standards for an imagined velocity gain — it doesn't actually save time in the long run.**

#### LGTM with comments

Approve while leaving unresolved comments when *at least one* applies:
1. You trust the author to address all remaining comments.
2. The comments are optional / don't *have* to be addressed.
3. The suggestions are minor (sort imports, fix a typo, remove an unused dep).

State which condition applies if it isn't obvious. Especially worth using when timezones would otherwise cost a full day.

#### Large CLs

If the CL is too big to review in reasonable time, **ask the author to split it** into smaller stacked CLs. If splitting is impossible and you can't review fully, at least leave broad design comments and send back — never rubber-stamp. Goal: always unblock the author without sacrificing code health.

### Writing comments

- **Be kind. Explain your reasoning.** Make comments about the *code*, not the *developer*. You don't *always* have to phrase things this way — but **always do it when saying something that might otherwise be upsetting or contentious.**
  - ❌ "Why did *you* use threads here when there's obviously no benefit to be gained from concurrency?"
  - ✅ "The concurrency model here is adding complexity to the system without any actual performance benefit that I can see. Because there's no performance benefit, it's best for this code to be single-threaded instead of using multiple threads."
- **Balance pointing-out vs prescribing.** Fixing a CL is the developer's job, not yours. Pointing out the problem often produces better solutions (they're closer to the code) and teaches more. Sometimes direct suggestions or code are more efficient — judgment call.
- **Label severity:**
  - `Nit:` — minor; technically should but won't hugely impact things
  - `Optional:` / `Consider:` — may be a good idea, not strictly required
  - `FYI:` — not for this CL, but interesting to think about for the future
  - *(unlabeled comments are typically read as "please address" — make your expectation explicit if it isn't obvious from context)*
- **Encourage clarification in the *code*, not the review tool.** If you ask "what does this do?", the *right* result is the author rewriting the code (or adding a code comment) — **explanations written only in the review tool don't help future code readers**. Accept review-tool-only explanations only in a few circumstances — e.g. when you're reviewing an area you're unfamiliar with and the author explains what normal readers of the code would already know.
- **Comment on good things too**, with reasoning — encourages the practice.

### Handling pushback

- **Are they right?** They're often closer to the code. Does their argument hold up from a code-health standpoint? If yes, **say so plainly and drop it.**
- **If you're right, keep advocating.** Re-explain in a way that shows you understood their reply and adds new information. **Improving code health tends to happen in small steps.** It may take a few rounds before it sinks in.
- **Stay polite even when firm.** Let them know you hear them, you just don't agree. Worry about upsetting the developer is usually overblown — upsets come from *how* comments are written more than from insistence on quality.
- **Cleanup: insist on it now.** A common pushback: "I'll clean it up in a follow-up CL." Experience shows that unless the cleanup happens *immediately*, it doesn't happen — not because developers are irresponsible, but because new work crowds it out. **"Letting people 'clean things up later' is a common way for codebases to degenerate."** It is usually best to **insist that the developer clean up the CL *now*, before the code is "done" and in the codebase.** **If a CL introduces new complexity, it must be cleaned up before submission — unless it's an [emergency](#emergencies).**
- **If a cleanup truly must wait** (the CL exposes a surrounding problem that can't be solved here), the author files a bug, assigns it to themselves, and optionally adds a TODO in the code referencing the bug.
- **General complaints about strictness** usually fade once review *speed* improves. It can take months. Loud protesters often become the strongest supporters once they see the quality benefit.

### Resolving conflicts

1. Try to reach consensus, grounded in this document and the rest of the eng-practices guide.
2. If consensus is hard, **face-to-face or video** can help — but **record the discussion result as a comment on the CL** so future readers have the rationale.
3. If still unresolved, **escalate**: broader team discussion, technical lead, code maintainer, engineering manager.
4. **Don't let a CL sit because the author and reviewer can't agree.**

## Author Workflow

### Small CLs

Small, simple CLs are reviewed faster *and* more thoroughly, are less likely to introduce bugs, waste less work if rejected, are easier to merge, are easier to design well, unblock you sooner (work on the next CL while waiting), and are simpler to roll back.

**There are no hard rules about size**, but the rough guidance is:

- **100 lines is usually a reasonable size** for a CL.
- **1,000 lines is usually too large** — but the reviewer's judgment governs.
- **File count matters too:** a 200-line change in one file might be fine; spread across 50 files it would usually be too large.
- **Err toward CLs that are too small over too large.** Work with your reviewer on what an acceptable size is. **Reviewers rarely complain about CLs being too small.**

**"Small" = one self-contained change** (usually one part of a feature, not the whole feature). Includes related test code. Everything a reviewer needs to understand is in the CL, its description, the existing codebase, or a prior CL they've reviewed. The system keeps working after the CL submits. But: not so small that implications are unclear — if you add a new API, include a *usage* of it in the same CL (also prevents checking in unused APIs).

**Reviewers may reject your CL outright purely for being too large.** Easier to write small CLs from the start than to argue or split after the fact.

**When large CLs are OK:** entire-file deletions (one line of review per deletion); CLs generated by a fully-trusted automated refactoring tool (the reviewer just verifies the intent) — *but the merging and testing caveats above still apply.*

### Writing small CLs efficiently

If you write a small CL and then sit idle waiting for review, you waste time. Options to avoid blocking yourself:

- Work on **multiple projects in parallel.**
- Find reviewers who **agree to be immediately available.**
- Do **in-person reviews** or **pair programming** (which itself counts as review).
- **[Split](#splitting-strategies) your CLs** so you can continue on a follow-up while the first is in review.

### Splitting strategies

- **Stack:** send CL A; immediately start CL B based on A; don't wait.
- **By files / sub-areas:** independent file groups → different reviewers in parallel (e.g. proto CL + the code that uses the proto). **Inform both sets of reviewers about the related CL** so they have context.
- **Horizontally:** by layer (model → service → API → client) with shared stubs/protos to abstract layers.
- **Vertically:** independent end-to-end feature slices that can move in parallel.
- **Grid:** combine — each cell in the (feature × layer) matrix is a standalone CL.

### Can't make it small enough?

This is *very* rarely actually true. Before sending a large CL:

- Consider whether a **refactoring-only CL first** could pave the way for a cleaner, smaller implementation CL.
- **Talk to teammates** — someone may see a decomposition you don't.
- If a large CL is genuinely unavoidable, **get reviewer consent in advance** so they're warned. Expect a long review, be vigilant about bugs, and be **extra diligent about tests.**

### Separate refactorings from feature changes

Refactoring CLs are separate from feature/bug-fix CLs — moving and renaming a class is its own CL, not bundled with a bug fix in that class. Tiny cleanups (a local variable rename) inside a feature CL are fine; large refactors are not. It's a judgment call.

### Tests in the same CL

A CL that adds or changes logic must include new or updated tests for the new behavior. **Pure refactoring CLs should also be covered by tests** (ideally pre-existing tests; if none exist, add them). **Independent test-only modifications** can go in separate CLs first — useful for:
- Validating pre-existing, already-submitted code with new tests (ensures coverage; gives confidence for later refactoring).
- Refactoring the test code itself (e.g. introducing helper functions).
- Introducing larger test framework code (e.g. an integration test).

### Don't break the build

When stacking dependent CLs, ensure each one keeps the system working after submission. Don't break the build for everyone else between your CL submissions.

### CL descriptions

A CL description is a **permanent public record**, read potentially by hundreds of people over years. Future engineers will *search* for your CL based on its description — sometimes that future engineer is you, dimly remembering it. Reading the source reveals *what*; the description reveals *why*. Without the *why*, future devs can't tell whether they can move [Chesterton's fence](https://abseil.io/resources/swe-book/html/ch03.html#understand_context).

**First line:**
- Short summary of *what* is being done.
- **Complete sentence, written as though it were an order (imperative).** Say "Delete the FizzBuzz RPC and replace it with the new system." instead of "Deleting the FizzBuzz RPC and replacing it with the new system."
- Stands alone (shows up in `git log` summaries) — informative enough that future searchers don't have to read the whole description.
- Followed by a blank line.

**Body:**
- Problem being solved.
- Why this approach (briefly mention alternatives if relevant).
- Known shortcomings.
- Links to bug, design doc, benchmarks, screenshots.
- Even small CLs deserve context.
- **External links may not be visible to future readers due to access restrictions or retention policies** — include enough context inline.

**Bad descriptions** (some of these are real CL descriptions): `"Fix bug"`, `"Fix build."`, `"Add patch."`, `"Moving code from A to B."`, `"Phase 1."`, `"Add convenience functions."`, `"kill weird URLs."` — short, vague, leave future readers stranded.

**Good description shape** (from Google's examples):

> *RPC: Remove size limit on RPC server message freelist.*
>
> *Servers like FizzBuzz have very large messages and would benefit from reuse. Make the freelist larger, and add a goroutine that frees the freelist entries slowly over time, so that idle servers eventually release all freelist entries.*

The first line states *what*. The body covers the problem, why this is a good solution, and implementation context.

**Tags** (`[tag]`, `#tag`, `tag:`, `[a longer tag]`) are optional. **Consider whether tags should go in the body or the first line** — limit usage in the first line, as too many or too-long tags overwhelm it. Avoid tag-soup like `[banana peeler factory factory][apple picking service] Assemble a fruit basket.`

**Generated CL descriptions** (created by tools) follow the same standard — first line short, focused, stand-alone; body informative.

**Review the description before submitting.** CLs evolve during review — the description should still reflect what the CL actually does.

### Handling reviewer comments

- **Don't take it personally.** Review aims to maintain the codebase's quality, not attack you. Even when reviewers express frustration poorly, ask "what's the constructive thing they're trying to communicate?" and respond to that.
- **Never respond in anger.** It lives forever in the review tool. Walk away if needed.
- **Fix the code, not the review thread.** If a reviewer says they don't understand something, your *first* response should be to make the code clearer. If the code can't be clarified, add a code comment. Only if a code comment would itself be pointless should you reply only in the review tool.
- **Address every comment** — change the code or reply substantively.
- **Courtesy and respect should always be a first priority.** When you disagree, think collaboratively, not defensively:
  - ❌ "No, I'm not going to do that."
  - ✅ "I went with X because of [these pros/cons] with [these tradeoffs]. My understanding is that using Y would be worse because of [these reasons]. Are you suggesting that Y better serves the original tradeoffs, that we should weigh the tradeoffs differently, or something else?"
- **Disagreement path:** make sure you understand the comment → if you understand and disagree, explain the trade-offs with technical facts → fix the code where appropriate → engage in discussion to reach consensus.
- **If a reviewer is consistently non-constructive or impolite**, raise it in person or via private email first. Escalate to a manager only if that fails.

## Emergencies

An **emergency CL** is a **small** change that:
- Lets a major launch continue instead of rolling back
- Fixes a bug significantly affecting users in production
- Handles a pressing legal issue
- Closes a major security hole
- *(or similar)*

In emergencies — and **only** then — the reviewer should care about *whole-process* speed (not just response speed) and code correctness, more than anything else. The usual quality bar is relaxed. Such CLs take priority over all other reviews. **After the emergency resolves, give the CL a more thorough re-review.**

**NOT emergencies:**
- Wanting to launch this week instead of next (unless there's an actual contractual hard deadline)
- Sunk cost — the author has worked on this for a long time and wants it merged
- Reviewer is in another timezone or away
- End of Friday and the author wants it in before the weekend
- A manager says "today, soft deadline"
- Rolling back a CL that's breaking tests or builds

A **hard deadline** = something *disastrous* happens if you miss it (contract, market failure, annual hardware ship window). Missing a conference is usually *not* disastrous. Most "deadlines" are soft — important but not worth sacrificing code health. **If your team is *routinely* invoking near-cycle-end emergencies to bypass review, change the release process** so large features land early in the cycle and have time for proper review.

## Common Mistakes — Reviewer

| Mistake | What good looks like |
|---------|---------------------|
| Demanding perfection / endless rounds | Approve once it improves code health, even if not perfect |
| Long silence between rounds | Respond within one business day, even if just "looking now" |
| Comments about the developer | Comments about the code |
| Drive-by nits without labels | Use `Nit:` / `Optional:` / `FYI:` |
| Skimming a huge CL and approving | Ask the author to split |
| Allowing "I'll clean it up later" | Insist now, or require bug + TODO before merge |
| Accepting review-tool explanations | Have the author fix the code instead |
| Reading only the diff | Open the file — look at surrounding context |
| Skipping data files / generated code without saying so | Note in comment which parts you reviewed |
| Reviewing an area you're not qualified for, silently | Add a qualified reviewer (privacy / security / concurrency / a11y / i18n) |
| Letting disagreement stall the CL | Escalate; never leave a CL in limbo |
| Treating test code as second-class | Test code is real code — same standards |
| Missing the design pass | Design first; surface design problems immediately, even before finishing the review |

## Common Mistakes — Author

| Mistake | What good looks like |
|---------|---------------------|
| `"Fix bug"` / `"Phase 1"` / `"WIP"` as description | Imperative complete-sentence first line; body explains why |
| No body at all | Even small CLs deserve context |
| Bundling refactor + feature in one CL | Split: refactor CL first, feature on top |
| Mixing reformat + functional changes | Send formatting as its own CL |
| "I'll add tests in a follow-up" | Tests live in the same CL (unless emergency) |
| Pure refactoring with no test coverage | Add tests too — pre-existing or new |
| 2,000-line CL because "it's all related" | Stack / split-by-file / horizontal / vertical / grid |
| Replying in the review tool to clarify | Fix the code so it explains itself, then point at the fix |
| Defensive replies | Explain trade-offs; ask what the reviewer is optimizing for |
| Responding in anger | Walk away; respond when calm |
| Calling it an emergency to skip review | Hard deadlines are rare; most "emergencies" aren't |
| External-only links in the description | Include enough context inline — links may not be accessible to future readers |

## Red Flags — Stop and Reconsider

You're about to violate the spirit of this skill when you catch yourself thinking:

- *(as reviewer)* "It's mostly fine, LGTM" — did you read *every* line? Check the design?
- *(as reviewer)* "I don't want another round" — only OK if code health is improved *as is*
- *(as reviewer)* "They can clean it up later" — usually no; insist now, or require bug + TODO
- *(as reviewer)* "It's huge but I'll power through" — ask to split
- *(as reviewer)* "I don't fully understand this part but I'll approve anyway" — add a qualified co-reviewer, or have the author clarify the code
- *(as reviewer)* "I'm in deep work; I'll skim it" — wait for a break point; either review properly or send a quick "I'll get to it after X"
- *(as author)* "I'll explain in the comment thread" — fix the code; thread-only explanations don't help future readers
- *(as author)* "I'll address tests in a follow-up" — tests go in the same CL (unless emergency)
- *(as author)* "This reviewer is being annoying" — focus on the technical point, not the messenger; never reply in anger
- *(as author)* "I've worked on this so long, just merge it" — sunk cost is not an emergency
- *(either)* "This deadline makes it urgent" — soft deadlines do not relax the standard

## Application Flow (when this skill is invoked)

1. **Identify role** — reviewer, author, or both (responding to a review counts as both).
2. **Reviewer:**
   - Navigate (description → main file → rest) — does it have a good description?
   - Run the checklist (Design first — *the* most important; then every line read, context, good things)
   - Write comments with explicit severity labels; comment on code, not the developer
   - Respond within one business day; LGTM-with-comments where applicable
   - Push back is fine; insist on cleanup, escalate if stalled
3. **Author:**
   - Keep CL small (one self-contained thing, ~100 lines is usually reasonable)
   - Real description: imperative first line + body explaining *why*
   - Self-review the diff before sending
   - Tests live with the change (unless emergency)
   - Address every comment by fixing the code first
4. **Emergencies are rare** — verify it qualifies before bypassing the normal bar.
5. **Hold the line on the non-negotiables:** small CLs, real descriptions, cleanup before submit, code-not-developer comments, every-line-read, one-business-day response, never let a CL stall.

## References

Faithful summary of Google's open-source [eng-practices](https://github.com/google/eng-practices) guide (CC-BY 3.0). For original text, see:

**Reviewer:**
- [The Standard of Code Review](https://google.github.io/eng-practices/review/reviewer/standard.html)
- [What to look for in a code review](https://google.github.io/eng-practices/review/reviewer/looking-for.html)
- [Navigating a CL in Review](https://google.github.io/eng-practices/review/reviewer/navigate.html)
- [Speed of Code Reviews](https://google.github.io/eng-practices/review/reviewer/speed.html)
- [How to write code review comments](https://google.github.io/eng-practices/review/reviewer/comments.html)
- [Handling pushback in code reviews](https://google.github.io/eng-practices/review/reviewer/pushback.html)

**Author:**
- [Writing good CL descriptions](https://google.github.io/eng-practices/review/developer/cl-descriptions.html)
- [Small CLs](https://google.github.io/eng-practices/review/developer/small-cls.html)
- [How to handle reviewer comments](https://google.github.io/eng-practices/review/developer/handling-comments.html)

**Cross-cutting:**
- [Emergencies](https://google.github.io/eng-practices/review/emergencies.html)
- [Overview](https://google.github.io/eng-practices/review/) (picking reviewers, in-person reviews)
