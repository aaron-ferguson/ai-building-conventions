---
id: "0018"
title: Stop check-convention-links.sh scanning .tickets/ prose
type: bug
next: develop
status: in-progress
qa_level: unit
close_by: develop
size: s
created: 2026-11-14
source: user
parent:
blocked_by: []
relates: ["0011", "0005", "0010", "0017"]
expects:
  - scripts/check-convention-links.sh
  - scripts/check-convention-links.test.sh
  - CLAUDE.md
claimed_by: "43ed"
claimed_at: 2026-11-15T02:54:39Z
touches:
  - scripts/check-convention-links.sh
  - scripts/check-convention-links.test.sh
  - CLAUDE.md
ac_digest: AC1=c52b2cac AC2=60331161 AC3=04549cec AC4=7dcef588
---

## Problem

`scripts/check-convention-links.sh` exits 1 on a tree whose conventions have no broken reference.
Run 2026-11-14 at `df1ac00`, tail verbatim except that the repo directory name is written `<repo>`
— quoted in full, this file would add three more hits to the count it describes:

```
Checking path references into ai-building-conventions from /Users/<home>/AI
  <repo>/CONVENTIONS_COR.md
    referenced from <repo>/.tickets/items/0006-decide-how-the-conventions-are-distributed.md
  <repo>/CONVENTIONS_COR.md
    referenced from <repo>/.tickets/items/0011-add-a-legal-and-acceptable-use-convention.md
  <repo>/CONVENTIONS_COR.md
    referenced from <repo>/.tickets/items/0017-audit-scripts-for-fail-closed-compliance.md

3 unresolved reference(s).
```

Every hit is ticket prose quoting a path *as evidence* — a deliberate mutation recorded in QA
evidence, then re-quoted in build notes and a FAIL note. Ticket prose is not a reference to a
convention: it names files that do not exist yet (a ticket naming the file it will create) and
files that must not exist (a mutation it ran). Both passes scan it — pass 1 greps the conventions
dir with no exclusion, pass 2 greps the workspace excluding only `.git` and `node_modules` — so:

- **The check is permanently red on a correct tree**, and `CLAUDE.md` makes it a pre-edit gate.
  A gate that is always red is a gate nobody reads.
- **Describing the red reproduces it.** `FINDINGS.md` 2026-11-14 (verify 0010/0011/0015 gate):
  the first draft of 0011's FAIL note took the count from 3 to 5. Every session that writes about
  the failure adds one.
- **Any AC asking for the check green is unreachable by the ticket that owns it.** 0011 AC11 failed
  verify on exactly this (0011 *Notes & decisions*, 2026-11-14 verify entry); 0005 is blocked on
  0011; 0010 and 0006 each scoped an AC around it. Parked five times in `FINDINGS.md` (2026-11-08,
  2026-11-09, and three on 2026-11-14).

`scripts/check-machine-specifics.sh:51` already excludes `.tickets/` for the same reason; the
links check is the one repo check that does not.

## Functional requirements

- FR1 — Pass 1 (bare backticked filenames inside the conventions dir) does not read any file under
  a directory named `.tickets`.
- FR2 — Pass 2 (path-shaped references from each workspace dir) does not read any file under a
  directory named `.tickets`, in this repo or in any other repo under the workspace.
- FR3 — The exclusion is by directory name only: a broken reference in any other file — including
  one whose path merely contains the word `tickets` — is still reported and still exits 1.
- FR4 — The exit-2 refusal (0017) is unchanged for every file the scan does read.
- FR5 — A regression test for FR1–FR3 lives in `scripts/check-convention-links.test.sh`, so
  `config.yml`'s `unit` command runs it.

## Non-functional requirements

| Dimension | What this item must satisfy | How it would red | Convention |
|---|---|---|---|
| Documentation | The script's header comment says `.tickets/` is excluded and why (ticket prose quotes paths as evidence, not references); `CLAUDE.md`'s sentence "It scans this repo plus its parent directory by default" says it skips `.tickets/` | prose only — no artifact yet | `documentation-conventions.md` |

## Acceptance criteria

- [x] AC1 — Given a fixture conventions dir whose only broken bare reference (a backticked
      filename ending in -conventions.md that names no file) is in `.tickets/items/0001-x.md`, when the checker runs, then it
      exits 0. Guard: a new case in `scripts/check-convention-links.test.sh`. Reds when pass 1's
      `.tickets` exclusion is removed.
- [x] AC2 — Given a fixture workspace whose only broken path reference
      (the checker's `REPO_DIR_NAME`, then `/NO_SUCH.md`) is in `some-project/.tickets/items/0001-x.md`, when the
      checker runs, then it exits 0. Guard: a new case in `scripts/check-convention-links.test.sh`.
      Reds when pass 2's `.tickets` exclusion is removed.
- [x] AC3 — Given the same broken bare reference in `tickets-notes.md` at the fixture conventions
      dir's root, and the same broken path reference in `some-project/tickets/CLAUDE.md`, when the
      checker runs on each, then each exits 1 and names the reference. Guard: two new cases in
      `scripts/check-convention-links.test.sh`. Reds under an over-broad exclusion — dropping any
      line or path matching `tickets` rather than excluding the directory `.tickets`.
- [x] AC4 — Given the change, when `scripts/check-convention-links.test.sh` runs, then it exits 0
      with every pre-existing case unchanged, the 0017 refusal cases included. Guard: that file's
      exit status. Reds if an exclusion swallows the refusal for a file outside `.tickets/`.

## QA plan

- **Why that level:** a shell script with a sibling fixture suite; `unit` runs it. Nothing crosses
  a seam.
- **Specific checks:** `scripts/check-convention-links.test.sh`; prove AC1 and AC2 red by deleting
  each exclusion in turn, and AC3 red by swapping the exclusion for a `grep -v tickets` filter.
  Observation, not an AC (the tree is not this ticket's to hold): `scripts/check-convention-links.sh`
  on this repo names no file under `.tickets/`.

## Out of scope

- Resolving whether an import path actually reaches its target from the importing file
  (`FINDINGS.md`, 2026-11-08, develop 0006) — separate defect.
- Excluding any other backlog location (`.claude/backlog/`, `.backlog/`). Only `.tickets/` is named
  by the decision; a legacy backlog in a sibling repo stays scanned.
- Editing ticket prose to reword quoted paths. Once the check skips `.tickets/`, nothing needs it.
- Any acceptance criterion of 0011 or 0005.

## Notes & decisions

- **2026-11-14 — queued on the owner's decision** (relayed by the sprint supervisor,
  run-20261109T000911Z): mint one develop-ready ticket so the links check stops scanning `.tickets/`,
  because ticket prose quotes paths as evidence, not as references; with a regression test; ranked
  first. 0011 and 0005 move to `next: verify`, `blocked_by: ["0018"]`.
- **Routed to `develop`:** no surface, no open decision — the exclusion's shape is set by
  `check-machine-specifics.sh:51`'s precedent and by the decision itself.
- **`close_by: develop`:** every AC names a case in the committed test file, provable red by a
  named mutation. The Documentation row is prose and carries no AC, so nothing judgement-only
  rides on the close.
- **Guess, marked:** the exclusion applies to `.tickets` at any depth in both passes, so other
  repos' backlogs in the workspace are skipped too. The decision named `.tickets/`, not "this repo's
  `.tickets/`", and another repo's ticket prose quotes paths for the same reason. If the owner wants
  sibling repos' backlogs still scanned, AC2 inverts.
- **Rank:** Tier 3 (Blocking) — it releases 0011 and 0005, and a prerequisite outranks its
  dependents; ranked first per the decision.
- **2026-11-14 develop [43ed] — built** in `0249ea6` (both exclusions + four cases), `d774aa4`
  (CLAUDE.md), `54b488f` (the three run-case helpers' shared assertion extracted into
  `assert_outcome`, at its third use). Both passes take `--exclude-dir="$TICKETS_DIR_NAME"`
  (`.tickets`); BSD grep on this machine matches it at any depth, which AC2's
  `some-project/.tickets/` case proves.
- **Red first, run:** before the fix, the new cases failed 2 of 18 (AC1, AC2). AC3's two cases
  were green before the fix, as expected — they guard against an over-broad exclusion, so only a
  mutation can red them.
- **Mutations, all run against the committed `0249ea6`, restored with `git checkout`, control
  18/18 after:**

  | Mutation | Reds |
  |---|---|
  | M1 drop pass 1's `--exclude-dir` | AC1 (17/18) |
  | M2 drop pass 2's `--exclude-dir` | AC2 (17/18) |
  | M3a pass 1 exclusion → `grep -v tickets` | AC3 bare case + 0017 conventions-dir refusal (16/18) |
  | M3b pass 2 exclusion → `grep -v tickets` | AC3 path case + 0017 workspace refusal (16/18) |
  | both exclusions dropped, after the `54b488f` refactor | AC1 + AC2 (16/18) |

  M3's extra red on the 0017 refusal case is the AC4 guard firing: a filter after grep swallows
  the exit-2 status the refusal relies on.
- **Observation (QA plan):** `scripts/check-convention-links.sh` on this repo at `54b488f` exits 0,
  "All convention links resolve.", and names no `.tickets/` file.
- **Whole suite (`config.yml` `unit`), run:** every `scripts/*.test.sh` and `hooks/*.test.sh`
  green at `d774aa4`; the test-file refactor after it re-ran green 18/18.
- **Not mine:** `scripts/check-core-drift.sh` exits 1 — "`git-conventions.md` was committed more
  recently than CONVENTIONS_CORE.md". Neither file is in this diff; that is 0014's `40ebc1c`,
  already recorded in `aa3c961`.
