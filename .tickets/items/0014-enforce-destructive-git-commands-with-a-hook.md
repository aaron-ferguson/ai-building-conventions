---
id: "0014"
title: Enforce git-conventions.md's Destructive Commands list with a PreToolUse hook
type: feature
next:
status: done
qa_level: unit
size: m
created: 2026-09-26
source: agent
parent:
blocked_by: []
relates: ["0004"]
expects:
  - hooks/block-destructive-git-commands.sh
  - hooks/block-destructive-git-commands.test.sh
  - .claude/settings.json
  - git-conventions.md
  - README.md
claimed_by:
claimed_at:
touches:
closed: 2026-11-15
---

## Problem

`git-conventions.md`'s *Destructive Commands* section names a closed, fully enumerable set of
command shapes — exactly the kind of rule item 0004 proved a `PreToolUse`/`Bash` hook can enforce
— and none of it is covered by either hook 0004 shipped (`block-sweeping-git-stage.sh` only
refuses sweeping `add`/`commit`/bare `stash`; `scan-staged-for-secrets.sh` only scans staged
content). Today these five shapes are prose only:

- `git push --force` / `git push -f`
- `git reset --hard`
- `git commit --amend` on a published (already-pushed) commit
- `git rebase` on a shared branch
- any `--no-verify`

Noticed while scoping 0004 (`.claude/backlog/FINDINGS.md`, 2026-09-14) and not built there since it
was outside that ticket's own acceptance criteria.

## Functional requirements

- FR1 — A `PreToolUse` hook on `Bash` refuses `git push --force` and `git push -f` in any command
  form (bare, chained, with other flags), naming `git-conventions.md` and the safer alternative
  (`--force-with-lease`, or asking first) in its refusal message.
- FR2 — The same hook refuses `git reset --hard`, per the same file.
- FR3 — The same hook refuses any `--no-verify` flag on a git command.
- FR4 — The same hook refuses `git commit --amend`. Unlike FR1–FR3, "amend" is only destructive
  when the commit being amended is already published — decide in `develop` whether the hook can
  cheaply distinguish local-only from published commits (e.g. via `git status` / the upstream
  tracking ref) or whether it refuses amend unconditionally and documents the false-positive as
  the accepted cost, the same tradeoff item 0004's Notes & decisions made for its own
  not-a-shell-parser hooks.
- FR5 — `git rebase` against a branch with an upstream tracking ref is refused; a rebase with no
  upstream (a fresh local branch) is permitted.
- FR6 — The hook has a sibling `.test.sh` per this repo's established pattern, with one case per
  FR asserting the refusal and one case per FR asserting the safe form is permitted, following
  0004's precedent (`hooks/block-sweeping-git-stage.test.sh`).
- FR7 — The hook is wired into `.claude/settings.json` alongside 0004's two hooks.
- FR8 — `git-conventions.md`'s *Destructive Commands* section states that a hook enforces it and
  names the script, per 0004's FR6 precedent.
- FR9 — Per `security-conventions.md`'s now-landed "A Security Control That Cannot Run Blocks"
  principle, the hook fails closed on a missing dependency (`jq`) or an unscannable input, exactly
  as 0004's two hooks do — this is not optional just because the new hook enforces git hygiene
  rather than a secrets control; the principle is not scoped to secrets.

## Non-functional requirements

| Dimension | Requirement for this item | How it would red | Convention |
|---|---|---|---|
| Security | The hook fails closed per FR9 | a missing `jq` produces a refusal, not a silent allow | `security-conventions.md` |
| Dependencies | POSIX shell using tools already on a stock macOS/Linux, matching 0004 | a hook that needs an install is a hook not running on the machine that needed it | `dependency-conventions.md` |
| Documentation | FR8 lands in the same change as the hook | `git-conventions.md` names no script after this ticket closes | `documentation-conventions.md` |

## Acceptance criteria

- [x] AC1 — Given the hook installed, when `git push --force` or `git push -f` runs, then it is
      refused and the message names `git-conventions.md`.
- [x] AC2 — Given the hook installed, when `git push --force-with-lease` runs, then it is permitted.
- [x] AC3 — Given the hook installed, when `git reset --hard` runs, then it is refused.
- [x] AC4 — Given the hook installed, when any git command carries `--no-verify`, then it is
      refused.
- [x] AC5 — Given the hook installed, when `git commit --amend` runs, then it is handled per the
      FR4 decision made in `develop` (refused unconditionally, or refused only when the current
      branch has an upstream and the commit being amended is already pushed) — record which in
      Notes & decisions.
- [x] AC6 — Given the hook installed, when `git rebase` runs on a branch with an upstream tracking
      ref, then it is refused; when run on a branch with no upstream, it is permitted.
- [x] AC7 — Given the hook's `.test.sh`, when the `unit` command runs, then all cases pass,
      including a missing-`jq` case asserting a refusal (per FR9).
- [x] AC8 — Given `.claude/settings.json`, when it is read, then it wires this hook alongside
      0004's two.
- [x] AC9 — Given `git-conventions.md`'s *Destructive Commands* section, when it is read, then it
      names this hook.

## QA plan

- **Level:** unit — hook script with the repo's sibling-`.test.sh` pattern, matching 0004.
- **Why this level:** each check is a pure input-to-verdict function over a command string, no
  runtime to integrate with.
- **Specific checks:** `config.yml`'s `unit` command; AC1–AC6 also driven by hand in a live
  session per 0004's precedent, since a hook that passes its own test and is mis-wired in
  `settings.json` looks identical from the test alone.

## Out of scope

- Detecting "published" via anything beyond the upstream tracking ref (e.g. querying the remote
  to see if the exact SHA is reachable there) — FR4/FR5 use the cheap, local signal only.
- A real shell parser. Same tradeoff 0004 accepted: obfuscated commands (subshells, `eval`,
  unusual quoting) can evade this, same as 0004's two hooks.

## Notes & decisions

- 2026-09-26 — Filed by `retro`, draining `.claude/backlog/FINDINGS.md` (2026-09-14, "Destructive
  Commands hook gap", noticed while scoping 0004 and parked rather than built there).
- 2026-11-14 — develop (token 32c9), commits `0a127b6` (red tests), `712da5c` (hook), `40ebc1c`
  (docs). **FR7 / AC8 not done — see *Waiting on*.**
  - **FR4 / AC5 decision: amend is refused only when published.** The hook runs
    `git merge-base --is-ancestor HEAD <upstream>` in the target repository: HEAD already on the
    upstream → refused; ahead of it, or no upstream at all → permitted; a repository it cannot
    check (not a work tree, an upstream ref that does not resolve) → refused, fail closed. The
    distinction is cheap and local, and refusing unconditionally would have blocked amending the
    98 unpushed commits this repo carried at claim time.
  - **FR5:** the branch checked is the *current* one. A detached HEAD (a rebase already under way,
    so `--continue`/`--abort`) has no upstream and is permitted. The two-argument
    `git rebase <upstream> <branch>` form is judged on the current branch, not `<branch>` — a gap,
    accepted under the not-a-shell-parser scope.
  - **The target repository** is the envelope's `cwd`, moved by a chained `cd <dir>` and by
    `git -C <dir>`; a `cd` it cannot resolve (`cd -`, a variable, a quoted path) leaves it unknown,
    so a following amend/rebase is refused.
  - **Beyond the FRs, same rule:** `+<refspec>` force push, `-f` inside a short cluster (`-uf`), and
    `git commit -n` (the short form of `--no-verify`). Quoted text is dropped before scanning, so a
    commit message or heredoc body mentioning `--force` is not refused — 0004's
    `block-sweeping-git-stage.sh` does not do this and would refuse e.g. a heredoc body line
    reading `git add .`; not fixed here (out of scope).
  - **Not covered, and not in the section's list:** `git pull --rebase` / `pull.rebase=true`,
    `git push --mirror` / `--delete`, `git clean -f`, `git checkout -- .`.
  - **Test helper:** the envelope encodes with `jq -Rs`, not the sibling's `jq -R` — `-R` turns a
    multi-line command into one JSON string per line, and the heredoc case went red on that.
  - **Mutations — run, not reasoned:** with everything committed, each of these was applied to the
    hook, the suite run, and the file restored from a copy (`git status` clean after): drop the
    `--hard` check (1 red), allow a published amend (3), allow a rebase with upstream (2), drop the
    `jq` guard (1), drop the `+refspec` case (1), break quote stripping (3). Final run 33/33.
  - **Whole suite:** `config.yml`'s `unit` green. `check-commit-identity`, `check-machine-specifics`
    green. `check-convention-links` exits 1 on three `CONVENTIONS_COR.md` references in items
    0006/0011/0017 — the baseline red already parked in `FINDINGS.md` (2026-11-14), not this
    ticket's.
  - **`check-core-drift.sh` reports one drift after `40ebc1c`** — `git-conventions.md` now newer
    than the core — though the core's Git section restates nothing from *Destructive Commands*:
    the commit-time-only staleness already parked in `FINDINGS.md` (2026-11-14, develop 0015). Left
    as is; the session that finishes FR7 decides whether a core touch is warranted.
  - **Live drive (QA plan) not done:** the hook is not wired, so no session can exercise it yet.
- 2026-11-14 — develop (token 2359), re-entry after the *Waiting on* was answered.
  - **FR7 / AC8:** `.claude/settings.json` at `70e2fb5` (the person's commit) lists
    `block-destructive-git-commands.sh` as the third `PreToolUse` → `Bash` hook, after
    `block-sweeping-git-stage.sh` and `scan-staged-for-secrets.sh`. Read, not edited.
  - **Live drive, run (this session started after `70e2fb5`):** the harness refused
    `git -C /tmp/does-not-exist-0014 reset --hard`, `… push -f`, `… commit --no-verify -m x`,
    and `git rebase --abort` on `main` (upstream `origin/main`), each one naming
    `git-conventions.md`. `git -C /tmp/does-not-exist-0014 push --force-with-lease` passed the hook
    and failed in git (`cannot change to …`, exit 128). The nonexistent `-C` path made each
    command harmless if it got through. The published-amend case was **not** live-driven:
    HEAD here is ahead of upstream, so the hook would allow the amend and it would rewrite a real
    commit. The unit suite covers that case (AC5).
  - **Core drift, by the person's decision:** CONVENTIONS_CORE.md's Git section was re-read
    against `40ebc1c`'s *Destructive Commands* paragraph. The core restates nothing from that
    section. Its four Git bullets cover committing, message style, staging and pushing, and its
    index entry still points there correctly. So no rule needed changing. `1912cfa` is the
    minimal re-review commit: the index entry `(destructive commands, branch management)` became
    `(enforced destructive commands, branches)`. Both are 39 bytes, so the core stays at 18,577
    bytes (README's byte rule).
  - **Whole tree at `1912cfa`:** `config.yml` `unit` green (8 suites, the hook's 33/33);
    `check-core-drift`, `check-commit-identity`, `check-machine-specifics`,
    `check-convention-links` all exit 0. That unblocks 0005 AC3 and 0011 AC11.
- 2026-11-14 — verify (token 81e6, sprint run-20261109T000911Z): **PASS, closed.** Every AC
  re-checked from this round's own evidence. The develop mutation table was re-run as eleven
  requirement mutations, not inherited, and the live drive was repeated in this session
  (*QA evidence*). `ac_digest` is absent, so the criteria could not be digest-checked.

## Waiting on

- **Answered 2026-11-14** — the person added the entry and committed it at `70e2fb5`. Kept
  below as the record of what was asked.
- ~~**Aaron:**~~ the harness refused this session's `Edit` to `.claude/settings.json` ("Claude requested
  permissions to write to …/.claude/settings.json, but you haven't granted it yet"); it was not
  routed around, since that file is what configures the hooks. Add this as the third entry of the
  `PreToolUse` → `Bash` `hooks` array (after `scan-staged-for-secrets.sh`, with a comma on that
  line), commit it, then start a new session (hooks load at session start) and hand back to
  `/develop 0014` — or approve the write in an interactive `/develop 0014` session:

  ```json
  { "type": "command", "command": "bash \"$CLAUDE_PROJECT_DIR\"/hooks/block-destructive-git-commands.sh" }
  ```

  Then AC8 holds and the README's "This repo wires them" is true again for all three hooks.

## QA evidence

### Verify 2026-11-14 (token 81e6, sprint run-20261109T000911Z) — PASS

Conventions: `.` (repo root, `config.yml` `conventions.path`)
Level: `unit` (frontmatter; QA plan agrees). No lint or typecheck is configured. Command run as
configured, verbatim: `bash -c 'for t in scripts/*.test.sh hooks/*.test.sh; do "$t" || exit 1; done'`
→ exit 0; per-file tallies `8 passed, 0 failed` · `18` · `4` · `11` · `6` · `33` · `19` · `11`
(each `, 0 failed`). HEAD `262869e`. Tree at Step 2: clean, so the dirty set is empty and the
verdict is not advisory.
`./next --ac-digest 0014 --check` → `ac_digest absent — unverifiable: no stamp to compare the criteria against`.

Clause table: AC1 hook installed / `push --force` refused / `push -f` refused / message names
`git-conventions.md` · AC2 installed / `--force-with-lease` permitted · AC3 installed / `reset --hard`
refused · AC4 installed / *any* git command with `--no-verify` refused (two commands: `commit`,
`push`) · AC5 installed / amend handled per FR4 decision / decision recorded (refused only when
published) · AC6 installed / rebase with upstream refused / rebase without upstream permitted · AC7
unit command / all cases pass / missing-`jq` refusal case · AC8 `settings.json` / wires this hook /
alongside 0004's two · AC9 *Destructive Commands* / names this hook.

Mutations: applied to `hooks/block-destructive-git-commands.sh` (committed), restored from a copy
after each one, `cmp` confirming the edit landed. Control afterwards was `33 passed, 0 failed`, and
`git status --porcelain` was empty.

| AC | Evidence (paths) | Requirement mutation → red | Result |
|---|---|---|---|
| AC1 | `hooks/block-destructive-git-commands.test.sh` force cases; live: `git -C <nonexistent> push -f` refused by the harness, naming `git-conventions.md` | M1 drop `--force` → 3 red; M2 drop `-f` cluster → 3 red; M3 drop `git-conventions.md` from message → 17 red | pass |
| AC2 | test `permits 'git push --force-with-lease'`; live: passed the hook, git exit 128 on the missing dir | M4 refuse every `--*` push flag → 1 red | pass |
| AC3 | test `refuses 'git reset --hard'`; live refused | M5 → 1 red | pass |
| AC4 | tests for `commit --no-verify`, `push --no-verify`, `commit -n`; live `commit --no-verify` refused | M6 → 2 red (both commands) | pass |
| AC5 | Notes: "amend is refused only when published"; tests published/unpushed/no-upstream/cd/-C/no-repo | M7 allow published → 3 red; M8 refuse unconditionally → 2 red | pass |
| AC6 | tests with/without upstream; live `git rebase --abort` on `main` (upstream `origin/main`) refused | M9 allow with upstream → 2 red; M10 refuse without upstream → 1 red | pass |
| AC7 | unit command exit 0, hook 33/33, incl. `blocks the command when jq is missing` | M11 drop `jq` guard → 1 red | pass |
| AC8 | `jq` over `.claude/settings.json` → `PreToolUse`/`Bash`: sweeping-stage, scan-secrets, destructive (`70e2fb5`); the live refusals above prove it is wired | — (read; the live drive is the behavioural guard) | pass |
| AC9 | `git-conventions.md` *Destructive Commands*: "Enforced by `hooks/block-destructive-git-commands.sh`" | — (read) | pass |
| NFR Security | fails closed: missing `jq`, non-JSON, unterminated quote, uncheckable repo → exit 2 | M11 → red | holds, guarded |
| NFR Dependencies | bash, jq, sed, cat, git only — same set as 0004's hooks | — | holds, unguarded |
| NFR Documentation | FR8 landed in `40ebc1c` with the hook | — (prose) | holds, unguarded |
| Always-on | `1912cfa` core touch: index wording only, 39→39 bytes; `check-core-drift.sh` exit 0 | — | holds |

Live drive caveat, as develop recorded: the published-amend case was not driven live. HEAD here is
ahead of its upstream, so the hook would allow it and a real commit would be rewritten. The unit
cases M7 and M8 cover it.
