---
id: "0011"
title: Add a legal and acceptable-use convention for AI-assisted work
type: feature
next:
status: done
qa_level: verify
size: m
created: 2026-08-26
source: external:email-2026-08-14-bozidar
parent:
blocked_by: ["0018"]
relates: ["0001"]
expects:
  - ai-use-conventions.md
  - git-conventions.md
  - companies/_template.md
  - CONVENTIONS_CORE.md
claimed_by:
claimed_at:
touches:
ac_digest: AC1=0252c6a9 AC2=276e296e AC3=83c7806d AC4=e95b0252 AC5=be3920dc AC6=89643037 AC7=d3b75f0b AC8=58329dd6 AC9=a6e763d1 AC10=7e8c270b AC11=75d3e15a
closed: 2026-11-15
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

## Functional requirements

Derived from the decision of 2026-11-14 (R1–R5, *Notes & decisions*).

- FR1 — A new file, `ai-use-conventions.md`, owns attribution of AI-assisted work and acceptable
  use. Nothing in it restates a rule another file owns; where one applies it cites that file and
  section (`security-conventions.md`, `data-privacy-conventions.md`, `coding-conventions.md` →
  "What Not to Delegate to AI").
- FR2 — **Attribution, the reason (R1):** the rule states its reason at the point of the rule —
  *provenance and honest attribution*: the history records where content came from. Copyright is
  named as the open question that makes a consistent record valuable, and is stated as unsettled,
  not as law; the rule takes no position on whether AI-assisted code is copyrightable.
- FR3 — **Attribution, the test and its edge cases (R1):** the trailer goes on a commit **if and
  only if agent-generated content is in the diff**. The rule states the answer for at least: an
  agent wrote the change end to end → trailer; a human wrote it and an agent only reviewed it → no
  trailer; an agent applied a mechanical change such as a reformat → trailer.
- FR4 — **Attribution is a principle (R2):** the rule is unmarked (a principle under
  `CONVENTIONS_CORE.md` → "Profiles & How Overrides Work") and says a company profile may make it
  stricter but may not remove or weaken it.
- FR5 — **No degree of assistance (R3):** the rule says the degree of assistance is not recorded,
  and why: no shared vocabulary, unverifiable when self-reported, and the co-worker vs sole-author
  distinction is carried by the human commit author having reviewed the diff (`coding-conventions.md`
  → "Review AI Output Like a Junior Engineer's PR").
- FR6 — **The trailer's form, not a literal string (R4):** the rule specifies
  `Co-Authored-By: <assistant name> <its noreply address>` — the assistant's own attribution line —
  without naming a vendor as the required value. It states that past commits in any earlier
  spelling remain conformant, that commits with no trailer are not reinterpreted, and that history
  is never rewritten to add or normalise trailers.
- FR7 — **Acceptable use (R5)** contains only what no other file owns: the human is the accountable
  author of what they commit; point an agent only at code and data you are authorised to work on;
  never have an agent reproduce third-party material you could not paste in yourself. Each is one
  rule plus the failure it prevents.
- FR8 — `git-conventions.md`'s co-authorship bullet is replaced by a one-line pointer to the new
  file's attribution section; the literal trailer string no longer appears there as the rule.
- FR9 — `companies/_template.md` §2 *AI provider constraints* gains two slots: **sanctioned uses**
  (which uses of AI the company permits), and **attribution policy — stricter only**, citing the new
  file. No company-specific content is written anywhere.
- FR10 — `CONVENTIONS_CORE.md` gains an AI Workflow bullet stating the attribution rule in one line
  with its trigger and a citation, and the *Load for More Detail* index lists `ai-use-conventions.md`
  under **AI & tooling** with a trigger.

## Non-functional requirements

| Dimension | Requirement for this item | Convention |
|---|---|---|
| Privacy & data | The acceptable-use content must not weaken the existing egress line, and must contain no company policy — the repo is public | `data-privacy-conventions.md` |
| Security | Anything said about what an agent may be pointed at has to be consistent with the existing standing-access and secrets rules, not a parallel statement of them | `security-conventions.md` |
| Documentation | Cite, never restate; and the reasoning lands in the same change as the rule | `documentation-conventions.md` |
| Deprecation | If the trailer's wording or requirement changes, existing histories are not retroactively wrong — say so, or every past commit becomes ambiguous evidence | `deprecation-conventions.md` |

## Acceptance criteria

- [x] AC1 — Given `ai-use-conventions.md`, when its attribution rule is read, then the reason
      (provenance and honest attribution) is stated at the point of the rule.
- [x] AC2 — Given the attribution rule, when the three cases in FR3 are looked up (end-to-end agent
      change, agent-reviewed-only change, agent reformat), then each has a stated answer matching
      FR3.
- [x] AC3 — Given the copyright rationale, when read, then it is stated as an unsettled question and
      the rule asserts nothing about what the law is (read by hand).
- [x] AC4 — Given the attribution rule, when read, then it is a principle that a company profile may
      tighten but not remove, and it says the degree of assistance is not recorded and why.
- [x] AC5 — Given the attribution rule, when the trailer is looked up, then it is given as a form
      (`Co-Authored-By: <assistant name> <its noreply address>`) and the rule says earlier spellings
      stay conformant and history is not rewritten.
- [x] AC6 — Given the acceptable-use section, when read, then it holds the three FR7 rules and cites
      `security-conventions.md` and `data-privacy-conventions.md` rather than restating them.
- [x] AC7 — Given `git-conventions.md`, when its committing rules are read, then co-authorship is a
      pointer to `ai-use-conventions.md` and the literal `Co-Authored-By: Claude <noreply@anthropic.com>`
      rule is gone.
- [x] AC8 — Given `companies/_template.md` §2, when read, then it carries a sanctioned-uses slot and
      a stricter-only attribution-policy slot.
- [x] AC9 — Given `CONVENTIONS_CORE.md`, when read, then AI Workflow has an attribution bullet citing
      `ai-use-conventions.md` and the *Load for More Detail* index lists it with a trigger.
- [x] AC10 — Given every tracked file this item changes, when read, then none names an employer or
      client company, its policy, or its internal tooling, in the `company: none` sense of
      `CLAUDE.md` (read by hand). The AI tooling these conventions already address by name is not
      a company in that sense; the new attribution rule still names no vendor as the required
      value (FR6).
- [x] AC11 — Given the tree after the change, when `scripts/check-convention-links.sh`,
      `scripts/check-machine-specifics.sh`, `scripts/check-commit-identity.sh` and
      `scripts/check-core-drift.sh` run, then each exits green.

## QA plan

- **Level:** verify — prose, no runner.
- **Why this level:** nothing executes.
- **Specific checks:** the four repo scripts in AC11; AC3 and AC10 read by hand — "does this
  overclaim" and "is this company-specific" are judgements, and naming them as such is more honest
  than a grep that would pass either way.

## Out of scope

- **Legal advice, and any assertion about what the law is.** The deliverable is a stated posture
  and its reasoning, explicitly marked as such. If Aaron wants a position that binds anyone at a
  company, that is a conversation with that company's counsel and it does not happen in a public
  repo.
- Licence choice for this repo. Related, genuinely separate, and not what the reviewer raised.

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
- **2026-11-14 design pass: DECIDED.** The owner answered the 2026-11-08 recommendation: **accept
  R1–R5 exactly as recommended** (relayed by the sprint supervisor, run-20261109T000911Z). Decided:
  R1 the reason is provenance and honest attribution, with copyright named as unsettled; R2
  attribution is a principle, stricter-only for companies; R3 no degree-of-assistance record; R4 the
  trailer is a form, not a literal string, with history never rewritten; R5 a new
  `ai-use-conventions.md`, a pointer left in `git-conventions.md`, two §2 slots in the template, and
  a core bullet. Rejected, and why, are in the 2026-11-08 entry above: copyright posture as the
  reason, attribution as a preference, a degree field, and a paragraph inside `git-conventions.md`.
  Re-verified today: `git-conventions.md:22-25` still states the trailer as one literal string with
  no reason; `companies/_template.md` §2 (lines 51-58) still covers data egress only.
  **Criteria accounting:** the old FR1–FR5 and AC1–AC6 were "hold under any answer" placeholders.
  Confirmed: old AC1→AC1, AC2→AC2 (widened to the reformat case), AC3→AC10, AC4→AC8, AC5→AC9,
  AC6→AC3. Added: AC4 (principle, no degree), AC5 (trailer form, history), AC6 (acceptable use),
  AC7 (git pointer), AC11 (the four repo checks; 0002 has landed, so the machine-specifics check is
  no longer conditional). `expects:` gains `ai-use-conventions.md` and `companies/_template.md` and
  drops `README.md`, which lists no individual files. `qa_level: verify` stands — prose, no runner.
  `close_by` stays unset: the hand-read ACs (AC3, AC10) need a verify pass other than the builder.
  **Detector run on paper (AC11):** today `check-convention-links.sh` exits 1 with 17 unresolved,
  every one `ai-use-conventions.md` named from `.tickets/` prose (items 0005, 0010, 0011, 0012,
  FINDINGS.md); the other three checks exit 0. Creating the file per FR1 resolves all 17, so AC11
  is reachable without touching other items. AC10 was narrowed in this pass: read literally,
  "names a company" would forbid the AI vendor's tooling `CONVENTIONS_CORE.md` already names, which
  FR10 must edit.
- **Built 2026-11-14 (`develop`, token 969e, commit `c57e94b`).** New `ai-use-conventions.md`
  (two sections, *Attribution* and *Acceptable Use*). FR2–FR6 are the four Attribution bullets (iff
  rule + reason + three FR3 cases as sub-bullets; trailer form + earlier spellings conformant + no
  rewrite; no degree, three reasons; principle, stricter only). FR7 is the first three Acceptable Use
  bullets; the fourth only cites secrets and "What Not to Delegate". No vendor is named anywhere in
  the file (AC10, FR6). `git-conventions.md`'s literal trailer block is replaced by a one-line
  pointer to "Attribution"; `git grep 'Co-Authored-By: Claude'` outside `.tickets/` → no hits (run).
  `companies/_template.md` §2 gains *Sanctioned uses* and *Attribution policy — stricter only*.
- **Core (FR10) and its byte budget.** One AI Workflow bullet (`ai-use-conventions.md` →
  "Attribution") and one *AI & tooling* index line. That added ~290 bytes; `README.md` *Working on the
  conventions themselves* holds the core at or under its count, so it was recovered by
  meaning-preserving compression elsewhere in the core: the commit-freely bullet's reasoning, the push
  bullet's "sync" and deploy-trigger clauses, the enforcement bullet's grep sentence, the TDD bullet's
  "A principle, so", the stage-files and stop-what-you-started bullets, the lifecycle paragraph and
  the opening line. Result 18,582 bytes against 18,585 at claim (run). Verify should read that diff
  (`git show c57e94b -- CONVENTIONS_CORE.md`) for a lost meaning, as the 0010 bounce shows the risk.
- **Checks (AC11), run after the commit:** `check-machine-specifics`, `check-commit-identity`,
  `check-core-drift` exit 0; all six `*.test.sh` exit 0. `check-convention-links` **exits 1 with 2
  unresolved**, down from 17+ — every `ai-use-conventions.md` reference now resolves. The 2 are
  `ai-building-conventions/CONVENTIONS_COR.md` quoted in **0006** (line 248, QA evidence, `next:
  verify`, `status: waiting`, unheld) and **0017** (line 195, `done`) — a deliberate mutation quoted as
  evidence, present before this change (0017's own notes record it at `34c6efe~1`). Neither item is
  this ticket's to edit, so AC11's "each exits green" is **not met literally**; the red is not this
  change's. Parked in `FINDINGS.md` (`2a9c1db`) as still needing a row.
- **AC3/AC10, reasoned:** the copyright sentence says "unsettled question" and "takes no position on
  what the law is"; nothing names an employer, client, or internal tool.
- **Verify 2026-11-14 (token 6561) — FAIL on AC11 only; stale contract, back to `queue`.**
  AC1–AC10 pass on this round's own evidence (*QA evidence*). AC11 reads "each exits green", and
  `scripts/check-convention-links.sh` exits 1 with `3 unresolved reference(s)`, every one a workspace path to the core's
  filename with its final `E` dropped, quoted as prose in a ticket file:
  0006 (introduced `48bd45a`, 14:56:36), 0017 (`9a45196`, 15:15:56) and **this item's own build
  note** (`9434d2e`, its *Checks (AC11)* bullet).
  The design pass's reachability claim (*Detector run on paper*, `b7aca12`, 14:56:16) was true when
  written; 0006's and 0017's evidence commits landed after it, so the AC as written now requires
  editing two items this ticket does not own, one of them `done`. Neither pass nor fail is honest
  against that wording, so the contract goes back to `queue` to re-scope AC11 — not re-specified
  here. **Constraint for the re-entry, whatever the new scope:** this item's own prose must not add
  an unresolved reference; `9434d2e` did, so its quoted path is reworded so the links check no longer
  counts it, and nothing else in the conventions changes. The underlying checker behaviour is
  already parked (`FINDINGS.md`, 2026-11-14, develop 0010/0011/0015 gate).
- **2026-11-14 queue (sprint run-20261109T000911Z) — routed to `verify`, `blocked_by: ["0018"]`.**
  The code at `df1ac00` is right and stays: AC1–AC10 passed verify on their own evidence, and
  AC11's red is the links check counting quoted paths in `.tickets/` prose, not a broken
  convention reference. **Decision (the owner's, relayed by the supervisor):** fix the checker so it
  stops scanning `.tickets/` — ticket prose quotes paths as evidence, not as references — in 0018,
  with a regression test, ranked first; then re-verify this item against its unchanged AC11.
  **Reason:** the AC was unreachable as worded only because the check read prose this ticket does
  not own; fixing the check makes the existing wording reachable without narrowing it. No
  acceptance criterion changed and none is un-ticked (none was ticked); `ac_digest` unchanged.
  The re-entry constraint above — reword this item's own quoted path — is moot once 0018 lands,
  since the check no longer reads this file. Third exit (`verify`, not `develop`): no FR gains code.
- **Verify 2026-11-14 (token 3e79, sprint run-20261109T000911Z) — not closed; the red belongs
  to 0014, so the row stays at `verify`.** 0018 landed: `scripts/check-convention-links.sh` now
  exits 0. AC11 still fails as written, because `scripts/check-core-drift.sh` **exits 1**:
  `` `git-conventions.md` was committed more recently than CONVENTIONS_CORE.md — the core may be
  stale ``. The newer commit is `40ebc1c` (0014, 15:35:28), not this item's `c57e94b` (15:19:37):
  the core's `229d0b8` (15:23:42) post-dates `c57e94b`, so this change was drift-clean. 0014's notes
  record this drift and defer the core-touch decision to its FR7 session. That makes it a red no
  ticket in this gate owns. It closes nothing here. No AC is stale and no code is owed. The row waits
  at `verify` for 0014 to clear it. The other three checks and the unit suite are green.
- **Verify 2026-11-14 (token 984d, sprint run-20261109T000911Z) — PASS, closed.** 0014's
  `1912cfa` cleared the drift red, so all four AC11 checks now exit 0. AC1–AC11 were re-checked
  from this round's own evidence and the mutations were re-run (*QA evidence*). One mutation
  first read green because of the scratch copy's location. That is a checker gap, parked in
  `FINDINGS.md` (`45d6b4d`), and it does not affect this ticket.

## QA evidence

### Verify 2026-11-14 (token 984d, sprint run-20261109T000911Z) — PASS

Conventions: `.` (repo root, `config.yml` `conventions.path`)
Level: `verify` (frontmatter; QA plan agrees). Commands run, verbatim:
`for s in check-convention-links check-machine-specifics check-commit-identity check-core-drift; do scripts/$s.sh >/dev/null 2>&1; echo "$s exit $?"; done`
→ all four `exit 0`. `./next --ac-digest 0011 --check` → `0011: ac_digest matches`. HEAD `bbac82c`.
Tree at Step 2: clean, so the dirty set is empty and the verdict is not advisory.

Clause table: the token-6561 table above is reused, and none of its rows were omitted.

| AC | Evidence (paths) | Mutation (restored; control green) | Result |
|---|---|---|---|
| AC1 | `ai-use-conventions.md` *Attribution* bullet 1, sentence 2: "The reason is provenance and honest attribution" | — (read) | pass |
| AC2 | same bullet's sub-bullets: end-to-end → trailer; review only → no trailer; reformat → trailer | — (read) | pass |
| AC3 | "an unsettled question, and this rule takes no position on what the law is", read by hand; no claim about the law | — (judgement) | pass |
| AC4 | bullet 4 "This is a principle … may not remove or weaken it"; bullet 3 degree not recorded, three reasons | — (read) | pass |
| AC5 | bullet 2: the form `Co-Authored-By: <assistant name> <its noreply address>`; earlier spellings conformant; history never rewritten | — (read) | pass |
| AC6 | *Acceptable Use* bullets 1–3 are the FR7 rules; bullet 2 cites `data-privacy-conventions.md` and `security-conventions.md` and does not restate them | — (read) | pass |
| AC7 | `git-conventions.md:22` is the pointer; `git grep -n 'Co-Authored-By: Claude' -- ':!.tickets'` exit 1 | append the literal → 1 hit | pass |
| AC8 | `companies/_template.md` §2: *Sanctioned uses*, *Attribution policy — stricter only* | delete *Sanctioned uses* → 0 | pass |
| AC9 | `CONVENTIONS_CORE.md:73` bullet cites `ai-use-conventions.md`; `:180` index entry under AI & tooling, trigger "(attribution, acceptable use)" | delete the `:73` bullet → refs 2→1 | pass |
| AC10 | `git show c57e94b` added lines scanned for vendor, employer and client names → none; read by hand, nothing company-specific | — (judgement) | pass |
| AC11 | all four scripts exit 0 | move the file out of the tree under a non-`.md` name → links `5 unresolved reference(s)`, exit 1; plant a home path → machine-specifics exit 1. Commit-identity and drift read commit metadata, so they were not mutated without a commit | pass |
| NFR Privacy | egress cited, not restated; no company policy | prose only | holds, unguarded |
| NFR Security | cites least-privilege and secrets | prose only | holds, unguarded |
| NFR Documentation | cites rather than restates; reasoning in the same change | prose only | holds, unguarded |
| NFR Deprecation | "earlier spelling remain conformant … never rewritten" | prose only | holds, unguarded |

The first links mutation put the scratch copy at `.tickets/runs/0011.orig/ai-use-conventions.md`,
and the check read **green**. That was a mutation that never landed, because the checker's
existence list includes `.tickets/`. Re-run with a non-`.md` name, it reads red as shown above.
Parked as `FINDINGS.md` `45d6b4d`.

### Verify 2026-11-14 (token 3e79) — not closed: unattributed red (0014)

Conventions: `.` (repo root, `config.yml` `conventions.path`)
Level: `verify` (frontmatter; QA plan agrees). Commands run, verbatim:
`for s in check-convention-links check-core-drift check-commit-identity check-machine-specifics; do scripts/$s.sh; done`
and `for t in scripts/*.test.sh hooks/*.test.sh; do "$t"; done`.
`./next --ac-digest 0011 --check` → `0011: ac_digest matches`. Tree at Step 2: clean.

| Check | Result |
|---|---|
| `check-convention-links.sh` | exit 0, `All convention links resolve.` |
| `check-core-drift.sh` | **exit 1**, `git-conventions.md` newer than the core: `40ebc1c` (0014) after `229d0b8` |
| `check-commit-identity.sh` | exit 0, `No new violations.` |
| `check-machine-specifics.sh` | exit 0 |
| unit suite (8 files) | all exit 0: 8, 18, 4, 11, 6, 33, 19, 11 passed, 0 failed |
| AC11 | **fail as written**: drift is red, caused by 0014 and not by this change |
| AC1–AC10 | not re-ticked this round; the next pass re-checks them all anyway |

### Verify 2026-11-14 (token 6561) — FAIL (AC11)

Conventions: `.` (repo root, `config.yml` `conventions.path`)
Level: `verify` (frontmatter; QA plan agrees). Commands run, verbatim:
`for t in scripts/*.test.sh hooks/*.test.sh; do "$t"; echo "$t exit $?"; done` — all seven exit 0;
`scripts/check-machine-specifics.sh`, `scripts/check-commit-identity.sh`, `scripts/check-core-drift.sh` — exit 0;
`scripts/check-convention-links.sh` — exit 1, `3 unresolved reference(s)`.
`./next --ac-digest 0011 --check` → `0011: ac_digest matches`. Tree at Step 2: clean.

Clause table (AC → clause → guard):
- AC1 attribution rule / reason (provenance and honest attribution) / at the point of the rule → first Attribution bullet, sentence 2.
- AC2 three FR3 cases / each answered, matching → sub-bullets: end-to-end → trailer; review only → no trailer; reformat → trailer.
- AC3 copyright / stated unsettled / asserts nothing about the law → "an unsettled question, and this rule takes no position on what the law is".
- AC4 principle / company may tighten not remove / degree not recorded / and why → bullets 3 and 4 (three reasons given).
- AC5 trailer as a form / earlier spellings conformant / history not rewritten → bullet 2.
- AC6 three FR7 rules / cites security and privacy rather than restating → Acceptable Use bullets 1–3; cites `data-privacy-conventions.md` → "Redact Before Data Leaves Your Boundary", `security-conventions.md` → "Production Access Is Least-Privilege", "Secrets Never Touch the Repo" (all headings exist, grepped).
- AC7 co-authorship is a pointer / literal rule gone → `git-conventions.md:22`; `git grep 'Co-Authored-By: Claude' -- ':!.tickets'` exit 1 (no hits).
- AC8 §2 sanctioned-uses slot / stricter-only attribution slot → `companies/_template.md` §2, last two bullets.
- AC9 AI Workflow attribution bullet citing the file / index line with trigger → `CONVENTIONS_CORE.md:73`, `:180`.
- AC10 no employer/client/policy/internal tooling; no vendor as required value → read by hand; `grep -i 'claude|anthropic|openai' ai-use-conventions.md` → no hits.
- AC11 four checks / each exits green → links check exit 1.

| AC | Evidence | Mutation (restored by path, control green) | Result |
|---|---|---|---|
| AC1 | read | — (judgement) | pass |
| AC2 | read | — (judgement) | pass |
| AC3 | read by hand | — (judgement) | pass |
| AC4 | read | — (judgement) | pass |
| AC5 | read | — (judgement) | pass |
| AC6 | read; anchors grepped | — (judgement) | pass |
| AC7 | `git grep` no hits | append literal trailer to `git-conventions.md` → 1 hit | pass |
| AC8 | read | delete *Sanctioned uses* line → 0 hits | pass |
| AC9 | grep | delete core lines naming the file → 0 hits | pass |
| AC10 | read by hand; vendor grep empty | — (judgement) | pass |
| AC11 | machine-specifics 0, commit-identity 0, core-drift 0; **links exit 1**: the core's name minus its final `E`, quoted in items 0006, 0011, 0017 | delete `ai-use-conventions.md` → 32 `ai-use-conventions.md` refs unresolved; restored → 0 | **fail** (contract unreachable as worded; see Notes) |
| NFR Privacy | egress cited, not restated; no company policy | prose only | holds, unguarded |
| NFR Security | cites least-privilege and secrets sections | prose only | holds, unguarded |
| NFR Documentation | cites, reasons in same change | prose only | holds, unguarded |
| NFR Deprecation | "earlier spelling remain conformant … never rewritten" | prose only | holds, unguarded |
| Always-on | `git show c57e94b -- CONVENTIONS_CORE.md` read: compressions keep each rule; only the commit-freely bullet's "audit trail" clause of reasoning dropped | — | holds |

Advisory: dirty set at Step 2 empty → not advisory.
