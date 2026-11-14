---
id: "0011"
title: Add a legal and acceptable-use convention for AI-assisted work
type: feature
next: design
status: in-progress
qa_level: verify
size: m
created: 2026-08-26
source: external:email-2026-08-14-bozidar
parent:
blocked_by: []
relates: ["0001"]
expects:
  - CONVENTIONS_CORE.md
  - git-conventions.md
  - README.md
claimed_by: "5ea0"
claimed_at: 2026-11-14T21:54:17Z
touches:
---

## Problem

`git-conventions.md:24` mandates a co-authorship trailer on every AI-assisted commit:

```
Co-Authored-By: Claude <noreply@anthropic.com>
```

It is filed under **Git**, alongside commit message casing and branch naming — as though it were a
formatting preference. It is not. It is a claim about who wrote the code, recorded permanently in
the public history of every repo that follows these conventions, and there is an unsettled legal
question behind it.

> "Legal, e.g. acceptable use, whether things like 'Co-Authored with …' must be in the commit
> message (there is kind of behind-the-scenes serious discussion in the Tech world about copyright
> laws, some company are religious about mandating Co-Authored … stuff while in some developers are
> trying to 'hide' that they used LLMs… the core issue being whether Agent-written code … could be
> copyrighted and current sentiment in the industry is that it can if Agents are used as co-workers
> and potentially not if Agents write all the code, hence saying 'Co-Authored…' in the commit
> message implies that you did the work with ____ assistance)"
> — email thread *AI Building Conventions*, 2026-08-14

So the suite's current posture is probably right and definitely unexplained. A rule whose reason is
not written down is a rule the next person deletes as noise, or applies inconsistently — and the
inconsistency is what would matter, because a history where the trailer appears on some AI-assisted
commits and not others is worse evidence than either consistent practice.

The wider gap is acceptable use: what an agent may be pointed at, what it may not, and who decides.
The suite covers privacy egress and secrets thoroughly and says nothing about the rest.

## Open design question  *(only while `next: design`)*

- **Question:** what is this repo's actual position, and how much of it is a *convention* rather
  than a company policy the convention should defer to?
  The line matters because the repo is `company: none` and public. A universal, defensible
  position — attribute AI assistance consistently, and state why — belongs here. "Which uses are
  sanctioned at your employer" does not; it belongs behind the company-profile extension point that
  `companies/_template.md` already defines.
- **Sub-questions:**
  - Does the trailer stay mandatory, and is the reason recorded as *provenance and honest
    attribution* or as *copyright posture*? They imply different edge-case answers — a commit an
    agent wrote entirely, a commit where an agent only reformatted.
  - Is there a case for recording the *degree* of assistance rather than its presence, given the
    reviewer's point that the industry distinction is co-worker versus sole author?
  - What does acceptable use cover here beyond what `security-conventions.md` and
    `data-privacy-conventions.md` already say, without becoming a second copy of them?
- **Why it blocks specification:** whether the deliverable is a paragraph moved and explained, or a
  new convention file with a company-profile hook, turns entirely on this. And the answer is a
  legal-posture judgement — `CONVENTIONS_CORE.md` lists product and security judgement as things
  not to delegate to AI, and this is squarely that.
- **Settle it with:** `/design`, with Aaron making the call rather than an agent proposing one.

## Functional requirements

Re-derived once the decision lands. These hold under any answer:

- FR1 — The co-authorship trailer's **reason** is recorded where the rule is stated, so it reads as
  a posture rather than a formatting preference.
- FR2 — The rule says what to do in the edge cases the reason implies — at minimum, a change an
  agent produced end to end, and a change where a human wrote the code and an agent only reviewed
  it. A rule that only covers the ordinary case is applied inconsistently in the cases that matter.
- FR3 — Acceptable use is addressed at the level this repo can own — universal and
  company-agnostic — and anything company-specific is deferred to the profile extension point in
  `companies/_template.md` rather than written here. This repo is public; a company's policy in a
  tracked file is a published policy.
- FR4 — `CONVENTIONS_CORE.md`'s AI Workflow section points at whatever this produces, with a
  trigger.
- FR5 — The position is stated as a position, with its uncertainty intact. The underlying copyright
  question is genuinely unsettled, and a convention that asserts a settled answer will be wrong in
  one direction or the other.

## Non-functional requirements

| Dimension | Requirement for this item | Convention |
|---|---|---|
| Privacy & data | The acceptable-use content must not weaken the existing egress line, and must contain no company policy — the repo is public | `data-privacy-conventions.md` |
| Security | Anything said about what an agent may be pointed at has to be consistent with the existing standing-access and secrets rules, not a parallel statement of them | `security-conventions.md` |
| Documentation | Cite, never restate; and the reasoning lands in the same change as the rule | `documentation-conventions.md` |
| Deprecation | If the trailer's wording or requirement changes, existing histories are not retroactively wrong — say so, or every past commit becomes ambiguous evidence | `deprecation-conventions.md` |

## Acceptance criteria

Re-derive with the design answer; un-tick anything the re-specification touches.

- [ ] AC1 — Given the co-authorship rule, when it is read, then its reason is stated at the point
      of the rule.
- [ ] AC2 — Given the rule, when the two edge cases in FR2 are looked up, then each has a stated
      answer.
- [ ] AC3 — Given every tracked file changed by this item, when read, then none names a company,
      a company policy, or an internal tool.
- [ ] AC4 — Given `companies/_template.md`, when read, then it carries the extension point any
      company-specific acceptable-use policy plugs into.
- [ ] AC5 — Given `CONVENTIONS_CORE.md`, when its AI Workflow section is read, then it points at
      the new content with a trigger.
- [ ] AC6 — Given the copyright rationale, when read, then it is stated as the current unsettled
      position it is, not as established law.

## QA plan

- **Level:** verify — prose, no runner.
- **Why this level:** nothing executes.
- **Specific checks:** `scripts/check-convention-links.sh`; `scripts/check-machine-specifics.sh`
  once 0002 has landed; AC3 read by hand, and AC6 read by hand — "does this overclaim" is a
  judgement, and naming it as one is more honest than a grep that would pass either way.

## Out of scope

- **Legal advice, and any assertion about what the law is.** The deliverable is a stated posture
  and its reasoning, explicitly marked as such. If Aaron wants a position that binds anyone at a
  company, that is a conversation with that company's counsel and it does not happen in a public
  repo.
- Licence choice for this repo. Related, genuinely separate, and not what the reviewer raised.

## Waiting on

- **What:** Aaron's call on the legal-posture question. The ticket reserves it for him ("Aaron
  making the call rather than an agent proposing one"), and `CONVENTIONS_CORE.md` → AI Workflow
  bars delegating that kind of judgement, so a sprint session can't settle it. The recommendation
  is below in *Notes & decisions* (2026-11-08). Answer with **accept**, or name the point you'd
  change: R1 the reason, R2 principle vs preference, R3 no degree field, R4 the trailer form, R5
  the file shape.
- **Who:** Aaron (repo owner). Once he answers, `/design 0011` writes the FRs and ACs and hands
  the item to develop.

## Notes & decisions

- **2026-11-08 design pass: recommendation, not yet a decision.** Facts re-verified today:
  - `git-conventions.md:22-25` states the trailer as one literal string with no reason.
  - In this repo's own history (211 commits), 175 carry a trailer, written in **8 different
    spellings**. The rule's literal `Co-Authored-By: Claude <noreply@anthropic.com>` appears on
    only 13 of them; most name a model version (`Claude Opus 5`, `Claude Sonnet 5`, …), because
    that is what the harness emits. 36 commits carry no trailer at all, and nothing tells you
    whether each of those was human-only work or a missed trailer. The inconsistency this ticket
    warns about is already in the record.
  - `companies/_template.md` §2 *AI provider constraints* covers data egress only. It has no slot
    for which uses are sanctioned or for an attribution policy.
  - **R1, the reason: provenance and honest attribution, not copyright posture.** Under provenance
    the edge cases are mechanical: the trailer goes on **iff agent-generated content is in the
    diff.** An agent writing the change end to end → trailer. An agent only reviewing a
    human-written change → no trailer. An agent applying a reformat → trailer, because its output
    is in the diff. A copyright-posture reason would make each of those a legal judgement call,
    and that's exactly where the history goes inconsistent. Copyright is still mentioned, as the
    open question that makes a consistent record valuable, and stated as unsettled (FR5). The cost
    we accept: the rule takes no stance on whether the code is copyrightable.
  - **R2: attribution is a principle, not a preference.** A company profile may make it stricter
    but can't remove it. This is the one place where a company that wants to hide LLM use would
    conflict with these conventions, and the recommendation is that the conventions win. Within
    this repo, only Aaron can make that call.
  - **R3: don't record the *degree* of assistance.** There's no shared vocabulary for it, a
    self-reported degree can't be verified, and it invites the shading the reviewer describes. The
    co-worker vs sole-author distinction is already carried by the human being the commit author
    who reviewed the diff (`coding-conventions.md` → "Review AI Output Like a Junior Engineer's
    PR"). Rejected alternative: a `Assisted-By-Degree:` or prose scale. It would win only if the
    law came to turn on degree, and a vocabulary for it existed. The cost we accept: the history
    doesn't record how much the agent did.
  - **R4: specify the trailer's form, not one literal string.** "The assistant's own attribution
    line: `Co-Authored-By: <assistant name> <its noreply address>`." This makes all 8 existing
    spellings conformant and keeps the rule vendor-neutral. Past commits aren't retroactively wrong
    (Deprecation NFR). The 36 commits without a trailer stay ambiguous, and the rule says history
    is not rewritten to fix them.
  - **R5, the shape:** a new `ai-use-conventions.md` holding attribution (moved from git, with
    `git-conventions.md` keeping a one-line pointer) and acceptable use. Acceptable use contains
    only what no other file owns:
    - the human is the accountable author;
    - point an agent only at code and data you are authorised to work on;
    - never have an agent reproduce third-party material you couldn't paste in yourself.
    It cites security, privacy and "What Not to Delegate" rather than restating them. In the
    template, §2 gains *sanctioned uses* and *attribution policy (stricter only)*. A core bullet
    goes under AI Workflow. Rejected alternative: a paragraph inside `git-conventions.md`. That
    would win only if acceptable use were dropped, and FR3 requires it.
  - **What would change it:** if Aaron wants the copyright posture as the stated reason, R1's edge
    cases become judgement calls and the rule needs a "when in doubt, attribute" default. If he
    decides attribution is a preference, R2 flips and the template gets a §6 entry instead.
- **The current posture is probably already correct.** The trailer is mandated, which is the
  conservative side of the industry split the reviewer describes. What's missing is the reason,
  the edge cases, and the acceptable-use half. That's why this is Tier 4 rather than higher:
  nothing is bleeding, and the practice in place is the defensible one.

