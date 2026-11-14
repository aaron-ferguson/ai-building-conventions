---
id: "0015"
title: Check a project's .gitignore against git-conventions.md's Essentials list
type: feature
next: develop
status: in-progress
qa_level: unit
size: s
created: 2026-09-26
source: agent
parent:
blocked_by: []
relates: ["0004"]
expects:
  - scripts/check-gitignore-essentials.sh
  - scripts/check-gitignore-essentials.test.sh
  - git-conventions.md
claimed_by: "fc2d"
claimed_at: 2026-11-14T22:20:54Z
touches:
  - scripts/check-gitignore-essentials.sh  # new
  - scripts/check-gitignore-essentials.test.sh  # new
  - git-conventions.md
  - CONVENTIONS_CORE.md
---

## Problem

`git-conventions.md`'s *.gitignore Essentials* list (`node_modules/`, `dist/`, `build/`, `.env`,
`.env.*`, `coverage/`, `.DS_Store`, `*.log`) is stated as a minimum every project should have, but
nothing checks a project's actual `.gitignore` against it. Noticed while scoping item 0004
(`.claude/backlog/FINDINGS.md`, 2026-09-14) and parked rather than built there — judged lower
value than 0014's destructive-commands gap because a missing `.gitignore` entry is
self-correcting the first time it causes a problem (an unwanted file shows up in `git status` and
gets added on the spot), whereas a destructive command has already done its damage by the time
anyone notices.

## Functional requirements

- FR1 — A script reads a project's `.gitignore` (path argument, default `.` ) and reports any
  entry from the Essentials list that is not covered — matching the literal pattern or a pattern
  that would already ignore it (e.g. `*.log` covers `debug.log`; `node_modules` with no trailing
  slash still covers `node_modules/`), not just an exact string match.
- FR2 — The script exits non-zero when anything is missing, listing each missing entry and citing
  `git-conventions.md`.
- FR3 — The script exits 0 with an all-clear message when every essential is covered.
- FR4 — A project with no `.gitignore` at all is reported as missing every essential, not
  skipped — an absent file is a stronger failure than an incomplete one.
- FR5 — The script has a sibling `.test.sh` per this repo's established pattern.

## Non-functional requirements

| Dimension | Requirement for this item | How it would red | Convention |
|---|---|---|---|
| Documentation | `git-conventions.md`'s Essentials section names this script, per 0004's FR6 precedent | the section names no script after this ticket closes | `documentation-conventions.md` |

## Acceptance criteria

- [ ] AC1 — Given a `.gitignore` missing `.env`, when the script runs, then it exits non-zero and
      names `.env` as missing.
- [ ] AC2 — Given a `.gitignore` covering every essential (via exact or wildcard patterns), when
      the script runs, then it exits 0.
- [ ] AC3 — Given no `.gitignore` file, when the script runs, then it reports every essential as
      missing rather than erroring or skipping silently.
- [ ] AC4 — Given the script's `.test.sh`, when the `unit` command runs, then all cases pass.

## QA plan

- **Level:** unit — matches this repo's `scripts/*.test.sh` pattern.
- **Why this level:** a pure read-and-match function over a text file.
- **Specific checks:** `config.yml`'s `unit` command; run once against this repo's own
  (nonexistent, per `CLAUDE.md`'s Environments block — "no build, no runtime") `.gitignore` case to
  confirm FR4 doesn't false-positive on a repo that genuinely has nothing to ignore yet.

## Out of scope

- Wiring this as a `SessionStart` hook that runs automatically on every session. This ticket
  ships the checkable script; whether and how it runs automatically is a separate decision, since
  a `SessionStart` hook that scans every project on every session start has a cost profile this
  ticket hasn't evaluated.

## Notes & decisions

- 2026-09-26 — Filed by `retro`, draining `.claude/backlog/FINDINGS.md` (2026-09-14). Ranked below
  0014 in `QUEUE.md`, matching the lower-value judgement the original finding already made.
- **Built 2026-11-14 (`develop`, token fc2d, commits `2ca98a1`, `229d0b8`).** New
  `scripts/check-gitignore-essentials.sh [project_dir] [conventions_dir]` and its `.test.sh` (11
  cases). Two decisions the FRs left open:
  - **The list is read from `git-conventions.md`** (first fenced block under `## .gitignore
    Essentials`), never restated in the script — one concept, one definition. A conventions file with
    no such block → exit 2 rather than an all-clear (fail-closed, as 0017 made the other checks).
  - **Coverage is decided by git, not by a matcher written here (FR1).** Each essential becomes a probe
    path (`*` → `probe`, leading `/` and `**/` and trailing `/` dropped; a trailing-`/` essential is
    probed as a directory) in a scratch repo holding a copy of the project's `.gitignore`, and `git
    check-ignore -q --no-index` answers. So `node_modules` covers `node_modules/`, `.env*` covers both
    `.env` and `.env.*`, and a later `!.env` un-covers `.env`. The probe word is `probe`, not
    `example`, because projects commonly un-ignore `.env.example`.
  - Exit 0 all covered; 1 listing `missing: <entry>` per gap and citing `git-conventions.md` →
    ".gitignore Essentials" (FR2); 2 when the check cannot run (no project dir, no list, no git, a
    fatal `check-ignore`). No `.gitignore` → `no .gitignore in <dir>` plus all 8 missing (FR4, AC3).
  - `git-conventions.md`'s Essentials section now names the script (NFR Documentation).
- **AC → guard (run, red before the script existed: 0 passed, 11 failed; green after: 11 passed):**
  AC1 → "names .env when it is missing" (+ `.env.*` does not cover `.env`, comment and negation cases);
  AC2 → "passes when every essential is listed exactly" and "…covered by equivalent or wider
  patterns"; AC3 → "reports every essential missing when there is no .gitignore" (asserts all 8
  names and `8 of 8`); AC4 → the `unit` command in `config.yml`, green over all seven test files.
- **Mutation sweep, run against the committed script (`git checkout --` restore, tree clean after):**
  never-missing 6 red; no-`.gitignore` message dropped 1 red; final `exit 1`→`0` 6 red; empty-list
  guard removed 1 red; parser reading prose instead of the fence 5 red. **One green:** treating a
  fatal `check-ignore` as "missing" instead of refusing — no case drives `check-ignore` fatal, and
  reasoned, no fixture can without a malformed probe path the derivation never produces. Unguarded.
- **Bash 3.2:** run by hand under `/bin/bash` on the empty and all-covered cases; exit 1 and 0.
- **QA plan substitution.** The plan asks to run it on this repo as a "nonexistent `.gitignore`" case
  to confirm FR4 "doesn't false-positive". The premise is stale: this repo has a `.gitignore`, and it
  covers only `.DS_Store`. Run: `scripts/check-gitignore-essentials.sh .` → exit 1, 7 of 8 missing.
  That is the contract FR4/AC3 and the convention ("every project should ignore at minimum") state,
  not a false positive, so this repo's own `.gitignore` was **not** changed (out of scope). Whether a
  documentation repo should be exempt is a question for `queue`, not something built here.
- **Core drift.** Editing `git-conventions.md` reddened `check-core-drift.sh` (staleness is commit
  time only). Re-read the core's Git section: it does not restate the Essentials list. Cleared with
  a commit rewording the push bullet's deploy-trigger clause (an awkward double possessive this same
  gate's 0011 compression introduced), core 18,582 → 18,577 bytes. Finding parked (`40c658f`).
- **Repo checks at hand-off, run:** machine-specifics, commit-identity, core-drift exit 0; links exits
  1 on 3 quoted-mutation references in `.tickets/items/` (0006, 0011, 0017), none from this ticket.
