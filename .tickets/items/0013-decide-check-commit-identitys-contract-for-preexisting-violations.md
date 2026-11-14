---
id: "0013"
title: Decide check-commit-identity.sh's contract for pre-existing violations
type: bug
next:
status: done
qa_level: unit
close_by: verify
size: s
created: 2026-09-26
source: agent
parent:
blocked_by: []
relates: ["0001"]
expects:
  - scripts/check-commit-identity.test.sh
  - scripts/check-commit-identity.sh
  - scripts/commit-identity-baseline.txt
claimed_by:
claimed_at:
touches:
ac_digest: AC1=23093595 AC2=9cfca1bd AC3=0a8982d4 AC4=c8b9631f AC5=d4da13f5 AC6=e2a6bd30 AC7=06c680cd
closed: 2026-11-14
---

## Problem

`scripts/check-commit-identity.sh` prints `134 disallowed commit identity reference(s)` against
this repo's history and (at filing time, believed to **exit 0**; it exits 1, see Notes) — verified while item 0001 was being verified, and again
while scoping this ticket. The script correctly flags that 134 commits reachable from `main` carry
a corporate committer/author email on what `CLAUDE.md`'s *Environments* block states is a
**public** remote, and the local git config is already correct going forward (every commit made
since is clean).

Nobody had decided what the contract is for violations that are already published and cannot be
un-published. `cicd-conventions.md`'s rule — *a check introduced against an already-dirty codebase
gets a remediation decision in the same change, not silence* — names exactly this gap: the guard
shipped (item 0001) without anyone deciding what happens to the violations it already knew about.

The decision has since been made and built (see Notes: baseline, `bf603cb`). What remains is that
the contract's *stale entry does not fail* clause has no guard: the only stale test,
`run_baseline_case "reports a baseline entry that no longer matches any violation as stale" 1
covers-other`, expects exit 1 because its HEAD commit is itself a non-baselined violation — so
the test stays green whether or not a stale entry fails by itself. Nothing asserts either that
the shipped baseline holds SHAs only, which the header promises and `company: none` requires.

## Functional requirements

- **FR1** — A violating commit whose SHA is listed in the baseline file is reported as known and
  does not fail the check; with no other violation the script exits 0.
- **FR2** — A violating commit not listed in the baseline exits 1 and prints that commit's SHA.
- **FR3** — A baseline entry matching no current violation is reported as stale and does not by
  itself fail the check.
- **FR4** — A baseline file that cannot be read exits 2.
- **FR5** — The shipped `scripts/commit-identity-baseline.txt` holds, after comments and blank
  lines are stripped, only 40-character lowercase hex SHAs — never an email address or name.
- **FR6** — `scripts/check-commit-identity.test.sh` carries an assertion for each of FR1–FR5;
  FR3 and FR5 are the two it does not yet have.
- **FR7** — The contract (FR1–FR4 and why) is stated in the script's own header comment, which
  `--help` prints.

## Non-functional requirements

| Dimension | Requirement for this item | How it would red | Convention |
|---|---|---|---|
| Security | An unreadable baseline blocks (exit 2) rather than being treated as empty, which would turn every published violation into a new failure — or, if handled as "nothing to check", a silent pass | AC4's test, under the mutation "treat a missing baseline as empty" | `security-conventions.md` |
| Privacy | The tracked baseline identifies offending commits by SHA alone, so the check that exists to keep a corporate address out of this public repo does not itself publish one | AC5's test, under the mutation "append a line containing `@`" | `CLAUDE.md` (*`company: none`*) |
| Documentation | The contract is in the script header, readable without this ticket | AC7 — a reader of `--help` alone cannot state whether a baselined violation fails | `documentation-conventions.md` |

## Acceptance criteria

- [x] AC1 — Given a repo whose only commit has a disallowed author/committer email and a baseline
      listing that commit's SHA, when the check runs, then it exits 0 and prints `known`.
      Guard: `scripts/check-commit-identity.test.sh` case "reports but does not fail a violation
      listed in the baseline". Red: drop the `is_baselined` branch.
- [x] AC2 — Given the same repo and a baseline listing only an unrelated SHA, when the check runs,
      then it exits 1 and prints the commit's SHA with `not on an allowed domain`.
      Guard: case "still fails a violation that is not in the baseline". Red: make
      `is_baselined` always succeed.
- [x] AC3 — Given a repo whose only commit is on an allowed domain and a baseline listing an
      unrelated SHA, when the check runs, then it exits 0 and prints `stale baseline entry`.
      Guard: a new case in `scripts/check-commit-identity.test.sh`. Red: exit 1 when `stale` is
      non-zero — the existing stale case stays green under that mutation; this one must not.
- [x] AC4 — Given `COMMIT_IDENTITY_BASELINE` pointing at a path that does not exist, when the check
      runs, then it exits 2 and prints `baseline`.
      Guard: case "fails loudly when the baseline file cannot be read". Red: treat a missing
      baseline as empty.
- [x] AC5 — Given the shipped `scripts/commit-identity-baseline.txt`, when the test suite runs,
      then every line left after stripping `#` comments and blank lines matches `^[0-9a-f]{40}$`.
      Guard: a new assertion in `scripts/check-commit-identity.test.sh`. Red: append a line
      `someone@example.com` to the baseline.
- [x] AC6 — Given this repo at the commit under verification, when
      `scripts/check-commit-identity.sh` runs with no arguments, then it exits 0 and prints
      `No new violations.` Red: a commit authored with a disallowed email.
- [x] AC7 — Given only the output of `scripts/check-commit-identity.sh --help`, when a reader who
      has not seen this ticket reads it, then they can state that a baselined violation is
      reported but does not fail, why, and that an unreadable baseline exits 2.

## QA plan

- **Why this level:** the guard is a pure function over `git log` and a baseline file, and the
  repo's sibling-`.test.sh` pattern already exercises it; `unit` runs every `scripts/*.test.sh`.
- **Specific checks:**
  - Run the AC3 mutation (`exit 1` when `stale -ne 0`) against the new case and the old stale
    case: the new one reds, the old one stays green — that difference is the point of AC3.
  - Run the AC5 mutation on a scratch copy of the baseline via `COMMIT_IDENTITY_BASELINE`, or by
    editing and reverting the tracked file; confirm the assertion reds and names the line.
  - AC6 is the live check `CLAUDE.md` already asks for before finalizing an edit.
  - AC7 is a reading of `--help`; `usage()` prints a fixed line range (`sed -n '3,26p'`), so
    confirm the printed range still ends where the contract does if the header was touched.

## QA evidence

2026-11-14 — verify, token a99d, at `c29a220`. **PASS.**

Conventions: `.` (this repo; `CONVENTIONS_CORE.md` at the root)
Level `unit`, as configured: `bash -c 'for t in scripts/*.test.sh hooks/*.test.sh; do "$t" || exit 1; done'`
→ exit 0; tallies pasted: `8 passed, 0 failed` / `11 passed, 0 failed` / `4 passed, 0 failed` /
`5 passed, 0 failed` / `19 passed, 0 failed` / `11 passed, 0 failed`. No lint/typecheck configured.
`./next --ac-digest 0013 --check` → `0013: ac_digest matches`.
Dirty set at start and after the last check: empty, so not advisory. Mutations applied to the
tracked files (all committed first), each diff confirmed non-empty, each restored by path; control
`8 passed, 0 failed`, tree clean.

Clause table (reused from the build notes, extended to AC1, AC2, AC4, AC6 and AC7):

| AC | Clause | Guard | Mutation run by verify | Result |
|---|---|---|---|---|
| AC1 | exits 0 and prints `known` for a baselined violation | case "reports but does not fail a violation listed in the baseline" | `if is_baselined "$sha"` → `if false` | red, 7/1 |
| AC2 | exits 1 with SHA and `not on an allowed domain` for a non-baselined violation | case "still fails a violation that is not in the baseline" | `is_baselined` body → `return 0` | red, 5/3 |
| AC3 | Given only allowed-domain commit + unrelated baseline SHA, exits 0 | new case "does not fail on a stale baseline entry alone" | `[ "$stale" -ne 0 ] && exit 1` | red on the new case and on "passes a commit … allowed domain"; the old stale case stayed green, as the AC says |
| AC3 | prints `stale baseline entry` | same case's grep | stale `printf` → `:` | red, 6/2 |
| AC4 | missing baseline exits 2, prints `baseline` | case "fails loudly when the baseline file cannot be read" | readability guard → `if false` | red, exit 1 not 2 |
| AC5 | every stripped line matches `^[0-9a-f]{40}$` | `assert_shipped_baseline_holds_shas_only` | append `someone@example.com` to the shipped baseline | red, names the line |
| AC5 | lowercase | same | append an uppercase 40-hex line | red, names the line |
| AC6 | live check exits 0, prints `No new violations.` | `scripts/check-commit-identity.sh` | not mutated here: a disallowed commit takes the same path AC2's mutation reddens | exit 0, `67 known … (reported, not failing).` / `No new violations.` |
| AC7 | `--help` alone says baselined is reported-not-failing, why, unreadable exits 2 | read of `--help` output | — (judgement) | met: prints the whole contract paragraph through "block, not silently allow."; range `3,26` ends on the exit line |

NFRs: Security (unreadable blocks) — AC4 mutation red. Privacy (SHAs only) — AC5 mutation red.
Documentation — AC7 reading. Always-on pass against `CONVENTIONS_CORE.md`: test-only diff, no
secrets, no new identity data; the fixture email is the script's own allowed domain, already in
`ALLOWED_DOMAINS`. Other repo checks: `check-machine-specifics.sh` 0, `check-core-drift.sh` 0;
`check-convention-links.sh` reports `21 unresolved reference(s).`, all in other tickets' items,
pre-existing and already in `FINDINGS.md` — outside this ticket's evidence set.

Evidence set: `scripts/check-commit-identity.sh`, `scripts/check-commit-identity.test.sh`,
`scripts/commit-identity-baseline.txt`.

## Out of scope

- Rewriting or squashing this repo's history to remove the 67 baselined commits (measured and
  declined 2026-10-10; see Notes).
- Enforcing the baseline's "do not add new entries" comment mechanically — a check that the file
  only shrinks is a separate decision.
- Changing `scripts/check-commit-identity.sh` itself: its behaviour already meets FR1–FR4 and FR7.

## Notes & decisions

- 2026-11-14 — **Built (develop, token 755a), `d4dc1d7`.** Test-only change; the script and
  baseline are untouched, per *Out of scope*. Two additions to `scripts/check-commit-identity.test.sh`:
  `run_baseline_case` takes an optional fifth argument (the fixture email, default a violation), used
  by the new case "does not fail on a stale baseline entry alone" (AC3); and
  `assert_shipped_baseline_holds_shas_only` (AC5) applies the checker's own stripping
  (`s/#.*//`, whitespace, blank lines) to the shipped file and prints any line that is not
  `^[0-9a-f]{40}$`. Suite 8/8. `--help` is unchanged (header not touched, `sed -n '3,26p'` still ends
  at the contract's last line), so AC7 reads as before.
  - **Clause table (mutations from the AC text):**

    | AC | Clause | Asserted by | Mutation | Result |
    |---|---|---|---|---|
    | AC3 | Given a repo whose only commit is on an allowed domain | fixture email `aaron@newheights.coach` | — | n/a |
    | AC3 | and a baseline listing an unrelated SHA | `covers-other` mode | — | n/a |
    | AC3 | then it exits 0 | status check | `[ "$stale" -ne 0 ] && exit 1` before the final branch | **run: red** (new case red; old stale case stayed green) |
    | AC3 | and prints `stale baseline entry` | `grep -qF "stale baseline entry"` | drop the stale `printf` | reasoned: red on the grep |
    | AC5 | every line left after stripping `#` comments and blank lines matches `^[0-9a-f]{40}$` | `grep -vxE '[0-9a-f]{40}'` | append `someone@example.com` to the tracked baseline | **run: red**, names the line; restored, control 8/8 |
    | AC5 | (lowercase) | `[0-9a-f]` class | an uppercase SHA line | reasoned: red |

  - **The ticket's premise was half right.** Under the AC3 mutation the *old* stale case does stay
    green, as the Problem says, but the existing allowed-domain `run_case` also goes red: `run_case`
    gives no `COMMIT_IDENTITY_BASELINE`, so it runs the fixture repo against the **shipped** baseline,
    and all 67 shipped entries print as stale there. So "stale alone does not fail" was already
    guarded, by accident, through the shipped file's contents. The new case is the guard that does
    not depend on that.
  - **Whole tree:** every `scripts/*.test.sh` green (8, 11, 4, 5). `check-commit-identity.sh` exits 0,
    `No new violations.` (AC6). `check-machine-specifics.sh` and `check-core-drift.sh` exit 0.
    `check-convention-links.sh` exits 1 with 21 unresolved references, all from `.tickets/items/`
    (0005, 0006, 0010, 0011, 0012, 0016) naming convention files not yet written. Not this ticket's:
    no Markdown changed here, and it is already parked in `FINDINGS.md` (2026-11-08/09 entries); it
    still needs a row.

- 2026-11-08 — **Re-specified.** The code at `bf603cb` is right and stays: 6/6 tests pass and the
  live check exits 0 with `No new violations.` The ticket still carried the *Open design question*
  and placeholder FRs/ACs although the decision below had landed, and its queue row still read
  `design` while the item read `next: verify` (`./next --drift` reported it). Routed to
  **`develop`, not `verify`**: AC3 and AC5 each need a new test case — the existing stale case
  cannot distinguish "stale fails" from "stale passes", and nothing asserts the baseline holds SHAs
  only — so two FRs gain code. The script itself needs no change. The old AC1 (header readable) is
  carried forward as AC7, unticked, since it was ticked against a contract that had no FRs.
  `expects:` drops `git-conventions.md`, which nothing in this ticket touches, and adds the
  baseline file.

- 2026-10-10 — **Decided: baseline (option 2).** `check-commit-identity.sh` reads
  `scripts/commit-identity-baseline.txt` (SHAs only, 67 commits = the 134 references). Baselined
  commits are reported, not failing; any other violation exits 1; a stale entry is reported; an
  unreadable baseline exits 2. Contract is in the script header. The premise above was wrong:
  the script exited 1 all along. History rewrite was measured in a throwaway clone and declined
  for now (187 of 189 SHAs change, six cited SHAs break, old SHAs stay reachable on the remote).
  Tests: baselined passes, non-baselined still reds, stale reported, unreadable baseline blocks.
  Also scrubbed the corporate address and name from item 0001's tracked text.

- 2026-09-26 — Filed by `retro`, draining two related `.claude/backlog/FINDINGS.md` entries dated
  2026-09-14 (the exit-0 observation from verifying item 0001, and the "no remediation ticket"
  observation from item 0004's build) rather than leaving the decision unowned. Both entries
  concerned the same underlying question and are merged into this one ticket rather than filed
  twice.
