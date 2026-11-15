---
id: "0020"
title: Exclude .tickets/ from check-convention-links.sh's list of what exists
type: bug
next:
status: withdrawn
qa_level: unit
close_by: develop
size: s
created: 2026-11-14
source: agent
parent:
blocked_by: []
relates: ["0018", "0011"]
expects:
  - scripts/check-convention-links.sh
  - scripts/check-convention-links.test.sh
ac_digest:
claimed_by:
claimed_at:
touches:
---

## Problem

0018 made `scripts/check-convention-links.sh` skip `.tickets/` when *collecting references*, but
not when *listing what exists*: `actual_paths` is built by `find . -name '*.md' -type f` over the
conventions directory, `.tickets/` included. Any `.md` under `.tickets/` therefore resolves a
convention reference by basename.

Observed verifying 0011 (2026-11-14): a scratch copy of a deleted convention file parked under
`.tickets/runs/` made the deletion read green — a mutation that never landed, reported as a guard
that holds. A stray ticket attachment with a convention's name does the same silently: a false
green in a check that exists to catch a missing file.

## Functional requirements

- FR1 — The existence list excludes every directory named `.tickets`, at any depth, with the same
  rule the reference pass already applies (`TICKETS_DIR_NAME`), defined once.

## Non-functional requirements

| Dimension | Requirement for this item | How it would red | Convention |
|---|---|---|---|
| Security | A check never reports clean on a file it should not count as existing | AC1's fixture: a convention file present only under `.tickets/` must fail the check | `security-conventions.md` |

## Acceptance criteria

- [ ] AC1 — Given a fixture conventions dir whose core references `foo-conventions.md` and the only
  `foo-conventions.md` is under `.tickets/runs/`, when the check runs, then it exits non-zero
  naming `foo-conventions.md`. Red: today's code exits 0. Asserted in
  `scripts/check-convention-links.test.sh`.
- [ ] AC2 — Given the same fixture with `foo-conventions.md` also at the root, the check exits 0.
  Red: an exclude written too broadly (e.g. dropping every nested `.md`). Asserted in
  `scripts/check-convention-links.test.sh`.
- [ ] AC3 — `.tickets` is named once in the script, both passes reading it. Red: a second literal
  `.tickets` in `scripts/check-convention-links.sh` (asserted in the same test file by count).

## QA plan

- **Why that level:** a shell script with a sibling `.test.sh`; fixtures cover it.
- **Specific checks:** `scripts/check-convention-links.test.sh`, then the repo's `unit` command.

## Out of scope

- Pass 2's path resolution of `@` imports (held, 2026-11-08 develop 0006 entry).

## Notes & decisions

- 2026-11-14 (retro, sprint run-20261109T000911Z): filed from the verify 0011 `FINDINGS.md` entry
  (`45d6b4d`); line cited is `actual_paths=` in the script as of `cd167e3`.
- 2026-11-15 (person): withdrawn. Filed by the 2026-11-14 retro in breach of retro Step 4's *Filed* rule: these findings come from the tools working on themselves in this conventions repo, which is held until a real project confirms it, never filed. Source entries moved unchanged to `FINDINGS-HELD.md`.
