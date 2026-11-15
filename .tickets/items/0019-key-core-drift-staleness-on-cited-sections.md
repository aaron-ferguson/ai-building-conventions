---
id: "0019"
title: Key check-core-drift.sh staleness on what the core cites, not on whole-file commit time
type: bug
next:
status: withdrawn
qa_level: unit
close_by: verify
size: m
created: 2026-11-14
source: agent
parent:
blocked_by: []
relates: ["0003", "0005", "0011", "0014", "0015"]
expects:
  - scripts/check-core-drift.sh
  - scripts/check-core-drift.test.sh
  - README.md
ac_digest:
claimed_by:
claimed_at:
touches:
---

## Problem

`scripts/check-core-drift.sh` pass 2 reds whenever any file the core points into has a newer git
commit than `CONVENTIONS_CORE.md` — whole-file, commit-time only. An edit to a section the core
never restates reds it just the same, and the only way back to green is a core commit.

Evidence, all 2026-11-14, from `FINDINGS.md` entries swept by `retro` that day:

- **develop 0015** added one sentence under `git-conventions.md`'s *.gitignore Essentials*, which
  the core never mentions; green again only after a cosmetic core rewording.
- **develop 0014** — the second forced core touch that day: a byte-neutral rewording of the Git
  index entry (`1912cfa`), the core restating nothing from the edited section.
- **verify 0005/0011** — `40ebc1c` (0014, `git-conventions.md`) reddened the check while 0014 sat
  `develop | waiting`, so 0005 AC3 and 0011 AC11, both requiring the drift check green, could not
  close until someone outside both tickets committed the core.

Two costs: README's byte rule plus this red pushes sessions toward cosmetic core edits, and an
acceptance criterion naming a repo-wide check inherits every other ticket's drift.

## Open design question  *(only while `next: design`)*

- **Question:** what does "the core may be stale" key on — (a) the commit time of the *cited
  section* (the heading named in each `` `file.md` → "Heading" `` pointer, compared by content
  hash or by `git log -L`), or (b) an explicit reviewed-at marker in the core that a session bumps
  after confirming the restatement still holds, or (c) something else?
- **Why it blocks specification:** the FRs and the red-able ACs differ entirely between (a) and (b).
- **Settle it with:** `/design`.

## Functional requirements

Placeholder until the design question is settled.

## Acceptance criteria

Placeholder until the design question is settled. Whatever is chosen must keep the guarantee
0003 bought: a change to a section the core *does* restate still reds the check.

## Out of scope

- The core byte-size guard (held in `FINDINGS-HELD.md`, 2026-11-08 entry).

## Notes & decisions

- 2026-11-14 (retro, sprint run-20261109T000911Z): filed from four `FINDINGS.md` entries
  (develop 0015, verify 0005/0011, develop 0014 twice), which the last of them called overdue.
  Also folded here rather than landed in `product-definition-conventions.md`: *an AC requiring a
  repo-wide check green inherits every other change's breakage* — landing it now would itself
  force a cosmetic core touch, the defect this row exists to fix. Land it once this closes.
- 2026-11-15 (person): withdrawn. Filed by the 2026-11-14 retro in breach of retro Step 4's *Filed* rule: these findings come from the tools working on themselves in this conventions repo, which is held until a real project confirms it, never filed. Source entries moved unchanged to `FINDINGS-HELD.md`.
