---
id: "0016"
title: Fix scan-staged-for-secrets.sh failing open when cwd exists but isn't a git repo
type: bug
next:
status: done
qa_level: unit
size: s
created: 2026-09-26
source: agent
parent:
blocked_by: []
relates: ["0004"]
expects:
  - hooks/scan-staged-for-secrets.sh
  - hooks/scan-staged-for-secrets.test.sh
claimed_by:
claimed_at:
touches:
closed: 2026-11-09
---

## Problem

`hooks/scan-staged-for-secrets.sh` fails closed on a missing dependency (`jq`/`git`) and on a
`cwd` that does not exist (FR7/AC10 of item 0004), but not on the narrower case of a `cwd` that
**exists and simply isn't a git working tree**.

Reproduced live while verifying 0004 (2026-09-26, token `af71` — see that item's QA evidence,
*"Residual scope gap found while probing"*): fed the hook a real temp directory (exists, no
`.git`) as `cwd` alongside a `git commit` command envelope. `git diff --cached` (line 67 of the
script) fails inside the hook; its `2>/dev/null || true` swallows the error, `diff_output` comes
back empty, and line 68's `[ -n "$diff_output" ] || exit "$ALLOW"` reads that as "nothing staged"
and exits 0 — silently, with no message, on exactly the class of condition FR7's own text names
("a condition it cannot evaluate") as a fail-closed trigger.

Judged in 0004's verification not to block that ticket's close, because this coincides with cases
where the guarded `git commit` itself would also fail (no repo to commit into), so it doesn't look
like an exploitable bypass on its own — but it is the one sub-case of "unscannable cwd" the shipped
code doesn't cover, and per `security-conventions.md`'s landed principle ("A Security Control That
Cannot Run Blocks"), an unscannable cwd should refuse exactly like a missing dependency does.

## Functional requirements

- FR1 — Distinguish "`git diff --cached` found nothing staged" from "`git diff --cached` could not
  run" — currently both produce an empty `diff_output` and read identically at line 68. Check
  `git -C "$repo_dir" rev-parse --is-inside-work-tree` (or the diff command's own exit status,
  captured rather than discarded by `|| true`) before treating an empty result as "nothing
  staged."
- FR2 — When `repo_dir` is not a git working tree, refuse with a message naming the path and
  citing `security-conventions.md`, in the same style as the existing missing-dependency and
  missing-directory refusals.
- FR3 — The existing behavior is unchanged for every case already covered: no match found in a
  real repo still allows (exit 0); a genuine secret match still refuses (exit 2); a missing `jq`,
  missing `git`, or nonexistent `cwd` still refuses exactly as today.

## Non-functional requirements

| Dimension | Requirement for this item | How it would red | Convention |
|---|---|---|---|
| Security | The fix must not weaken the existing fail-closed behavior for the cases FR3 protects | any of item 0004's AC5/AC6/AC10 regresses | `security-conventions.md` |

## Acceptance criteria

- [x] AC1 — Given a real temp directory that exists but has no `.git`, when fed as `cwd` alongside
      a `git commit` command, then the hook exits 2 (refuse) and names the path.
- [x] AC2 — Given a real git repository with nothing staged, when the hook runs, then it still
      exits 0 (allow) — FR1's distinction must not turn "nothing staged" into a false refusal.
- [x] AC3 — Given a real git repository with a staged secret-shaped match, when the hook runs,
      then it still exits 2 and names the file and line (0004's AC5, unchanged).
- [x] AC4 — Given the hook's `.test.sh`, when the `unit` command runs, then all existing cases
      still pass and a new case covers AC1.

## QA plan

- **Level:** unit — extends `hooks/scan-staged-for-secrets.test.sh`, matching 0004's pattern.
- **Why this level:** a pure input-to-verdict function over a `cwd` string and a staged diff.
- **Specific checks:** `config.yml`'s `unit` command; also drive AC1 live per 0004's verification
  precedent (a stubbed real temp directory, not just the test harness), since 0004's own QA
  evidence notes the value of testing the actual shipped script rather than only its test file.

## Out of scope

- Any other class of "unscannable cwd" beyond "exists but not a git repo" — FR7's text is broader
  than this ticket's scope; this fixes the one specific gap found, not a general audit (that is
  its own item, 0017).

## Notes & decisions

- 2026-09-26 — Filed by `retro`, draining `.claude/backlog/FINDINGS.md` (2026-09-26). The bug and
  its root cause were already fully diagnosed in item 0004's own QA evidence (verified 2026-09-26,
  token `af71`) but not filed as a ticket there, per *A stage writes only the ticket it holds* —
  `verify` correctly recorded what still needed filing without filing it itself. This ticket is
  that filing.
- 2026-11-09 — Built (`develop`, token `e295`). Red test `d38a3d2`, fix `eed3a25`.
  - FR1 is met with the `rev-parse --is-inside-work-tree` branch of the FR's "or", compared
    against the literal `true` — so a cwd *inside* `.git` (which prints `false`, exit 0) also
    refuses. The diff's `|| true` is left as is: once the work tree is proven, an empty diff
    really does mean nothing staged, and capturing the diff's own status would be a second
    "unscannable" class, which is 0017's scope rather than this one.
  - AC1 test (`test_cwd_not_a_repo_blocks`) sets `GIT_CEILING_DIRECTORIES` to the temp dir's
    parent so it stays "not a repo" even if `TMPDIR` sits inside a checkout. AC2 got a new case
    (`test_repo_with_nothing_staged_permitted`): no existing case had a real repo with an
    empty index, since `test_clean_staged_content_permitted` stages a change.
  - **Run:** AC1 red before the fix (exit 0, silent; output at `d38a3d2`), green after; AC1
    driven live against the shipped script with a real `mktemp -d` → exit 2, path named,
    `security-conventions.md` cited. AC3 is the existing `test_aws_key_refused` (file:line
    asserted), unchanged and green. **Reasoned, not run:** deleting the new block reds
    AC1, which is the same state as the pre-fix red run.
  - Whole `unit` suite green (6 runners). `check-commit-identity`, `check-machine-specifics`,
    `check-core-drift` exit 0. `check-convention-links` exits 1 with 7 unresolved references,
    all to `agent-session-conventions.md`/`ai-use-conventions.md` and all from **uncommitted**
    edits to `.tickets/items/0010-*` (`git status`: ` M`; 5 matching lines in the working-tree
    diff, 0 in `HEAD`'s copy). That ticket is in-progress under `[8a9c]`. Not this ticket's red.
- 2026-11-08 — Verified (`verify`, token `6926`). PASS; see QA evidence.

## QA evidence

Verified 2026-11-08, token `6926`, at `24f6ff3` (claim commit; hook unchanged since `eed3a25`).

Conventions: `.` (repo root; `config.yml` `conventions.path: .`)

Command (verbatim, `config.yml` `commands.unit`):
`bash -c 'for t in scripts/*.test.sh hooks/*.test.sh; do "$t" || exit 1; done'` → exit 0;
runner tallies as printed: `6 passed, 0 failed` · `11 passed, 0 failed` · `4 passed, 0 failed` ·
`5 passed, 0 failed` · `19 passed, 0 failed` · `11 passed, 0 failed`. No lint/typecheck is
configured for this repo.

`ac_digest absent — unverifiable` (`./next --ac-digest 0016 --check`: no stamp).

Copy executed: the repo copy of `hooks/scan-staged-for-secrets.sh` (a hook, not a plugin skill).

Dirty set at Step 2: empty. Dirty set at verdict: empty. Intersection with the evidence set:
empty, so this is not advisory.

Evidence set: `hooks/scan-staged-for-secrets.sh`, `hooks/scan-staged-for-secrets.test.sh`,
`.tickets/config.yml`.

**Clause table**

| AC | Clause | Kind | Guard | Mutation → result |
|---|---|---|---|---|
| AC1 | a real temp directory that exists but has no `.git` | Given | `test_cwd_not_a_repo_blocks` (`mktemp -d`, `GIT_CEILING_DIRECTORIES`) | — |
| AC1 | fed as `cwd` alongside a `git commit` command | predicate | same | — |
| AC1 | exits 2 (refuse) | outcome | same | M1 (rev-parse guard → `if false`) → red: `expected exit 2, got 0` |
| AC1 | names the path | outcome | same, `assert_result … "$dir"` | M2 (drop `'%s'`/`$repo_dir` from the message) → red: `expected output to contain '<tmpdir>'` |
| AC2 | a real git repository with nothing staged | Given | `test_repo_with_nothing_staged_permitted` | — |
| AC2 | still exits 0 (allow) | outcome | same | M3 (empty diff → `exit "$REFUSE"`) → red: `expected exit 0, got 2` |
| AC3 | a real git repository with a staged secret-shaped match | Given | `test_aws_key_refused` | — |
| AC3 | still exits 2 | outcome | same (+ generic, PEM cases) | M6 (findings branch → `exit "$ALLOW"`) → 3 red: `expected exit 2, got 0` |
| AC3 | names the file and line | outcome | same, greps `config.yml:2` | M5 (`${current_file}:${new_line}` → `${current_file}`) → red: `expected output to name config.yml:2` |
| AC4 | all existing cases still pass | outcome | `commands.unit` | control run green, all six runners pass |
| AC4 | a new case covers AC1 | outcome | `test_cwd_not_a_repo_blocks` is in the run list | M1 reds it (above) |

Every mutation was applied by exact-string replacement (asserted to match), the diff was checked
non-empty, and the file was restored with `git checkout -- hooks/scan-staged-for-secrets.sh`.
Control run after all mutations: `11 passed, 0 failed`, `git status --porcelain` empty.

**AC1 driven live** against the shipped script: a real `mktemp -d`, a `git commit` envelope,
`GIT_CEILING_DIRECTORIES` at its parent → exit 2, stderr
`Refused: … cwd '<tmpdir>' is not a git working tree.` + `… (security-conventions.md).`

| Row | Check | Result |
|---|---|---|
| AC1 | M1, M2 + live drive | PASS |
| AC2 | M3 | PASS |
| AC3 | M5, M6 | PASS |
| AC4 | unit command, control run | PASS |
| NFR Security: 0004 AC5/AC6/AC10 unchanged | AC5 = M5/M6 above. AC6 (missing dep): M8 (jq check → `true ||`) → red `expected exit 2, got 0`. AC10 (nonexistent cwd): M7 (the `! -d` block → `if false`) stays **green** — the new work-tree check refuses that cwd too (exit 2), so the refusal holds and only the message changes. That is a message assertion `test_cwd_missing_blocks` could add (it asserts no substring), not a gap. | PASS |

Always-on pass (`CONVENTIONS_CORE.md`): bug fix starts from a failing test (`d38a3d2` red before
`eed3a25`); fails loudly with a descriptive message; "a security control that cannot run blocks"
is the fix's whole purpose. Nothing newly reachable: the change only adds a refusal path.

Repo checks: `check-commit-identity`, `check-machine-specifics`, `check-core-drift` exit 0.
`check-convention-links` exits 1, 11 unresolved, all naming files ticket 0010 has not built yet,
from prose in `.tickets/` (0010, 0011, `FINDINGS.md`, and two in this item's own build note).
None touches the hook, and it is already parked (`FINDINGS.md`, 2026-11-08, *check-convention-links
scans `.tickets/items/`*).
