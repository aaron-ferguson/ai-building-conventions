---
id: "0006"
title: Decide how the conventions are distributed and make them machine-portable
type: feature
next: design
status: ready
qa_level: verify
size: m
created: 2026-08-26
source: external:email-2026-08-14-bozidar
parent:
blocked_by: []
relates: ["0004", "0007"]
expects:
  - README.md
  - CLAUDE.md
  - CONVENTIONS_CORE.md
  - companies/_template.md
claimed_by:
claimed_at:
touches:
ac_digest: AC1=2beab76c AC2=b66457da AC3=ed9e40df AC4=5ab1e8ea AC5=d48e2acc AC6=0ae613ad
---

## Problem

The conventions are wired into a project by an `@` import of an **absolute path**. The parent
`CLAUDE.md` reads:

```markdown
## Conventions
@/Users/aaronferguson/Documents/AI/ai-building-conventions/CONVENTIONS_CORE.md
```

That works on exactly one machine, for one username, on one OS. Anyone else who clones the public
repo gets a set of documents with no supported way to make a session load them, and the repo's own
`README.md` is the only thing standing in for an install path.

> "Currently looks like single-user tailored, references paths that work on just your machine …
> Consider: Structuring this such that you can have a repo checked out to .claude top-level
> directory with relative paths that work on my machine too. Alternatively, if this is something
> we'd want to share company-wide you can publish it to marketplace as a plugin (automatic updates
> and all that jazz would work out of the box)."
> — email thread *AI Building Conventions*, 2026-08-14

Aaron's stated goal, in the same thread on 2026-08-21: *"This is a system for me to make my AI
usage well-based in principles. I'm trying to organize it in a way that it could be shared
(machine, OS, and company agnostic) but there are still some kinks to work out."*

So the **goal** is settled — portable by design, personal for now — and the **mechanism** is not.
This compounds quietly: every new project wired up adds another absolute path that a future move
has to find and rewrite, which is the same class of problem the repo already hit once when the
directory moved out of iCloud.

## Open design question  *(only while `next: design`)*

- **Question:** how is the core wired so that it loads in a desktop-app-only setup, not just after a
  terminal approval? The 2026-11-09 decision (per-project relative import, sibling layout; FR2, AC3)
  has to be confirmed or replaced.
- **Candidates:** (a) one import in the user-level `~/.claude/CLAUDE.md` (the person wants the
  conventions in every project); (b) the conventions cloned inside each project, so the import is not
  external; (c) keep the sibling layout and document a one-time terminal approval.
- **Facts so far:** the memory docs (https://code.claude.com/docs/en/memory, read 2026-12-12) describe
  the approval dialog only for interactive terminal sessions; say user-scope memory imports load
  without it, Cowork desktop sessions excepted; and resolve relative paths from the containing file,
  so (a) need not name a username. They say nothing about the desktop Code tab.
- **Verified 2026-12-12:** (a) loads in the desktop Code tab with no approval prompt (see
  *Notes & decisions*). **Still untested:** (a) on a machine with a different username or
  checkout location, and how `README.md` states it given FR1 and FR5's no-absolute-path rule.

## Functional requirements

Re-derived from the 2026-11-09 design decision (*Notes & decisions*): **checkout-relative, sibling
layout, committed to as the mechanism** — no plugin is built from this repo.

- FR1 — A project on a machine that is not Aaron's can wire itself to these conventions by
  following `README.md` alone, with no path edited to match a username, a home directory, or an OS.
- FR2 — `README.md`'s wiring section prescribes cloning this repo as a **sibling of the projects
  that use it** and importing it with a path **relative to the importing `CLAUDE.md`**
  (`@../ai-building-conventions/CONVENTIONS_CORE.md` for a project one level down; one more `../`
  per level of nesting). It replaces the `@[path-to]/…` placeholder, which leaves the absolute
  path as the reader's obvious choice.
- FR3 — `README.md` gives the update path (`git pull` in the conventions checkout; a new session
  picks it up) and states what happens when the conventions directory moves: a relative import
  breaks silently, the session runs **without the conventions loaded**, and the fix is to move the
  checkout back beside its projects or rewrite the one import.
- FR4 — `README.md` gives the migration for a project already wired by absolute path: replace the
  one `@` line with the relative form, then run `scripts/check-convention-links.sh` from this repo.
- FR5 — No wiring instruction in a tracked file contains an absolute home path (0002's guard,
  `scripts/check-machine-specifics.sh`); this item leaves that check passing.
- FR6 — `CLAUDE.md`'s Profile and Environments blocks stay as they are, because the mechanism
  ships nothing installable: no release, no tag, no deployable artifact. The decision confirms
  rather than changes them, and the item records that it checked.

## Non-functional requirements

| Dimension | Requirement for this item | Convention |
|---|---|---|
| Documentation | The install, update and move paths are the README's job and land in the same change | `documentation-conventions.md` |
| Dependencies | Adoption needs `git` and nothing else — no package manager, runtime or plugin install | `dependency-conventions.md` |
| Deprecation | Checkout-relative is the committed mechanism, not a stepping stone; no replacement is planned, so no projects are stranded on an interim form | `deprecation-conventions.md` |
| Privacy & data | Nothing is packaged; the published surface remains the tracked files, which `scripts/check-machine-specifics.sh` and the `company: none` rule already guard | `data-privacy-conventions.md` |

## Acceptance criteria

- [ ] AC1 — Given a clean machine or user account with a different username and no prior setup, when `README.md`'s wiring instructions are followed literally into a test project cloned beside this repo, then a session in that project loads `CONVENTIONS_CORE.md`, and the walkthrough's result is written into *Notes & decisions*.
- [ ] AC2 — Given every tracked file, when `scripts/check-machine-specifics.sh` and `scripts/check-convention-links.sh` are run, then the first exits zero and the second reports no unresolved reference from `README.md` or `CLAUDE.md` — the links check was already non-zero on 2026-11-09 from eleven references in `.tickets/` to files later items will write, which this item does not own.
- [ ] AC3 — Given `README.md`'s wiring section, when it is read, then its import example is relative to the importing `CLAUDE.md`, it names the sibling layout and the extra `../` per nesting level, and it contains no `[path-to]` placeholder.
- [ ] AC4 — Given `README.md`'s wiring section, when it is read, then it states the update path (`git pull`, new session) and what happens and what to do when the conventions directory moves.
- [ ] AC5 — Given a project wired with an absolute-path import, when `README.md`'s migration step is followed, then the project's import is relative and `scripts/check-convention-links.sh` reports no unresolved reference from that project's `CLAUDE.md`.
- [ ] AC6 — Given `CLAUDE.md`, when the Profile and Environments blocks are read, then they are consistent with a repo that ships nothing installable, and *Notes & decisions* records that this was checked.

## QA plan

- **Level:** verify — the deliverable is documentation; no runner applies.
- **Why this level:** the one genuinely executable assertion, AC1, is a manual walkthrough on a
  second machine or a fresh user account, which no suite in this repo can drive.
- **Specific checks:** `scripts/check-machine-specifics.sh` and
  `scripts/check-convention-links.sh` for AC2 and AC5; AC1 walked by hand and its result written
  into *Notes & decisions*, since a wiring instruction that has never been followed by anyone but
  its author is untested.

## Out of scope

- **A company-wide rollout** — ownership, an internal marketplace, a review process for changes.
  The stated audience is personal-and-portable; building for a rollout nobody has asked for is the
  speculative work `CONVENTIONS_CORE.md` rules out under YAGNI.
- **Rewriting the imports in other projects.** They are other repos; this item gives them the
  migration step (FR4), it does not edit them.
- **A plugin built from this repo.** Rejected below; revisit only on the trigger named there.
- Moving the Skills or hooks themselves. This item decides the *channel*; 0007 and 0004 decide what
  travels through it.

## Notes & decisions

- **Why this outranks the Skills refactor** even though the reviewer raised Skills first: the
  Skills question is "what shape does a rule take", and its answer depends on where rules are
  installed from. A prerequisite outranks its dependent.
- **AC1 is the whole item.** Every other criterion can pass while the repo is still unusable by
  anyone else; only a walkthrough on a machine that is not Aaron's proves the goal was met.
- **Decision (2026-11-09, `/design`): option 1, checkout-relative in a sibling layout — and it is
  the mechanism committed to, not an interim.** The text is distributed as a git checkout; the
  only executable machinery that needs a distribution channel already has one (below).
  - **Why, on facts re-checked 2026-11-09:**
    - *Prior art already works this way.* `ai-building-tools/CLAUDE.md` imports
      `@../ai-building-conventions/CONVENTIONS_CORE.md`, and that plugin's
      `references/CONVENTIONS.md` uses the same sibling-relative form as its worked example. Of the
      seven `CLAUDE.md` files in the local workspace that import the core, five use an absolute
      `/Users/…` path, one (`ai-building-tools`) the sibling-relative path, and this repo
      `@CONVENTIONS_CORE.md`. The fix is to make the one portable form the documented one; the
      README's `@[path-to]/…` placeholder is what invited the absolute paths.
    - *A plugin cannot carry the always-loaded core the way an import does.* Plugins ship skills,
      commands, agents, hooks and MCP servers — not `CLAUDE.md` memory. Auto-loading the core from
      a plugin would mean a `SessionStart` hook injecting it as context: invisible in the
      project's `CLAUDE.md`, and **invisible to `ai-building-tools`' resolution ladder**, which
      finds the conventions only via `.tickets/config.yml` `conventions.path` or the `CLAUDE.md`
      import and otherwise stops. Option 2 would break every stage skill until that repo changed
      too. (That plugins cannot contribute memory is from the plugin model as known, not
      re-verified in the installed 2.1.319 binary — the binary grep timed out. The ladder half is
      read directly from the installed plugin's `references/CONVENTIONS.md`.)
    - *The distribution channel option 2 offered already exists.* `ai-building-tools` is published
      from its own marketplace repo with versions and auto-update. If 0007 moves on-demand loading
      into Skills, or hooks (0004, currently copy-in per README "Adopting the hooks") are to
      auto-install, that plugin is the channel — this repo does not need a second one. That is
      the answer to "where are 0004's hooks and 0007's Skills installed from".
    - *No release machinery on a remote this machine cannot administer.* `gh` here is write-level;
      tags, releases and settings need the owner in the web UI. Option 1 needs none, so the
      Environments block ("no deployable environments, push is sync") stays true — FR6.
  - **Rejected — option 2, plugin + marketplace from this repo:** fails on the memory/resolution
    facts above and adds a release process for text. It would win only if the conventions had to
    reach people who will not clone a repo — i.e. the company-wide rollout this item rules out.
    That is the revisit trigger.
  - **Rejected — option 3, both:** two install paths for one set of files, each needing its own
    update and move story; the plugin half inherits every option-2 problem.
  - **Rejected — `@~/…` home-relative import:** username-agnostic, but pins the checkout to one
    location under home and was not verified against the installed Claude Code version; the
    relative form is already proven in use.
  - **Trade-off accepted:** updates are a manual `git pull`, and the layout is a constraint —
    projects must sit where the relative path reaches the checkout, and a move breaks the import
    **silently** (the session runs without conventions). FR3 makes the README say so; the links
    check, which scans this repo's parent by default, is the detector.
  - **Criteria accounting:** confirmed old FR1 (now FR1) and FR3 (now FR5); changed FR2 into FR2 +
    FR3 (layout rule and update/move paths made specific); changed FR4 into FR6 (Profile and
    Environments confirmed, not rewritten); added FR4 (migration from absolute imports). AC1, AC2
    and AC4→AC6 kept with AC2 widened to the links check; old AC3 split into AC3 (relative
    example, no placeholder) and AC4 (update and move paths); AC5 added for the migration.
    `qa_level: verify` re-read and kept — nothing here is runnable by a suite. `size` lowered
    from `l` to `m`: no plugin to build, only a README section and a walkthrough.
- **Built 2026-11-08 (`develop`, token c2a5; commits `28563e5`, `d00aba3`, `3cdc200`).** Only
  `README.md` changed — *Wiring* step 1 (sibling layout, relative import, extra `../` per level,
  no `[path-to]`, the approval step) and *Keeping projects up to date* (update by `git pull`;
  move; migration from an absolute import). `CLAUDE.md`, `CONVENTIONS_CORE.md` and
  `companies/_template.md` were read and not edited; `touches:` narrowed to `README.md`.
- **AC6 checked, run:** `CLAUDE.md`'s Profile (`release: n/a — nothing is deployed`) and
  Environments ("Deployable environments: none", "Deploy trigger on main: none") already match a
  repo that ships nothing installable. `git diff` of `CLAUDE.md` across this build is empty.
- **Disproved, run: "the links check is the detector" for a moved checkout** (design note above,
  *Trade-off accepted*). `scripts/check-convention-links.sh` pass 2 greps
  `ai-building-conventions/<file>.md` and checks only that `<file>` exists in the conventions
  repo; it never resolves the import relative to the importing file. An `@/Users/someone-else/…`
  import in a temp project produced no unresolved reference. So the README's move and migration
  steps add a `test -f ../ai-building-conventions/CONVENTIONS_CORE.md` run beside the
  `CLAUDE.md`, and say the links check does not catch a move. AC5's links half is therefore
  satisfied trivially by any import naming the right filename; the `test -f` is what proves it.
  Also: the script's first positional argument is `conventions_dir`, not a workspace — the README
  migration step gives `scripts/check-convention-links.sh . <workspace>`.
- **Found, run: an import from outside the project loads only after a per-project approval, and
  is silently skipped otherwise — relative and absolute alike.** Walkthrough (2026-11-08, Claude
  Code 2.1.319) in a temp workspace under `/tmp`: a clone of this repo at `d00aba3` beside a fresh
  `my-project/` whose `CLAUDE.md` followed README step 1 literally. `test -f` → `ok`; a `claude -p`
  session asked, with no tools, whether `## The Lifecycle` is in its instructions → **`NONE`**.
  Controls: an absolute import to the same clone → `NONE`; an in-project `@local.md` sentinel in the
  same `CLAUDE.md` → loaded. Across the real workspace the per-project key
  `hasClaudeMdExternalIncludesApproved` in `~/.claude.json` separates them:
  `ai-building-tools` (`true`) → `YES`; `TrueNorth` (`false`, warning shown — i.e. declined), which
  imports the core → `NONE`. README step 1 now tells the reader to approve the import in the first
  interactive session and how to confirm it loaded. `~/.claude.json` was read, never written.
- **AC1 — not dischargeable by this session; the author's.** No second machine or user account was
  available, and the approval needs an interactive session, which `claude -p` cannot show. What was
  run is the same-user approximation above, which reached the approval gate and stopped there. The
  literal AC1 walk — different username, clone beside a test project, follow `README.md`, approve,
  confirm `## The Lifecycle` loads, write the result here — needs Aaron (or a collaborator) at a
  second account. Expect verify to park this at `waiting`.
- **Links count moved 11 → 13, mine:** the two new unresolved references are in item 0005's notes,
  written by this same session under 0005's claim, naming `agent-session-conventions.md` and
  `ai-use-conventions.md` — the same not-yet-written-file class as the other 11, all in `.tickets/`.
  None is from `README.md` or `CLAUDE.md` (AC2).
- **Verify 2026-11-14 (token 13df) — parked at `waiting`: AC1 only a person can clear.** AC2–AC6
  pass (see *QA evidence*). AC1 needs a different username, which this session has no way to
  get. No `qa_manual:` field is set; the branch is taken because AC1 plainly needs a person.
  Nothing is owed to `develop`.
- **Re-ranked 2026-11-14 (queue, sprint run `run-20261109T000911Z`) — moved to the bottom of `QUEUE.md`,
  below every develop-ready and verify row (0011, 0010, 0013, 0017, 0014, 0015, 0005).** Decided by the
  person; reason as given: so a row waiting on a person no longer outranks work a session can take.
  This is an explicit override of the default that a `waiting` ticket keeps its rank. It also now sits
  below 0007 (`blocked_by: 0006`), which was not part of the decision and is only where the bottom falls.
  Nothing else changed: still `next: verify`, `status: waiting` on the AC1 second-account walkthrough;
  no acceptance criterion, FR or `ac_digest` touched.
- **AC1 failed in the desktop app (person's run on another computer, recorded 2026-12-12, commit
  `7069a66`).** A freshly wired test project, Claude Code desktop app (Code tab): no approval dialog
  appeared, the project had no entry in `~/.claude.json`, its parent folder read both
  `hasClaudeMdExternalIncludesApproved` and `…WarningShown` `false`, and a session asked with no tools
  whether `## The Lifecycle` was in its instructions answered `NONE`. Whether that computer's username
  differs was not stated. `README.md` step 1 assumes a terminal, so an app-only machine gets no error
  and no conventions. AC1 is not met; the ticket goes back to `design`.
- **Candidate (a) verified in the desktop app (2026-12-12).** `~/.claude/CLAUDE.md` was created with
  one import, `@~/Documents/AI/ai-building-conventions/CONVENTIONS_CORE.md`. After a full app quit and
  relaunch, a new Code session in the test project, asked to quote the first line under
  `## Conventions` or name the first Product rule, did both. Its transcript is one turn with no tool
  call, so the content came from loaded instructions, and no approval dialog appeared. The person
  then ran a session in a folder with no `CLAUDE.md` of its own and reported the rule was quoted
  there too, which isolates the user-level import as the cause. Probe note: the yes/no question
  "is `## The Lifecycle` in your instructions" gave `NONE` in sessions started before a full quit;
  naming the first rule is the reliable probe, because a wrong yes/no is indistinguishable from an
  unloaded file. For `design`: the `@~/…` form is now verified for user scope in the desktop app,
  which the *Rejected — `@~/…` home-relative import* bullet above recorded as unverified; it still
  pins the checkout to a fixed place under home. Open: how `README.md` states the user-level path
  against FR1 and FR5.

## QA evidence

Conventions: `.` (repo root, `config.yml` `conventions.path`)
Level: `verify` (frontmatter; QA plan agrees). Unit suite per file, same session:
`for t in scripts/*.test.sh hooks/*.test.sh; do "$t"; done` — all six exit 0.
`./next --ac-digest 0006 --check` → `0006: ac_digest matches`.
Tree at Step 2: ` M .tickets/items/0011-…md` (another session, since committed) — outside the evidence set; intersection empty.

| AC | How checked | Result |
|---|---|---|
| AC1 | Not runnable here — needs a different username and an interactive approval | **waiting** (Aaron) |
| AC2 | `scripts/check-machine-specifics.sh` exit 0; `scripts/check-convention-links.sh` output filtered for `from README.md` / `from CLAUDE.md` → none (its 8 unresolved are all `.tickets/`) | pass |
| AC3 | Read `README.md:26-45`: sibling tree, `@../ai-building-conventions/CONVENTIONS_CORE.md`, "one more `../` per level" with example; `grep -n '\[path-to\]' README.md` empty | pass |
| AC4 | Read `README.md:83,90`: update is `git pull`, next session loads it; move → breaks silently, runs without conventions; fix = move back or rewrite the `@` line, then `test -f` | pass |
| AC5 | Executed in a temp workspace (clone of HEAD + `my-project/` with an absolute import): replaced the `@` line per `README.md:91` → `@../ai-building-conventions/CONVENTIONS_CORE.md`; `test -f` → `ok`; `scripts/check-convention-links.sh . <ws>` → 0 references from `my-project`. Mutation: import renamed `CONVENTIONS_COR.md` → `test -f FAILS` and links check reports `ai-building-conventions/CONVENTIONS_COR.md referenced from my-project/CLAUDE.md` | pass |
| AC6 | Read `CLAUDE.md` Profile (`release: n/a`) and Environments (no deployable environments, no deploy trigger); `git diff 6f5787c 9f954e2 -- CLAUDE.md` empty; *Notes* records the check | pass |
| NFR Documentation | Install/update/move/migration all in `README.md`, same change | holds; unguarded (prose) |
| NFR Dependencies | Steps need `git` plus a shell `test -f`; no package manager | holds; unguarded |
| NFR Deprecation | Notes: committed mechanism, no interim form | holds; prose only |
| NFR Privacy | `check-machine-specifics.sh` exit 0; README example uses `/Users/…` elided form, no real home path | holds; guarded by that script |

