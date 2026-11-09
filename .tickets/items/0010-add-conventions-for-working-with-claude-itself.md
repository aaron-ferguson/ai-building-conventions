---
id: "0010"
title: Add conventions for working with Claude itself
type: feature
next: develop
status: in-progress
qa_level: verify
size: l
created: 2026-08-26
source: external:email-2026-08-14-bozidar
parent:
blocked_by: []
relates: ["0007", "0008"]
expects:
  - CONVENTIONS_CORE.md
  - README.md
  - claude-code-model-config.md
claimed_by: "c192"
claimed_at: 2026-11-09T00:40:19Z
touches:
  - CONVENTIONS_CORE.md
  - agent-session-conventions.md
ac_digest: AC1=313280bf AC2=106f33ec AC3=818f8777 AC4=a6efc60e AC5=869a99c5 AC6=a3d05699 AC7=a665b5b0 AC8=ab2caf9b AC9=715655a2
---

## Problem

The suite covers the whole lifecycle from discovery to deprecation, and says a great deal about
what AI-assisted work must produce — review every diff, never delegate architecture or security
design, document what you learned. It says almost nothing about **how to actually run the sessions
that produce it**. Verified 2026-08-26: the only file about the tool itself is
`claude-code-model-config.md`, 2.5KB on alias mapping and settings precedence.

Missing entirely: managing context through a long-running task, when a subagent is the right tool
and how to scope one, planning before executing, how a session hands off to the next one.

> "The biggest thing I think is missing is guidance on how to effectively work with Claude itself.
> If this is top-level Claude-foo it feels like there should be strong guidance on what good
> project-level Claude-foo is, guidance on how to manage context through long-running tasks
> (probably the biggest issue that Users will hit), how to effectively use subagents, how to plan,
> execute …"
> — email thread *AI Building Conventions*, 2026-08-14

References the reviewer offered, and uses himself alongside his own setup:

- https://github.com/garrytan/gstack
- https://github.com/obra/superpowers
- https://dive.vladyslavpodoliako.com/

The gap has a visible cost inside this repo already. Two of the three most substantial rules added
to `testing-conventions.md` recently are about a session mis-verifying its own work — confirming a
mutation landed, keeping fixtures independent of the tree. Those are context-and-execution
failures that landed in a *testing* file because there was nowhere else to put them.

## Functional requirements

Decided 2026-11-08 by `/design` (see *Notes & decisions*). FR1–FR6 hold as first written; FR7–FR10 are what the decision adds.

- FR1 — Context management through a long-running task is covered: how a session knows it is losing
  the thread, and what it does about it. The reviewer called this the biggest issue users hit.
- FR2 — Subagent use is covered: when delegation is right, how to scope one, and what a subagent's
  result is worth — the suite already says LLM output is untrusted input, and a subagent's report
  is LLM output.
- FR3 — Handoff between sessions is covered: what a session must leave behind so the next one can
  continue without the conversation. This repo already learned that lesson twice — `FINDINGS.md`
  exists because of it, and the `ai-building-tools` backlog carries handoff in a ticket field.
- FR4 — Every rule written here is durable at the level `CONVENTIONS_CORE.md` demands: it states
  the failure it prevents, and it does not depend on a UI affordance or a flag that will be renamed.
  Anything that fails that test is a note in a project's `CLAUDE.md`, not a convention.
- FR5 — Nothing here restates what the `ai-building-tools` skills already implement; where a
  workflow exists in code, the convention cites it.
- FR6 — `CONVENTIONS_CORE.md`'s index gains the new file or files with a trigger, and its **AI
  Workflow** section stays the summary rather than growing a second copy of the detail.
- FR7 — The deliverable is **one** principles file, `agent-session-conventions.md`, at the repo
  root beside the others, with three sections — context, delegation, handoff — and no Skills.
  The name is vendor-neutral on purpose: the rules must hold for any capable agent, not only Claude.
- FR8 — The file opens by stating the durability test that admits a rule (FR4's test, written
  once): a rule belongs here only if it names the failure it prevents and would survive the
  tool's next UI, command or flag being renamed. It says where a rule that fails the test goes
  instead — the project's `CLAUDE.md` or a skill.
- FR9 — Where the file cites `ai-building-tools`, it cites it as **one implementation** of a
  principle, never as a requirement: the conventions must stand for a project that does not run
  those skills. It cites skills by name, never by installed path (`scripts/check-machine-specifics.sh`
  refuses plugin paths).
- FR10 — The two `testing-conventions.md` rules about mis-verified work stay where they are.
  The new file carries one rule — a session's report on its own work, or a subagent's report, is a
  claim to check against the artifact — and points to `testing-conventions.md` → "Philosophy" for
  how to check a guard, rather than moving or restating them.

## Non-functional requirements

| Dimension | Requirement for this item | Convention |
|---|---|---|
| Documentation | This is a new convention file; it takes the same standards as any other — cite rather than restate, and state the failure each rule prevents | `documentation-conventions.md` |
| Privacy & data | Any guidance about what goes into a session's context has to hold the line already set: no court, case, or PII data reaches an external provider, and secrets never enter AI context | `data-privacy-conventions.md`, `security-conventions.md` |
| Performance | The suite is already 34 files and the core already 16KB. A new always-relevant file is the most expensive kind of addition; the trigger has to be sharp or this pays rent in every session | `CONVENTIONS_CORE.md`, "Every rule pays rent in context" |
| Dependencies | Guidance tied to one vendor's current UI is a dependency with no lockfile. Prefer rules that hold for any capable agent | `dependency-conventions.md` |

## Acceptance criteria

- [ ] AC1 — Given `agent-session-conventions.md`, when read, then each of context management,
      subagent use, and session handoff is covered by at least one rule that states the failure
      it prevents.
- [ ] AC2 — Given each rule in the new file, when tested against FR4, then none depends on a named
      UI affordance, keyboard shortcut, slash command, or flag. Citing a skill by name under FR9 is
      not an affordance and does not fail this.
- [ ] AC3 — Given the `ai-building-tools` skills, when the new content is compared against them,
      then no workflow they implement is restated here, each is cited where relevant, and every
      citation presents it as one implementation rather than a requirement.
- [ ] AC4 — Given `CONVENTIONS_CORE.md`, when its index is read, then `agent-session-conventions.md`
      appears under **AI & tooling** with a trigger, and the AI Workflow section gains at most one
      bullet pointing to it.
- [ ] AC5 — Given the two testing rules about mis-verified work, when the new file is read, then
      they are not restated there, the file points to `testing-conventions.md` → "Philosophy",
      and the reason they stay is in *Notes & decisions*.
- [ ] AC6 — Given the three reviewer references, when *Notes & decisions* is read, then it records
      what each contributed and what was deliberately left out.
- [ ] AC7 — Given the new file, when `wc -c` is run on it, then it is at most 6,144 bytes.
- [ ] AC8 — Given the new file, when its opening is read, then it states the FR8 durability test
      and where a rule that fails it goes instead.
- [ ] AC9 — Given the change, when `scripts/check-machine-specifics.sh`,
      `scripts/check-commit-identity.sh` and `scripts/check-core-drift.sh` are run, then all three
      pass, and when `scripts/check-convention-links.sh` is run, then it reports no unresolved
      reference to `agent-session-conventions.md` and none this change introduced.

## QA plan

- **Level:** verify — new prose, no runner.
- **Why this level:** nothing executes; the assertions are structured reads plus
  `scripts/check-convention-links.sh` for the index wiring.
- **Specific checks:** `scripts/check-convention-links.sh`; AC2 walked rule by rule; `wc -c` on the
  new file against AC7's 6,144-byte budget; the four repo checks in AC9.

## Out of scope

- **Model selection and settings precedence** — `claude-code-model-config.md` already covers it and
  a second copy would drift.
- **Anything about this repo's own distribution as Skills** — that is 0006 and 0007. What this item
  produces has to survive either answer.

## Notes & decisions

- **Why this ranks in Tier 4 despite the reviewer calling it the biggest gap.** It is an absence of
  value, not a defect that gets worse: nothing degrades while it waits, and every ticket above it
  either bleeds now or compounds. It is the top of its tier, and it is the most valuable thing in
  the queue once the compounding work is clear.

- **Decision 2026-11-08 (`/design`): one vendor-neutral principles file, not a set of Skills.**
  - *The question:* what is a convention here, and what is a skill or a workflow? **Answer:** a
    convention says *what must be true* and names the failure if it isn't; a skill says *how to
    do it* in one tool, today. Test for each candidate rule (FR8): does it name a failure, and
    does it survive the tool renaming a command or flag? Pass → it goes in this file. Fail → it
    goes in the project's `CLAUDE.md` or a skill. "Compact before context runs out" fails the test.
    "Hand off through a durable artifact, never the conversation" passes it.
  - *One file or several:* **one.** Context, delegation and handoff all start from the same
    situation, a session whose work outlasts its context. A delegation or a handoff is usually
    the response to running out of context, so splitting them would mean three index lines and
    cross-references between three files of about 2KB each. Rejected: three files. They would only
    win if each subject grew past about 6KB, and keeping the rules durable is what stops that.
  - *Skills rejected:* the workflows already exist as code in `ai-building-tools` (one skill per
    session, handoff through the ticket's `next` field and `FINDINGS.md`, `/sprint` dispatching
    stages as separate processes). A skill-shaped deliverable here would be the second copy that
    FR5 forbids. Whether *this repo* ships as Skills is a separate question owned by 0006/0007,
    and a principles file holds up under either answer.
  - *Relation to `ai-building-tools`:* the convention states the principle and cites the tools as
    one implementation (FR9). It does not depend on them, because a project can follow these
    conventions without running the tools.
  - *AC5, why the testing rules stay:* "confirm the mutation landed" and the fixture-independence
    rules are about verifying a guard, and they bind a human tester just as much. They are in the
    right file already. The context-and-execution failure behind them, a session believing its own
    report, gets one rule in the new file plus a pointer (FR10).
  - *Trade-off accepted:* a durable-only file leaves out the techniques users actually reach for
    day to day (when to compact, context-percentage thresholds, named subagent types). Users will
    find it thinner than they want. That is deliberate: those techniques go stale within a release
    or two, and this file pays its context cost in every session that loads it.
  - *Criteria accounting:* FR1–FR6 and AC1, AC2, AC3 and AC6 confirmed. AC2 changed to say that
    citing a skill by name is not an affordance, so it cannot conflict with FR5 or FR9. AC4 changed
    to name the file and its index section. AC5 changed from "decide" to the decided answer. Added
    FR7–FR10 and AC7–AC9. AC9 is scoped to what this change introduces: on 2026-11-08 the links
    check already exits 1 over the tree because 0011 names a file that does not exist yet
    (`ai-use-conventions.md`), and this ticket names `agent-session-conventions.md` before it exists. `qa_level: verify` re-read and kept, since the result is prose and four
    scripts. `close_by` is unset, the default.
  - **Unresolved, and it blocks AC6:** the three references (gstack, superpowers,
    dive.vladyslavpodoliako.com) were **not read**. WebFetch was refused in this non-interactive
    session and no local copy exists. The structural decision above does not depend on them: a
    reference can add or remove individual rules, but it cannot turn a principles file into a
    workflow file without duplicating `ai-building-tools`. My unverified recollection is that
    gstack and superpowers are themselves skill or slash-command libraries, which would make them
    more evidence for this split. `develop` has to read all three to meet AC6, which needs network
    access granted, or the user to paste their content.

- **Built 2026-11-08 (`develop`, token c192, commit `281aa3e`).** New `agent-session-conventions.md`
  (4,524 bytes, `wc -c`, run; budget 6,144) with the durability test as its opening paragraph and
  three sections, Context / Delegation / Handoff, closing on one paragraph citing `ai-building-tools`
  (`queue`, `develop`, `verify`, `sprint`) by name as *one implementation*. README and
  `claude-code-model-config.md` were read and not edited; `touches:` narrowed accordingly.
- **Core wiring (AC4):** one index line under **AI & tooling**; **zero** AI Workflow bullets. A
  bullet was drafted ("A report is a claim, not evidence … `agent-session-conventions.md` →
  "Delegation"") and dropped: with it the core was 18,702 bytes against an 18,425 starting count,
  and README's editing rule holds the core at or under its count. The budget for the index line was
  recovered by meaning-preserving compression of three bullets — the API-version bullet, the two
  test-run bullets (scoped suite, lean output) and the document-what-you-learned bullet. Result
  18,423 bytes, run.
- **Checks, run:** `check-machine-specifics`, `check-commit-identity`, `check-core-drift` exit 0;
  every cited anchor in the new file grepped as an existing heading. `check-convention-links`
  went from 13 to 6 unresolved — every `agent-session-conventions.md` reference now resolves; the 6
  left all name `ai-use-conventions.md` (0011's file), none introduced here (AC9).
- **AC5:** the two testing rules stay in `testing-conventions.md`; reason recorded in the design
  note above (*AC5, why the testing rules stay*). The new file's *Delegation* section carries the
  one rule FR10 asks for and points to `testing-conventions.md` → "Philosophy".
- **AC2 walk, reasoned:** no rule names a slash command, flag, shortcut or UI element; the opening
  paragraph *names* compaction, a context-percentage threshold and a named subagent type only as
  examples of what the test **excludes**.
- **AC6 — the three references, read 2026-11-08 via WebFetch (summaries of each page, not full
  source):**
  - *gstack* (garrytan/gstack): a skill/slash-command library organised as specialist roles, with
    hooks and helper binaries. **Contributed:** separating builder from reviewer, and stage
    artifacts that feed the next stage — both already this suite's practice, now stated as
    *The builder does not declare its own work done* and *Hand off through a durable artifact*.
    **Left out:** its role personas, `/context-save`-style commands, edit locks and an external
    knowledge base — techniques, each failing the durability test.
  - *superpowers* (obra/superpowers): an auto-triggering skills framework — brainstorm, plan in
    2–5 minute tasks, a fresh subagent per task with two-stage review, TDD, "evidence over claims".
    **Contributed:** "evidence before declaring success", here as *A report is a claim, not
    evidence*; a fresh context per task, here as the delegation scoping rule. **Left out:** the
    task-size figure, mandatory skill checks, re-injection after compaction — tool mechanics, and the
    workflow half is what `ai-building-tools` already implements (FR5).
  - *Vlad's Playbook* (dive.vladyslavpodoliako.com, Edition 20.1): a 58-chapter manual; the page
    fetched is a table of contents with teasers, so this reading rests on chapter titles. **Contributed:**
    memory kept in files you control rather than the model's recall (*Context is a working set,
    not a record*), and a separate evaluator deciding when work is done. **Left out:** Obsidian as
    memory, plan mode, session resume/fork and "config rots" — product features or a single tool's
    affordances.
  - The design note's unverified recollection holds: gstack and superpowers **are** skill
    libraries, which is further evidence for the principles-file/skills split.
