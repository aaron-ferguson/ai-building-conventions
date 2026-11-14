---
id: "0012"
title: Decide whether TDD keeps its "no exceptions" framing
type: chore
next: verify
status: in-progress
qa_level: verify
size: s
created: 2026-08-26
source: external:email-2026-08-14-bozidar
parent:
blocked_by: []
relates: ["0005"]
expects:
  - CONVENTIONS_CORE.md
  - testing-conventions.md
claimed_by: "fdfa"
claimed_at: 2026-11-14T21:57:58Z
touches:
ac_digest: AC1=2bf17bdc AC2=5876a792 AC3=ee63b2a8 AC4=259b2231 AC5=4ad3d873 AC6=daa50d49 AC7=6f398741
---

## Problem

`CONVENTIONS_CORE.md` states *"TDD always: write the test first → confirm red → implement → confirm
green → commit. No exceptions."* `testing-conventions.md:9` is marginally softer — *"No exceptions
for functional changes"* — and the two do not say quite the same thing.

The reviewer, who opened by naming the principle/preference split as the best thing in the repo,
flagged this as the place it is not applied:

> "Then I saw 'TDD always, no exceptions.' It is stated there without the wiggle room and is a
> thing that both developers as well as Agents will skip the most. Perhaps consider making TDD a
> strong default with room for exceptions."
> — email thread *AI Building Conventions*, 2026-08-14

The argument is not that TDD is wrong. It is that an absolute rule which is in practice
routinely skipped costs more than a strong default with stated exceptions, because the gap between
what the document says and what happens teaches the reader that the document is aspirational — and
that lesson generalises to the rules where it would be expensive.

**This is a deliberate stance in the repo, not an oversight**, which is why it is queued as a
decision and not a fix. `CONVENTIONS_CORE.md` names TDD explicitly as a principle, and its
calibration section states the design: *"the default written down is the thorough, more-protective
one"*, and *"scaling down is a decision that gets written into the project's CLAUDE.md — never a
default, and never something that happens by drift or under time pressure."* Read that way, the
existing rule already has the escape hatch the reviewer is asking for; it just requires the
skipping to be *declared* rather than silent. Whether that is sufficient is the question.

## Functional requirements

Decided 2026-11-08 — option 3, extended by a fact the question missed (see *Notes & decisions*).

- FR1 — `CONVENTIONS_CORE.md` and `testing-conventions.md` state the same rule in the same terms:
  TDD applies to every **functional change**, and the core drops its unscoped "No exceptions".
- FR2 — At both places the rule is stated, the one existing exemption is named and cited: prototype
  code, only while it stays a prototype (`discovery-conventions.md` → "A Prototype Is Built to Be
  Thrown Away"). No other exemption is added.
- FR3 — At both places, the rule says a project cannot scale it down in its `CLAUDE.md`, because it
  is a principle — so a reader meets the absence of an escape hatch at the rule, not 60 lines later.
- FR4 — TDD stays named in the core's list of principles; the calibration lines ("Scaling down never
  touches a principle") are unchanged. Whichever way 0005 lands, TDD's standing is explicit.
- FR5 — The decision and its reasoning are recorded in *Notes & decisions*.

## Non-functional requirements

| Dimension | Requirement for this item | Convention |
|---|---|---|
| Documentation | The reasoning lands with the change, and the two files stop disagreeing | `documentation-conventions.md` |
| Performance | Whatever is added is added to the always-loaded core; an exception list is exactly the kind of growth `CONVENTIONS_CORE.md` warns about paying rent for | `CONVENTIONS_CORE.md`, "Every rule pays rent in context" |

## Acceptance criteria

- [ ] AC1 — Given `CONVENTIONS_CORE.md` and `testing-conventions.md`, when the TDD rule is read in
      each, then both scope it to functional changes and neither says an unqualified "No exceptions".
- [ ] AC2 — Given the TDD bullet in the core, when read by someone who reads nothing else, then it
      names the prototype exemption with a citation of `discovery-conventions.md` and says a project
      cannot scale the rule down.
- [ ] AC3 — Given the TDD bullet in `testing-conventions.md` → "Philosophy", when read, then it
      carries the same exemption and the same no-scale-down statement as the core.
- [ ] AC4 — Given the core after the change, when the principles list and the calibration section
      are read, then TDD is still named a principle and "Scaling down never touches a principle" is
      unchanged.
- [ ] AC5 — Given the decision, when *Notes & decisions* is read, then it records which option was
      chosen and what was weighed.
- [ ] AC6 — Given the core before and after, when byte counts are compared, then the file has not
      grown by more than 400 bytes.
- [ ] AC7 — Given the change, when `scripts/check-convention-links.sh` runs, then no unresolved
      reference is reported from `CONVENTIONS_CORE.md` or `testing-conventions.md`.

## QA plan

- **Level:** verify — prose, no runner.
- **Why this level:** nothing executes.
- **Specific checks:** `grep -n 'TDD' CONVENTIONS_CORE.md testing-conventions.md` and a read of
  both hits side by side for AC1–AC3; `grep -n 'Principles\|Scaling down' CONVENTIONS_CORE.md`
  for AC4; `wc -c CONVENTIONS_CORE.md` against the pre-change 18,435 bytes (measured 2026-11-08)
  for AC6; the links script for AC7.

## Out of scope

- **Changing the TDD cycle itself** — red, implement, green, commit is not in question.
- The wider labelling default, which is 0005. This item settles one rule's standing; that one
  settles how standing is expressed across the suite.

## Notes & decisions

- **Queued as a decision, not a fix, on purpose.** The reviewer is arguing against a considered
  position, and the repo's calibration section is a real answer to him — it may simply not be
  visible from where the rule is stated. An agent should not resolve this by quietly softening a
  rule the author deliberately made absolute.

- **Decided 2026-11-08 (`/design`): option 3 — keep TDD a principle, reconcile the wording to
  "every functional change", and state the real exemption and the no-scale-down rule at the rule.**
- **The question's premise was wrong, and that decided it.** The Problem section says the
  calibration section is an escape hatch a project can use by declaring a scale-down. It is not:
  `CONVENTIONS_CORE.md:105` says *"Scaling down never touches a principle"* and line 97 names TDD
  a principle. So option 1 ("make the escape hatch visible") would advertise a mechanism the core
  forbids for this rule. The honest statement at the point of the rule is that a project *cannot*
  scale TDD down.
- **The exemption the reviewer asked for already exists, in a file the core never points to from
  the rule:** `discovery-conventions.md:59` exempts prototype code from TDD "only for as long as it
  stays a prototype". The core's "No exceptions" therefore contradicted two files, not one. Naming
  that exemption at the rule is what answers the reviewer — room for the throwaway case, stated and
  bounded — without inventing a list.
- **Option 2 rejected.** Its three candidates collapse into what exists: "spike code" is the
  prototype exemption; "a change with no functional surface" is the functional-change scope; "a
  one-line config change" either changes behaviour (and is functional) or does not (and is out of
  scope) — as a separate entry it is only the path of least resistance the question warned of.
- **Evidence, as far as it was reachable (2026-11-08):** in this repo, 6 of 6 commits since
  2026-08-01 that changed a non-test script under `scripts/` also touched its `*.test.sh`; prose
  edits carry no test, which the core requires (a test that greps prose is not a check). Observed
  practice matches "every functional change" and contradicts the unscoped "No exceptions". Another
  project's history was not inspected — the claim is about this repo only.
- **Trade-off accepted:** "functional change" is left to the reader's judgment rather than
  defined; a definition would cost core bytes and invite the same lawyering an exception list does.
- **0005:** consistent with any of its options — FR4 keeps TDD explicitly named a principle.
- **Criteria accounting:** FR1 and FR3 (old) confirmed — now FR1 and FR5; FR2 changed from "the
  departure mechanism" to the named exemption plus no-scale-down (FR2, FR3); FR4 added. AC1, AC3,
  AC4 confirmed (now AC1, AC5, AC6); AC2 changed and split into AC2/AC3; AC4 and AC7 added.
- **AC7 is scoped to the two edited files on purpose:** at decision time (2026-11-08) the links
  script already exited 1 with 4 unresolved references, all from item 0010 naming a file that item
  is to create. "Exits green" would have bounced this row on another row's state.
- **Built 2026-11-08 (`develop`, token 928b, commit `3f8c0a7`).** Core bullet now: *"TDD for every
  functional change: … A principle, so no project scales it down; the one exemption is a prototype,
  while it stays one (`discovery-conventions.md` → "A Prototype Is Built to Be Thrown Away",
  `testing-conventions.md` → "Philosophy")."* `testing-conventions.md` → *Philosophy* carries the
  same scope, exemption and no-scale-down sentence. Principles list (`:96`) and "Scaling down never
  touches a principle" (`:104`) unchanged (grepped, run).
- **One edit beyond the TDD bullet, named so verify can judge it:** the core's opening line read
  *"Essential rules for every session. No exceptions."* — a second unqualified "No exceptions" in
  the core, contradicting this decision's scoping and 0005's marked preferences (built earlier this
  session). Removed; the sentence is otherwise unchanged.
- **Bytes, run:** `wc -c CONVENTIONS_CORE.md` = 18,584. Against AC6's 18,435 baseline: +149, inside
  the 400 allowance. **But** `README.md`'s editing rule ("keep the core at or under its current
  byte count") measured against the count this ticket found — 18,423, after 0005 and 0010 in the
  same session — is exceeded by 161. AC6 is the ticket's explicit budget for this change and was
  followed; the README rule was not recovered by further unrelated compression, which would have
  been edits outside this ticket's scope. The author may want that conflict settled.
- **Checks, run:** `check-machine-specifics`, `check-commit-identity`, `check-core-drift` exit 0.
  `check-convention-links` reports 7 unresolved, none from `CONVENTIONS_CORE.md` or
  `testing-conventions.md` (AC7); all are in `.tickets/` naming `ai-use-conventions.md`, one of them
  added by this session's 0010 notes.

## QA evidence

Conventions: `.` (repo root, `config.yml` `conventions.path`)
Level: `verify` (frontmatter; QA plan agrees). Unit suite per file, same session:
`for t in scripts/*.test.sh hooks/*.test.sh; do "$t"; done` — all six exit 0.
`./next --ac-digest 0012 --check` → `0012: ac_digest matches`. Tree at Step 2: clean; at verdict: clean.
Verified 2026-11-14 (token fdfa).

| AC | How checked | Result |
|---|---|---|
| AC1 | `grep -n -i 'no exceptions' CONVENTIONS_CORE.md testing-conventions.md` → no hits; `CONVENTIONS_CORE.md:37` and `testing-conventions.md:9` both open "TDD for every functional change". Mutation (scratch copy): restore "TDD always:" and the opening "No exceptions." → `functional=0 noexc=1` | pass |
| AC2 | Read core bullet `:37`: "A principle, so no project scales it down; the one exemption is a prototype, while it stays one (`discovery-conventions.md` → "A Prototype Is Built to Be Thrown Away", …)" | pass |
| AC3 | Read `testing-conventions.md:9`: same scope, "a project cannot scale it down in its `CLAUDE.md`", same prototype exemption and citation | pass |
| AC4 | `CONVENTIONS_CORE.md:96` lists TDD among Principles; the full "Scaling down never touches a principle." line matches byte-for-byte at `3f8c0a7^` and HEAD (`grep -c` 1 and 1) | pass |
| AC5 | *Notes & decisions*: option 3 chosen, premise misreading recorded, options 1 and 2 rejected with reasons | pass |
| AC6 | `wc -c`: `3f8c0a7^` 18423 → `3f8c0a7` 18584, +161 ≤ 400 (+149 against the 18,435 the QA plan names) | pass |
| AC7 | `check-convention-links.sh` lines `from CONVENTIONS_CORE.md` / `from testing-conventions.md` → 0; its 8 unresolved are all in `.tickets/` | pass |
| NFR Documentation | Reasoning in Notes, both files now agree (AC1/AC3) | holds; unguarded (prose) |
| NFR Performance | +161 bytes, no exception list added | holds; byte cap unguarded (FINDINGS 2026-11-08) |

Extra edit (opening "No exceptions." removed) judged in scope: it is the unqualified phrase AC1 forbids.
Not this ticket's: `CONVENTIONS_CORE.md:71` fused bullet is `281aa3e` (0010), sent back there.

