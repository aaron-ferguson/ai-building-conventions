---
id: "0005"
title: Fix the default that makes every unlabeled rule non-negotiable
type: bug
next:
status: done
qa_level: verify
size: s
created: 2026-08-26
source: external:email-2026-08-14-bozidar
parent:
blocked_by: ["0018"]
relates: ["0003", "0012"]
expects:
  - CONVENTIONS_CORE.md
  - README.md
  - coding-conventions.md
claimed_by:
claimed_at:
touches:
ac_digest: AC1=b30e0bf7 AC2=b7e09f36 AC3=3908c1a9 AC4=df35978b AC5=46338524 AC6=31e31fcf AC7=65e80fe8 AC8=5e647bb8 AC9=88781c4c
closed: 2026-11-15
---

## Problem

`CONVENTIONS_CORE.md` splits every rule into two kinds — **principles**, which no project may
override, and **preferences**, which a project or company profile may. The reviewer named this
split as the best thing in the repo. Then it states the default (verified 2026-08-26,
`CONVENTIONS_CORE.md`, *Profiles & How Overrides Work*):

> "When a rule is an overridable preference, its file says so explicitly; assume everything else is
> a principle."

Labelling is opt-in for preferences only, so the unlabeled majority is silently non-negotiable.
That sweeps in rules nobody would defend as inviolable — *max 2 levels of nesting*, *functions are
verbs*, *no clever one-liners*, *files are named for what they do* — and gives them the same
standing as *validate all external input server-side* and *secrets never appear in source*.

> "The default for unlabeled rules is backwards. In core we have preference will be marked as such
> and all else falls under principle but then there is a myriad of things that are unlabeled (e.g.
> two-levels nesting max, no abbreviations…) so under the stated default all of them are technically
> non-negotiable and cannot be overridden which is unlikely a good choice."
> — email thread *AI Building Conventions*, 2026-08-14 (attributed there to Claude)

Two costs, and the second is the one that matters. An agent reading the default refuses a
reasonable project-level override of a style rule. And a document where everything is
non-negotiable trains the reader that nothing is — which spends the credibility that makes the
genuine principles hold.

## Functional requirements

Decided 2026-11-08 (`/design`): **keep principle-by-default; label the preferences at the rule.**
See *Notes & decisions*.

- FR1 — `CONVENTIONS_CORE.md`, *Profiles & How Overrides Work*, states in one sentence that an
  **unmarked rule is a principle** and that a preference is marked wherever it is stated — the
  core's own restatements included.
- FR2 — `coding-conventions.md` Tier 1 replaces *"These rules have no exceptions"* with a line
  that separates *when* a rule applies (the tier) from *who may override it* (its standing):
  Tier 1 rules always apply; those marked **preference** may be overridden only in a project's
  `CLAUDE.md` or a company profile, never ad hoc.
- FR3 — Exactly this set is marked **preference** in the body of its section in
  `coding-conventions.md` (never in the heading — the headings are anchors the core and other
  repos cite, and `scripts/check-core-drift.sh` resolves them):
  1. *Naming* — the verb form for functions, and the abbreviation allowance. *"Name things
     exactly what they are"* and *"Files are named for what they do"* stay principles.
  2. *File & Directory Naming* — the whole case scheme.
  3. *Explicit Over Implicit* — *"No clever one-liners"* only; magic values and obvious side
     effects stay principles.
  4. *Shallow Nesting* — the section, with 2 levels as the default.
- FR4 — The `CONVENTIONS_CORE.md` *Code* bullets that restate an FR3 rule mark that part as a
  preference, so the always-loaded copy is not read as a principle by omission.
- FR5 — `README.md`, *Working on the conventions themselves*, replaces its "when adding a rule"
  bullet: classify by the core's test (correctness or safety → principle; consistency, where
  reasonable choices differ → preference); mark a preference in the rule's body and in any core
  restatement, never in a heading; **when unsure, leave it a principle**, because a wrong principle
  costs an argument and a wrong preference costs a safeguard nobody notices is gone. That clause
  is where the reasoning is recorded for the next person who hits it.
- FR6 — `CONVENTIONS_CORE.md` stays at or under its byte count before this change (18,435 bytes,
  measured 2026-11-08), per `README.md`'s rule for editing the core.

## Non-functional requirements

| Dimension | Requirement for this item | Convention |
|---|---|---|
| Documentation | The decision and its reasoning land in the same change as the edit, per the repo's own "document what you learned in the same change" rule | `documentation-conventions.md` |
| Performance | The core's marker is short and the file does not grow (FR6), because `CONVENTIONS_CORE.md` is loaded into every session in every project | `CONVENTIONS_CORE.md`, "Every rule pays rent in context" |

## Acceptance criteria

- [x] AC1 — Given `CONVENTIONS_CORE.md`, when the overrides section is read, then one sentence says an unmarked rule is a principle and a preference is marked wherever it is stated, with no forward reference.
- [x] AC2 — Given `coding-conventions.md`, when the *Naming*, *File & Directory Naming*, *Explicit Over Implicit* and *Shallow Nesting* sections are read, then exactly the FR3 parts carry the word **preference** in their body, and no other Tier 1 section's body does — the FR2 opening line and the existing *Immutability Preference* heading, which names a tendency rather than a standing, excepted.
- [x] AC3 — Given the FR3 headings, when `scripts/check-core-drift.sh` and `scripts/check-convention-links.sh` run, then both pass and no heading text changed.
- [x] AC4 — Given `coding-conventions.md` Tier 1's opening, when it is read, then it no longer says the rules have no exceptions and it says marked preferences are overridden only in a project's `CLAUDE.md` or a company profile.
- [x] AC5 — Given the `CONVENTIONS_CORE.md` *Code* bullets for naming, one-liners and nesting, when read, then each FR3 rule they restate is marked as a preference and the parts FR3 keeps as principles are not.
- [x] AC6 — Given `README.md`'s rule-adding bullet, when it is read, then it gives the classification test, says where the mark goes and never in a heading, and says an unsure rule stays a principle, with the reason.
- [x] AC7 — Given `CONVENTIONS_CORE.md`'s calibration paragraph, when it is read alongside the new default, then the two do not contradict each other.
- [x] AC8 — Given the security, testing, privacy and accessibility rules in `CONVENTIONS_CORE.md`, when each is read under the new default, then each is still non-overridable.
- [x] AC9 — Given `CONVENTIONS_CORE.md` after the change, when its size is measured with `wc -c`, then it is at most 18,435 bytes.

## QA plan

- **Level:** verify — prose only, no runner applies.
- **Why this level:** there is nothing to execute; the assertions are greps, a byte count and a read.
- **Specific checks:** `grep -n -i preference coding-conventions.md` and read each hit against the
  FR3 list (AC2); `git diff` the headings of `coding-conventions.md` to confirm none changed (AC3);
  `wc -c CONVENTIONS_CORE.md` (AC9); run `scripts/check-convention-links.sh`,
  `scripts/check-core-drift.sh`, `scripts/check-commit-identity.sh`,
  `scripts/check-machine-specifics.sh`. Read AC7 and AC8 by hand — "do these paragraphs contradict"
  is not greppable.

## Out of scope

- **Re-deciding which specific rules are principles.** This item fixes the *default* and labels
  what the default changes. An argument about one rule's standing is its own ticket — TDD's is
  0012, and it is deliberately separate so this one does not become a referendum.
- Anything about company-profile precedence, which is orthogonal and already stated.

## Notes & decisions

- **Why the failure directions are asymmetric**, and why the design step should weigh them rather
  than counting rules: an over-strict default costs an argument, and a too-loose default costs a
  principle nobody notices was dropped. That asymmetry is the reason option 2 exists despite being
  the most work.

- **Decided 2026-11-08 (`/design`): keep principle-by-default; label preferences at the rule.**
  None of the ticket's three options, though nearest option 3, with the scope moved from the
  file to the rule. What settled it was a grep over the suite (2026-11-08), not reasoning: nearly
  every file *already* states its split, usually in a closing line — `git-conventions.md:58`,
  `incident-conventions.md:245`, `infrastructure-conventions.md:21,77`,
  `migration-conventions.md:99`, `progressive-delivery-conventions.md:179`,
  `product-definition-conventions.md:76`, `design-conventions.md:89`, `ui-conventions.md:12,34`,
  `api-conventions.md:19`, `environment-conventions.md:147`. The unlabeled style rules the
  reviewer named all live in **one place**, `coding-conventions.md` Tier 1, whose opening line
  *"These rules have no exceptions"* states the over-strict default outright. The default was not
  wrong; one file never applied the split.
- **Rejected — option 1, invert the default.** Every unmarked rule in `security-conventions.md`,
  `data-privacy-conventions.md` and the rest would become overridable on the day of the edit,
  which is exactly AC8's failure, in the costly direction the asymmetry note above names. It would
  also contradict *"Scaling down never touches a principle"*, which assumes principles are the
  safe default.
- **Rejected — option 2, a label on every rule plus a checker.** The checker would need to know
  what counts as *a rule* in prose bullets, which nothing mechanical can say — it would grep
  words, which the core rules out as enforcement. And a marker on every core bullet breaks the
  core's byte budget (FR6) to buy labels on ~90% of rules that are already correct by default.
- **Rejected — option 3 as written, default by kind of file.** `coding-conventions.md` holds
  fail-loudly, types and YAGNI — named principles in the core — beside nesting depth and naming
  form. No per-file default is right for it.
- **Accepted cost:** the default still fails silently in one direction — a style rule added
  without a mark is non-negotiable until someone objects. That is the cheap direction (an
  argument), and FR5 puts the classification test at the place a rule gets written.
- **Where this departs from the reviewer:** *"Files are named for what they do"* stays a
  principle — it is *"name things exactly what they are"* applied to files; only the case scheme
  is a preference. Every Tier 1 rule FR3 does not list (CQS, immutability, comments-explain-why,
  single responsibility) keeps its current standing; an argument about one of them is its own
  ticket, per *Out of scope*.
- **Accounting against the pre-design criteria:** AC1 confirmed and sharpened (core restatements
  included); AC2 changed into FR3's named list (old AC2 had no list to count against); AC3 changed
  into AC6 with the classification test and the heading rule added; AC4 → AC7 and AC5 → AC8,
  unchanged. Added: AC3 (heading anchors), AC4 (Tier 1 opening), AC5 (core marks), AC9 (bytes).
- **Facts re-verified 2026-11-08:** the quote in *Problem* has drifted — the core now reads
  *"A file says explicitly when a rule is a preference; assume principle otherwise"*
  (`CONVENTIONS_CORE.md:100`), same meaning. The calibration line is now *"Each file writes the
  thorough, protective default"* (`:102`). `CONVENTIONS_CORE.md` was 18,435 bytes.
  `scripts/check-core-drift.sh` has no size check — FR6 rests on `README.md`'s prose rule only.
  `companies/_template.md:34-37` and `collaboration-modes.md` need no change: both already state
  precedence for preferences and that principles cannot be overridden.
- **Built 2026-11-08 (`develop`, token c45a, commit `b3df98e`).** Run, not reasoned:
  `wc -c CONVENTIONS_CORE.md` = 18,425 (budget 18,435). Adding the three core marks and the
  FR1 sentence grew the core by 35 bytes; the budget was recovered by compressing three
  restatements *without changing their meaning*: the nesting bullet ("use early-return guards
  or named functions"), the preferences line ("picks an overridable **default**"), and the
  business-decision-record bullet ("If none was given, ask once; if still none, record it
  without one and never invent it"). The last is outside this ticket's FRs — named so verify can
  judge it rather than meet it in the diff.
- **Mark form:** `**Preference:**` leading the bullet in `coding-conventions.md`, and a body line
  under *File & Directory Naming* and *Shallow Nesting* covering the whole section; `Preference:`
  inside the core sentence. *Naming* was reordered so the principle bullets ("exactly what they
  are", "files for what they do") sit above the two marked ones. No heading changed
  (`git diff -U0 coding-conventions.md | grep '^[-+]#'` empty, run).
- **AC7 read:** calibration says each file writes the protective default and scaling down never
  touches a principle; the new sentence keeps principles as the unmarked default, so the two
  agree. Not edited. **AC8:** no security/testing/privacy/accessibility bullet in the core gained
  a mark.
- **Pre-existing red, not this ticket's:** `scripts/check-convention-links.sh` exits 1 with 11
  unresolved references, every one inside `.tickets/` (`FINDINGS.md`, items 0010, 0011, 0016)
  naming the not-yet-created `agent-session-conventions.md` / `ai-use-conventions.md`. This
  ticket touched none of those files, and the tree was clean (`git status --porcelain` empty)
  before the edit. AC3's links half therefore reads red on the baseline; `check-core-drift.sh`
  passes. Already parked in `FINDINGS.md` (2026-11-09, design 0006); it still needs a row.

- **Verify 2026-11-14 (token 1789) — handed to `queue`: AC3 is a stale contract.** AC3 requires
  `scripts/check-convention-links.sh` to *pass*; it exits 1 with `8 unresolved reference(s)`, every
  one `ai-use-conventions.md` named from `.tickets/` prose (FINDINGS.md, items 0005, 0006, 0010,
  0011, 0012, 0016) — none in a convention file, none introduced by `b3df98e`, and it was red at
  `b3df98e` too (11). The checker scans `.tickets/` (FINDINGS.md 2026-11-08 entry), so "passes over
  the tree" is unreachable until 0011's file lands; 0010 (AC9) and 0012 (AC7) were scoped to
  references the change introduces for exactly this reason. **Constraint for re-specification:**
  scope AC3's links half to references this change introduces or alters, as 0010's AC9 does; the
  heading half (no heading text changed, `check-core-drift.sh` passes) already holds. Every other
  AC passed this round — see *QA evidence*. Also for `queue`: AC9 reads "after the change"; it
  passes at `b3df98e` (18,425) but HEAD is 18,584 after 0012 grew the core under its own +400
  budget, so name the commit AC9 measures at.

- **Re-routed 2026-11-14 (`queue`, dispatched by sprint run-20261109T000911Z) — the person's
  decision: the contract is not stale.** The code at `b3df98e` is right and stays; every AC but
  AC3 passed verify (token 1789). AC3 failed only because `scripts/check-convention-links.sh`
  reports 8 unresolved links under `.tickets/` to `ai-use-conventions.md`, a file 0011 creates.
  **Reason, as decided:** that red belongs to 0011's unbuilt file, not to this change, so the right
  move is to wait for 0011 rather than narrow AC3. Hence `next: verify`, `blocked_by: ["0011"]`
  (row `blocked`, derived), and **no acceptance criterion changed** — `ac_digest` is untouched.
  Verify's suggested rescope of AC3 (to references this change introduces, as 0010's AC9) was
  therefore *not* adopted. Verify's AC9 remark (passes at `b3df98e`, HEAD larger after 0012) was
  outside the decision and is left as written; verify passed AC9 at its commit last round.
- **2026-11-14 queue (sprint run-20261109T000911Z) — stays at `verify`, `blocked_by` moved from
  `["0011"]` to `["0018"]`.** The code at `b3df98e` is right and stays. 0005 waited on 0011 only
  because AC3's links half was red from `.tickets/` prose naming `ai-use-conventions.md` before it
  existed; that file has since landed, and the remaining red is the same prose-scanning defect.
  **Decision (the owner's, relayed by the supervisor):** 0018 makes the links check skip `.tickets/`
  — ticket prose quotes paths as evidence, not as references — and this item re-verifies against
  its unchanged AC3 once 0018 closes. **Reason:** fixing the check, not narrowing the AC, is what
  makes AC3 reachable as written. No acceptance criterion changed; `ac_digest` unchanged. 0011 is
  no longer a blocker: nothing in 0005's criteria depends on 0011's verdict.
- **Verify 2026-11-14 (token 4438, sprint run-20261109T000911Z) — not closed; the red belongs
  to 0014, so the row stays at `verify`.** 0018 landed: `scripts/check-convention-links.sh` now
  exits 0, so AC3's links half is green. AC3's other half, `scripts/check-core-drift.sh`, **exits 1**:
  `` `git-conventions.md` was committed more recently than CONVENTIONS_CORE.md — the core may be
  stale `` / `1 drift issue(s) found.` The newer commit is `40ebc1c` (0014, 15:35:28), after the
  core's last commit `229d0b8` (15:23:42). 0005 never touched `git-conventions.md`, and 0014's own
  notes record this drift and defer whether a core touch is warranted to the session finishing its
  FR7. That makes it a red no ticket in this gate owns. It closes nothing here. No AC is stale and
  no code is owed, so neither `queue` nor `develop` gets it. The row waits at `verify` for 0014 to
  clear the drift. All other checks are green (*QA evidence*, this round).
- **Verify 2026-11-14 (token eb10, sprint run-20261109T000911Z) — PASS, closed.** 0014's `1912cfa`
  touched the core, so `check-core-drift.sh` exits 0; every AC re-checked and re-ticked from this
  round's evidence (*QA evidence*), with the mutations re-run rather than inherited.

## QA evidence

### Verify 2026-11-14 (token eb10, sprint run-20261109T000911Z) — PASS

Conventions: `.` (repo root, `config.yml` `conventions.path`)
Level: `verify` (frontmatter; QA plan agrees). Commands run, verbatim:
`for s in check-convention-links check-core-drift check-commit-identity check-machine-specifics; do scripts/$s.sh >/dev/null 2>&1; echo "$s exit $?"; done`
and `for t in scripts/*.test.sh hooks/*.test.sh; do "$t"; done`.
`./next --ac-digest 0005 --check` → `0005: ac_digest matches`. HEAD `5880c3f`. Tree at Step 2: clean;
dirty set empty → not advisory. Blocker 0018 `done`; 0014's `1912cfa` cleared the drift red.

Clause table: AC1 one sentence / unmarked = principle / preference marked wherever stated / no
forward ref · AC2 exactly the FR3 parts carry **preference** / no other Tier 1 body (FR2 line and
*Immutability Preference* heading excepted) · AC3 both scripts pass / no heading text changed · AC4
no "no exceptions" / override only in `CLAUDE.md` or company profile · AC5 FR3 restatements marked /
FR3 principles unmarked · AC6 test / where the mark goes, never a heading / unsure → principle /
the reason · AC7 calibration vs default, no contradiction · AC8 security, testing, privacy,
accessibility still non-overridable · AC9 `wc -c` ≤ 18,435.

| AC | How checked (paths) | Mutation (restored by path; control green) | Result |
|---|---|---|---|
| AC1 | `CONVENTIONS_CORE.md:101`: "An unmarked rule is a principle; a preference is marked wherever it is stated, here too." | — (read) | pass |
| AC2 | `grep -n -i preference coding-conventions.md` → 9 (FR2), 14 verbs, 15 abbreviations, 18 case scheme, 46 one-liners, 69 Shallow Nesting, 108 heading; Tier 1 spans 7–126 | drop the one-liner mark → count 0 | pass |
| AC3 | `git diff -U0 b3df98e^ HEAD -- coding-conventions.md \| grep '^[-+]#'` empty; `check-core-drift.sh` exit 0; `check-convention-links.sh` exit 0 | rename `### Shallow Nesting` → `check-core-drift.sh` `1 drift issue(s) found.` | pass |
| AC4 | `grep -c -i 'no exceptions' coding-conventions.md` = 0; line 9 names project `CLAUDE.md` or company profile, never ad hoc | reinsert "no exceptions" on line 9 → count 1 | pass |
| AC5 | `CONVENTIONS_CORE.md:22,25,27` mark verbs, one-liners, nesting; "exactly what they are; files for what they do" and magic numbers unmarked | drop the core nesting mark → count 0 | pass |
| AC6 | `README.md:136`: test, mark in body and core restatement, never a heading, unsure → principle with the asymmetric-cost reason | — (read) | pass |
| AC7 | `CONVENTIONS_CORE.md:103-106` vs `:101`: both keep principles as the protective, unscalable default | — (read) | pass |
| AC8 | `grep -n -i preference CONVENTIONS_CORE.md` → no hit in Testing, Security, Environments & Data, privacy or accessibility bullets | — (read) | pass |
| AC9 | `git show b3df98e:CONVENTIONS_CORE.md \| wc -c` = 18425 ≤ 18435 at this change's commit; HEAD 18577 from 0012/0011/0014 under their own budgets | +20 bytes on a scratch copy → 18445, over | pass at `b3df98e` |
| NFR Documentation | decision and reasoning in *Notes & decisions*, landed with the build | prose only | holds, unguarded |
| NFR Performance | AC9's byte count; no size guard in `check-core-drift.sh` | prose only | holds at `b3df98e`, unguarded |

Other: `check-commit-identity.sh` exit 0, `check-machine-specifics.sh` exit 0; unit suite 8 files
all exit 0 (8, 18, 4, 11, 6, 33, 19, 11 passed, 0 failed).

### Verify 2026-11-14 (token 4438) — not closed: unattributed red (0014)

Conventions: `.` (repo root, `config.yml` `conventions.path`)
Level: `verify` (frontmatter; QA plan agrees). Commands run, verbatim:
`for s in check-convention-links check-core-drift check-commit-identity check-machine-specifics; do scripts/$s.sh; done`
and `for t in scripts/*.test.sh hooks/*.test.sh; do "$t"; done`.
`./next --ac-digest 0005 --check` → `0005: ac_digest matches`. Tree at Step 2: clean.

| Check | Result |
|---|---|
| `check-convention-links.sh` | exit 0, `All convention links resolve.` (0018 cleared the `.tickets/` red) |
| `check-core-drift.sh` | **exit 1**, `git-conventions.md` newer than the core: `40ebc1c` (0014) after `229d0b8` |
| `check-commit-identity.sh` | exit 0, `No new violations.` |
| `check-machine-specifics.sh` | exit 0 |
| unit suite (8 files) | all exit 0: 8, 18, 4, 11, 6, 33, 19, 11 passed, 0 failed |
| AC3 | **not passable as written**: drift is red, caused by 0014 and not by this change |
| AC1, AC2, AC4–AC9 | not re-ticked this round; the pass stopped at the unattributed red, and the next pass re-checks them all anyway |

### Verify 2026-11-14 (token 1789)

Conventions: `.` (repo root, `config.yml` `conventions.path`)
Level: `verify` (frontmatter; QA plan agrees). Unit suite also run per file:
`for t in scripts/*.test.sh hooks/*.test.sh; do "$t"; done` — all six exit 0
(6, 11, 4, 5, 19, 11 passed, 0 failed). `./next --ac-digest 0005 --check` → `0005: ac_digest matches`.
Tree at Step 2: clean. At verdict: ` M .tickets/items/0011-add-a-legal-and-acceptable-use-convention.md`
(another session) — intersection with the evidence set empty.

| AC | How checked | Result |
|---|---|---|
| AC1 | Read `CONVENTIONS_CORE.md:99`: "An unmarked rule is a principle; a preference is marked wherever it is stated, here too." No forward reference | pass |
| AC2 | `grep -n -i preference coding-conventions.md` → lines 9 (FR2 opening), 14 verbs, 15 abbreviations, 18 case scheme, 46 one-liners, 69 Shallow Nesting, 108 *Immutability Preference* heading. Exactly FR3 plus the two exceptions; no other Tier 1 body. Mutation (scratch copy): drop the one-liner mark → grep count 1→0 | pass |
| AC3 | `git diff -U0 b3df98e^ b3df98e -- coding-conventions.md \| grep '^[-+]#'` empty; `check-core-drift.sh` exit 0; `check-convention-links.sh` **exit 1, 8 unresolved**, all `ai-use-conventions.md` from `.tickets/` | **stale** — links half unreachable (Notes) |
| AC4 | `grep -c -i 'no exceptions' coding-conventions.md` = 0; line 9 names project `CLAUDE.md` or company profile, never ad hoc | pass |
| AC5 | `CONVENTIONS_CORE.md:22,25,27`: verbs, one-liners, nesting carry `Preference:`; "exactly what they are; files for what they do" and magic numbers unmarked. Mutation (scratch copy): drop the nesting mark → grep count 1→0 | pass |
| AC6 | Read `README.md` bullet: test (correctness/safety vs consistency), mark in body and core restatement, never a heading, unsure → principle, with the asymmetric-cost reason | pass |
| AC7 | Read `CONVENTIONS_CORE.md:23-26` against :99 — calibration keeps principles unscalable, default keeps unmarked = principle; no contradiction | pass |
| AC8 | `grep -n -i preference CONVENTIONS_CORE.md` → no hit in Testing, Security, Environments & Data or privacy/accessibility bullets | pass |
| AC9 | `git show b3df98e:CONVENTIONS_CORE.md \| wc -c` = 18425 ≤ 18435. HEAD = 18584 (0012's growth). Mutation: +20 bytes on scratch copy → 18604, over | pass at its commit |
| NFR Documentation | Decision and reasoning in *Notes & decisions*, landed with the build | holds; unguarded (prose) |
| NFR Performance | AC9's byte count; no size guard exists in `check-core-drift.sh` (FINDINGS 2026-11-08) | holds at `b3df98e`; unguarded |

Other checks: `check-commit-identity.sh` exit 0 (no new violations); `check-machine-specifics.sh` exit 0.
Out-of-FR edit (BDR bullet compression) read: meaning unchanged.
