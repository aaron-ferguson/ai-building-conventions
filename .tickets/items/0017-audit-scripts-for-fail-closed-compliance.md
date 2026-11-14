---
id: "0017"
title: Audit this repo's scripts for compliance with "a security control that cannot run blocks"
type: chore
next: verify
status: in-progress
qa_level: verify
size: s
created: 2026-09-26
source: agent
parent:
blocked_by: []
relates: ["0004", "0013", "0016"]
expects:
  - scripts/check-convention-links.sh
  - scripts/check-core-drift.sh
  - scripts/check-machine-specifics.sh
claimed_by: "bbd7"
claimed_at: 2026-11-14T22:13:57Z
touches:
---

## Problem

The owner's 2026-09-21 ruling on item 0004 — *"Security is much more important than frustration,
and someone who does not want to take security seriously can use a different toolkit"* — landed as
a general principle in `security-conventions.md` ("A Security Control That Cannot Run Blocks") and
is cited from `CONVENTIONS_CORE.md`. That ticket's own Notes & decisions name the scope explicitly:
*"every guard in this suite needs auditing against this rule, and any dependency a security hook
needs becomes a hard prerequisite rather than an optional enhancement."*

Only the two hooks item 0004 built (`block-sweeping-git-stage.sh`, `scan-staged-for-secrets.sh`)
have actually been checked against the rule — and one of them, `scan-staged-for-secrets.sh`, was
still found to have a gap after that check (see item 0016). The remaining scripts under
`scripts/` (`check-convention-links.sh`, `check-core-drift.sh`, `check-machine-specifics.sh`) have
never been read against this question. `check-commit-identity.sh` is excluded — its own
fail-open-vs-intentional question is item 0013's, a design decision rather than an audit finding.

## Functional requirements

- FR1 — For each of `check-convention-links.sh`, `check-core-drift.sh`, and
  `check-machine-specifics.sh`: identify every point where the script could fail to complete its
  check (a missing dependency, an unreadable file, a `2>/dev/null || true` or similar swallowed
  error) and state, for each, whether the current behavior on that failure is "blocks" or "allows
  silently."
- FR2 — Where a script currently allows silently on a condition it cannot evaluate, either fix it
  to block (matching the pattern in `hooks/scan-staged-for-secrets.sh`'s dependency checks) or
  record in this ticket's Notes & decisions why that script's failure mode is not a security
  control in the sense the rule addresses — these are consistency/drift checkers over the repo's
  own documentation, not gates on a live action, and the rule's applicability to that class of
  script is itself part of what this audit settles.
- FR3 — Where FR2 finds a real gap and fixes it, the fix carries its own test case in that script's
  existing `.test.sh`.

## Non-functional requirements

| Dimension | Requirement for this item | How it would red | Convention |
|---|---|---|---|
| Documentation | The audit's findings (covered / gap-and-fixed / not-applicable-and-why) are recorded per script | a reader of this ticket cannot tell what was checked | `documentation-conventions.md` |

## Acceptance criteria

- [ ] AC1 — Given this ticket's Notes & decisions, when read, then each of the three named scripts
      has a stated verdict: blocks correctly, fixed, or not-applicable-with-reason.
- [ ] AC2 — Given any script fixed under FR2, when its `.test.sh` runs, then a new case exercises
      the failure condition and asserts the refusal.
- [ ] AC3 — Given the full `unit` command, when it runs after this ticket's changes, then it is
      green.

## QA plan

- **Level:** verify — the audit itself is a read-and-judge pass with no single mechanical check;
  any FR2 fixes are covered by their own `.test.sh` cases at `unit` level.
- **Why this level:** "does this failure mode count as a security control" is a judgment call per
  script, not something a runner decides.
- **Specific checks:** read each script in full against FR1's question; run `unit` after any fix.

## Out of scope

- `check-commit-identity.sh` — covered by item 0013's design decision instead.
- Any hook not yet written (item 0014's destructive-commands hook, item 0016's fix) — those carry
  their own fail-closed requirement in their own FRs, checked when they're built.

## Notes & decisions

- 2026-09-26 — Filed by `retro`, closing the "scope beyond 0004" half of the fail-closed lesson
  parked in `.claude/backlog/FINDINGS.md` (2026-09-21). The principle itself was already landed in
  `security-conventions.md` and `CONVENTIONS_CORE.md` by the session that closed 0004; this ticket
  is the follow-through the finding named but the writing session correctly did not perform itself
  (`CONCURRENCY.md` — *a stage writes only the ticket it holds*).
- 2026-11-14 — **Build notes (develop, token `010c`).** Audit verdicts per script (AC1). "Run" = observed
  this session; "reasoned" = read from the code, not executed.

  **`check-machine-specifics.sh` — FIXED.** It *is* a security control in the rule's sense: it guards
  the publication boundary of a public remote against home paths, which carry a username.
  | Failure point | Before | After | Evidence |
  |---|---|---|---|
  | target dir missing | blocks (exit 2) | unchanged | reasoned |
  | `grep -r` hits an unreadable file (grep exit 2) | **allows silently** — stderr line, then "No machine-specific paths found.", exit 0 | blocks, exit 2, "could not scan" | run: new case `refuses when a file cannot be read` red before `34c6efe`, green after it |
  | `grep` absent from PATH (exit 127) | allows silently (empty output) | blocks — same `> 1` status check | reasoned |

  **`check-convention-links.sh` — FIXED.** Not a gate on a live action, but its failure mode is the
  conventions (security ones included) silently not loading on Linux, and `coding-conventions.md`
  "Fail Loudly and Early" applies to any script whatever the security reading — so fixed rather than
  exempted.
  | Failure point | Before | After | Evidence |
  |---|---|---|---|
  | conventions dir missing | blocks (exit 2) | unchanged | reasoned |
  | named workspace dir missing | **allows silently** (`[ -d ] \|\| continue`) | blocks, exit 2, "workspace dir not found" | run: new case |
  | pass 1 grep hits an unreadable file | **allows silently** — "All convention links resolve." | blocks, exit 2, "could not scan" | run: new case, isolated in `c9b5b84` so pass 2 cannot mask it |
  | pass 2 grep hits an unreadable file | **allows silently** | blocks, exit 2 | run: new case |
  | `find` over an unreadable subdir (line 48) | blocks — refs into it read as unresolved, exit 1; message misattributes the cause | unchanged | reasoned |
  | classifier `grep` (`is_link`/`exists`) erroring | reads as "not a link" → skip | unchanged; the known trigger (dash-leading names) is already guarded by `--` and the test harness's tool-error check | reasoned |
  | `grep` absent from PATH | allows silently | blocks via the status check | reasoned |

  **`check-core-drift.sh` — NOT APPLICABLE, with reason.** It guards documentation consistency — the
  core's restatements against their sources — not a live action and not a publication boundary. The
  worst a skipped pass lets through is a stale restatement, never a secret, an identity or an unsafe
  action; that is the class FR2 names as outside the rule.
  | Failure point | Behaviour | Evidence |
  |---|---|---|
  | dir or `CONVENTIONS_CORE.md` missing | blocks (exit 2) | reasoned |
  | core unreadable | pointer grep empty → exit 2 "no pointers found" — blocks | reasoned |
  | a cited source unreadable | headings empty → every pointer into it reported unresolved, exit 1 — blocks | reasoned |
  | `git log` for the core fails (no git, not a repo) — `2>/dev/null \|\| true` | skips staleness, **announced** on stdout, exit 0; documented in the header as intended for fixtures | reasoned |
  | `git log` empty for one source (untracked) | skips that file silently | reasoned; documented in the header |
  The two `|| true` sites are allows, but announced or documented and outside the rule's subject, so left
  as they are. A refinement that told "git missing" from "no history" is possible and not asked for here.

  **Mutation table (all run, committed code, restored with `git checkout --`, control run green after):**
  | Mutation | Result |
  |---|---|
  | machine-specifics: `-gt 1` → `-gt 99` | red (1 fail) |
  | links: `refuse_if_unscanned` `-le 1` → `-le 99` | red (2 fails) |
  | links: drop pass-2 refusal | red (1 fail) |
  | links: drop pass-1 refusal | **green at first** — the fixture's workspace contained the conventions dir, so pass 2 refused on the same file. Test fixed to scan a separate workspace; re-run red (1 fail) |
  | links: workspace-missing `exit 2` → `continue` | red (1 fail) |

  **Unit (AC3):** the `config.yml` `unit` command green after the fixes. **Repo checks:** commit-identity,
  machine-specifics and core-drift exit 0. `check-convention-links.sh` exits 1 with 21 references to the
  not-yet-written `ai-use-conventions.md` in `.tickets/` — identical count in a clean worktree at the
  pre-change HEAD, so pre-existing, and already parked in `.tickets/FINDINGS.md` (2026-11-08). Not this
  ticket's to fix.

  **Test precondition worth knowing:** the unreadable-file cases rely on `chmod 000` denying read,
  which root ignores; each case fails loudly ("still readable … proves nothing") rather than passing
  in that environment.


## QA evidence

2026-11-14 — verify, token `bbd7`. **PASS.**

Conventions: `.` (repo root — `config.yml` `conventions.path: .`, the directory holding `CONVENTIONS_CORE.md`)
Command: `bash -c 'for t in scripts/*.test.sh hooks/*.test.sh; do "$t" || exit 1; done'` → exit 0
Level: `verify` (frontmatter and QA plan agree). `ac_digest absent — unverifiable` (no stamp on the item).
Tree: `git status --porcelain` empty at Step 2 and after the last check — dirty set empty, intersection empty, not advisory.
Copy executed: the repo's own `scripts/` (no plugin copy involved).

**Clause table**

| AC | Clause | Kind | How checked |
|---|---|---|---|
| AC1 | "Given this ticket's Notes & decisions, when read" | Given | read the 2026-11-14 build notes in full |
| AC1 | "each of the three named scripts" | quantifier (3) | one verdict found per script: machine-specifics FIXED, convention-links FIXED, core-drift NOT APPLICABLE + reason |
| AC1 | "blocks correctly, fixed, or not-applicable-with-reason" | object | each verdict is one of the three; core-drift carries its reason (doc consistency, not a live action or publication boundary) |
| AC2 | "Given any script fixed under FR2" | Given / quantifier (2) | both fixed scripts checked separately: `check-machine-specifics.sh`, `check-convention-links.sh` |
| AC2 | "its `.test.sh` runs" | predicate | ran `scripts/check-machine-specifics.test.sh` (6/0) and `scripts/check-convention-links.test.sh` (14/0) |
| AC2 | "a new case exercises the failure condition" | object | new cases in `git show 34c6efe` / `8dfcb8b` / `c9b5b84`: unreadable file (machine-specifics); missing workspace, unreadable file in conventions dir, unreadable file in workspace (links) |
| AC2 | "asserts the refusal" | object | each case asserts exit 2 plus message (`could not scan` / `workspace dir not found`); mutations below make each one go red |
| AC3 | "Given the full `unit` command ... after this ticket's changes" | Given | the configured command, as configured, at HEAD `d626a23`+claim |
| AC3 | "it is green" | predicate | exit 0; per-file tallies 8/0, 14/0, 4/0, 6/0, 19/0, 11/0 |

**Mutations (re-run by verify on committed code, each restored with `git checkout -- <path>`, diff non-empty for each)**

| Mutation | Result |
|---|---|
| `scripts/check-machine-specifics.sh`: `"$grep_status" -gt 1` → `-gt 99` | red — `5 passed, 1 failed` (`refuses when a file cannot be read`: expected exit 2, got 0) |
| `scripts/check-convention-links.sh`: `refuse_if_unscanned` `-le 1` → `-le 99` | red — `12 passed, 2 failed` (both unreadable cases) |
| links: pass-1 `refuse_if_unscanned` call → `:` | red — `13 passed, 1 failed` (conventions-dir case only) |
| links: pass-2 `refuse_if_unscanned` call → `:` | red — `13 passed, 1 failed` (workspace case only) |
| links: workspace-missing `exit 2` → `continue` | red — `13 passed, 1 failed` (`refuses a workspace dir that does not exist`) |
| control after restore | `6 passed, 0 failed`; `14 passed, 0 failed`; tree clean |

**Evidence table**

| Row | How checked | Result |
|---|---|---|
| AC1 | read Notes & decisions; checked the "reasoned" rows against `scripts/check-core-drift.sh`, `scripts/check-convention-links.sh`, `scripts/check-machine-specifics.sh` (e.g. unreadable core → empty pointers → exit 2; unreadable source → empty headings → exit 1) | pass — all three verdicts present and match the code |
| AC2 | the new cases plus the five mutations above | pass — every fixed failure condition has a case that goes red when its refusal is removed |
| AC3 | the configured `unit` command | pass — exit 0 |
| NFR Documentation | same read as AC1: covered / fixed / not-applicable-with-reason recorded per script | holds; **unguarded** — prose, and no check could catch this row being broken (judgement, as the QA plan states) |
| Always-on (`CONVENTIONS_CORE.md`) | TDD order in the build notes (case red before `34c6efe`); fail-loudly is the point of the change; commits staged by path; `scripts/check-commit-identity.sh` exit 0 | pass |
| Repo checks | commit-identity 0, machine-specifics 0, core-drift 0; convention-links exit 1, 22 unresolved | not this ticket's: 21 × `ai-use-conventions.md` in `.tickets/` (parked 2026-11-08) + 1 × `ai-building-conventions/CONVENTIONS_COR.md` quoted as a mutation in 0006's QA evidence — also present at pre-change `34c6efe~1` in a detached worktree. The build notes' "21 references to `ai-use-conventions.md`" mixes the two up; the total is the same at that commit |

Security: no auth, credentials or data-visibility surface; nothing new reachable — both scripts only exit earlier, with a refusal.
