# Agent Session Conventions

How to run the AI sessions that do the work — context, delegation, handoff. The rules hold for any capable agent, not one vendor's.

**What belongs here.** A rule is admitted only if it names the failure it prevents **and** would survive the tool renaming its next UI element, command or flag. A technique that fails that test — when to compact, a context-percentage threshold, a named subagent type — goes in the project's `CLAUDE.md` or a skill, where it can go stale cheaply.

---

## Context

- **Context is a working set, not a record.** Anything that must outlive the session — a decision, a disproved theory, a constraint the user stated — goes into a file when it is learned (`documentation-conventions.md` → "Write It Down When You Learn It, Not When You Finish"). What lives only in the conversation is lost when the conversation is.
- **Know the signs of losing the thread:** re-deriving a fact already settled, re-reading a file to recover what it said, contradicting an earlier decision, dropping a constraint stated at the start. On the first sign, stop, write the state down — done, next, decided and why — and continue from that artifact in fresh context rather than pushing on. The failure it prevents: late work that quietly breaks an early constraint, in the part of a long session nobody re-reads.
- **Load what the task triggers, not everything.** Orientation spent on files the task never needed crowds out the work and blurs what matters (`CONVENTIONS_CORE.md` reads its index on demand for this reason).
- **Secrets and restricted data never enter context**, however convenient for debugging (`security-conventions.md` → "Secrets Never Touch the Repo", `data-privacy-conventions.md`).

## Delegation

- **Delegate work that is separable and cheaper to check than to produce** — a broad search, an independent review, a bounded sub-build. Never a decision: architecture, security design and product judgment stay with the person accountable (`coding-conventions.md` → "What Not to Delegate to AI").
- **Brief a delegate like a ticket**: the goal, the inputs it cannot discover, what done looks like, and what it must not touch. It starts with none of your context, so an under-scoped brief returns a confident answer to a different question.
- **Concurrent delegates never share a writable file.** Two writers in one tree overwrite each other with no conflict and no error; give each its own scope, or its own checkout.
- **A report is a claim, not evidence — a delegate's, and a session's own about its own work.** It is model output, and model output is untrusted input (`security-conventions.md` → "AI-Specific Rules"). Check it against the artifact — the diff, the test run, the file — before acting on it or repeating it. How to check that a guard really guards: `testing-conventions.md` → "Philosophy".
- **The builder does not declare its own work done.** Acceptance is checked by a pass that did not build it — another session, a reviewer, a person — against the criteria as written, not as remembered.

## Handoff

- **Hand off through a durable artifact, never the conversation.** The next session — or the same agent after its context resets — reads only what was written: the state, the next step, each decision with its reason, what was tried and failed, and the open questions. Without it the successor re-derives the work or, worse, contradicts it.
- **Mark what was run and what was reasoned.** A claim checked against the system and a claim inferred read identically in a note, and the successor will trust both equally.
- **End at a clean boundary**: work committed (`git-conventions.md` → "Committing"), the tree green or each red named with its owner, nothing left running (`testing-conventions.md` → "Background Process Cleanup"). A session that stops mid-change hands its successor an unexplained diff.
- **Ownership is explicit and released last.** Whatever marks work as taken — a claim, an assignment, a lock — is written before the work starts and cleared as the final act, so a second session never takes held work or waits on abandoned work.

---

**One implementation, not a requirement.** The `ai-building-tools` skills implement much of this: `queue`, `develop` and `verify` run one stage per session and hand off through a ticket's `next` field and a findings buffer; `sprint` dispatches each stage as its own session. A project that does not run them follows the rules above by other means.
