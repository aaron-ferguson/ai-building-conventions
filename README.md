# AI Building Conventions

A single, versioned home for the principles and best practices held across every project — so current and future projects inherit the same standard instead of re-deriving it each time. The goal is good habits everywhere.

**Scope is the whole lifecycle**, not just the code: discovery and validation, definition, design, build, delivery and launch, operation, carrying customers over years, and eventual retirement. The phase map in `CONVENTIONS_CORE.md` is the index of that — it exists so a skipped phase is *visible*, since the expensive surprises (no evidence behind the build, no way to get a customer's data in or out, no audit trail to backfill) are all phases quietly skipped earlier.

Projects don't copy these rules. They **link** to them, so a change here propagates everywhere without touching a single project.

---

## How it's organized

- **`CONVENTIONS_CORE.md`** is the always-loaded summary — the essential rules plus an index of every other file and when to load it. Everything else loads **on demand**, only when a task actually touches that area. This keeps session context lean; see each file's header for its trigger.
- **Two independent axes**, both declared per project:
  - **Collaboration mode** (`collaboration-modes.md`) — `solo` ↔ `collaborative`. Flexes only the merge/review/CI ceremony.
  - **Company** (a profile in that company's own private repo) — adds a company's constraints and house preferences. Kept out of this repo entirely so the general conventions stay shareable and a missing profile fails loudly rather than silently.
- **One trigger**, also declared per project: **release stage** (`environment-conventions.md`) — `pre-release` ↔ `released`. Not an axis of rigor; it answers only whether a staging environment has a job yet.
- **Principles vs. preferences** — principles (correctness/safety) are non-negotiable; preferences (git strategy, commit format, API style) have a default here but can be overridden. Precedence: project CLAUDE.md > company profile > general default. Full detail in `CONVENTIONS_CORE.md` → "Profiles & How Overrides Work".

---

## Wiring a project into these conventions

Works the same whether the project already has a `CLAUDE.md` or none — you're **adding two sections** (plus, for company projects, a third), not scaffolding from scratch.

### 1. Add the Conventions import

Clone this repo as a **sibling of the projects that use it** — `git clone <this repo's URL>` into the directory that holds them:

```text
workspace/
├── ai-building-conventions/
└── my-project/
    └── CLAUDE.md
```

If the project has no `CLAUDE.md`, create one. Add this near the top — it is the **only** convention file you import; everything else loads on demand via the core's index. The path is **relative to the importing `CLAUDE.md`**, so it works for any username, home directory or OS; add one more `../` per level the `CLAUDE.md` sits below the workspace (`@../../ai-building-conventions/…` for `workspace/group/my-project/CLAUDE.md`). Never write an absolute path here — it works on one machine only.

```markdown
## Conventions
@../ai-building-conventions/CONVENTIONS_CORE.md

The core file indexes every other conventions file and when to load it.
Read those on demand — do not import them here.
```

**Then approve the import, once per project.** The core sits outside the project, and Claude Code loads an import from outside the project only after you approve it in that project's first interactive session. Until then — and for good if you decline — the core is **silently skipped**, and a `claude -p` run never shows the prompt, so open one interactive session first. Confirm it loaded by asking a session, with no tools, whether `## The Lifecycle` is in its instructions. A declined approval is stored per project as `hasClaudeMdExternalIncludesApproved` in `~/.claude.json` (observed in Claude Code 2.1.319).

`@path` inlines a file into **every** session — use it for the core summary only. A plain path (no `@`) is an instruction to read a file *when the task calls for it*; that's how every other convention file, and any company profile, should be referenced.

### 2. Add the Profile block

```markdown
## Profile
- collaboration: solo | collaborative     # see collaboration-modes.md
- company: none | [name]                   # if set, read on demand:
  #   profile: [path-to-company-repo]/config/[name]-profile.md
- release: pre-release | released           # see environment-conventions.md
```

Default `collaboration: solo` and `company: none` unless the project is otherwise. Default `release: pre-release` **only** while you are the sole person who depends on the project — if anyone else uses it, it's `released`, and if that's arguable, it's `released`. The company profile is **referenced by path, never imported or pasted** — it's gitignored, and copying it into a tracked `CLAUDE.md` would leak company constraints into a file that might be shared.

### 3. (Company projects) Restate critical invariants inline

The one deliberate exception to "link, don't inline": a safety rule an agent could violate *before* it thinks to open a linked file belongs directly in `CLAUDE.md`. Restate the hard, always-relevant constraints in one line each and point to the profile for detail:

```markdown
## Critical invariants
- No PII or other private data leaves the trust boundary; no external model calls
  on sensitive data. Full detail: [name]-profile.md in the company repo.
```

Carry the invariant; link the detail (`documentation-conventions.md`).

### 4. Verify it stayed lean

Check the project's `CLAUDE.md` imports (`@` lines) that point into this conventions directory: there should be **exactly one**, ending in `CONVENTIONS_CORE.md`. No other convention file, and no company profile, should be imported or pasted in. Imports unrelated to these conventions (a monorepo package's own `CLAUDE.md`, other project docs) are fine — leave them alone; this check is only about convention imports.

---

## Keeping projects up to date

This is the payoff of linking instead of inlining: **most convention changes need no project update at all.** Edit a rule here and every linked project picks it up on its next session — there's nothing to sync. On another machine, **updating is `git pull` in the conventions checkout**; the next session in any wired project loads the new core.

You only touch a project's `CLAUDE.md` when something *about that project* changes:

- Its collaboration mode, company, or release stage changes → update the Profile block. (First public release is the common one: flip `release` and stand up staging.)
- Its environments change → update the Environments block (`environment-conventions.md`).
- A new project-specific override or critical invariant appears → update those sections.
- The conventions checkout moves → the relative import **breaks silently**: the session starts with no error and runs **without the conventions loaded**. Move the checkout back beside its projects, or rewrite the one `@` line to reach it, then confirm it resolves from the project: `test -f ../ai-building-conventions/CONVENTIONS_CORE.md && echo ok`, run in the directory holding `CLAUDE.md`, with the same `../` as the import. The links check below does not catch this — it confirms the file named after `ai-building-conventions/` exists, not that the path reaches it.
- The project is wired by an **absolute path** (`@/Users/…/ai-building-conventions/CONVENTIONS_CORE.md`, the older form) → replace that one `@` line with the relative form from step 1, confirm it resolves with the `test -f` above, then run `scripts/check-convention-links.sh` from this repo (`scripts/check-convention-links.sh . <workspace>` if the project is not under this repo's parent).

If you ever find a convention's substance copied into a project's `CLAUDE.md`, that's drift — replace the copy with a link so it can't fall out of date.

### Checking that the links still resolve

`scripts/check-convention-links.sh` resolves every reference to a file in this repo and exits non-zero on any that doesn't exist **with exactly that case**. It checks two kinds: backticked bare filenames in prose here, and `ai-building-conventions/<file>` paths referenced from Markdown and config across the workspace. Run it after renaming a file here, after wiring up a new project, and before relying on these links from anywhere but a Mac.

It lives in the repo rather than at a machine path so it works from a fresh clone. By default it scans this repo and its parent directory; pass workspace directories as arguments to widen that. Its own tests are `scripts/check-convention-links.test.sh` — run those after changing it, because a checker that crashes mid-scan reports "all clear" just as loudly as one that passed.

That last one is the point: macOS is case-insensitive, so a wrong-case path works locally and fails only once a project is cloned onto Linux — CI, a cloud agent, a container. It fails quietly, too. The agent finds nothing at the path and carries on *without the conventions loaded*, so the environment where the links break is the unattended one where nobody is watching.

---

## Adopting the hooks

`hooks/block-sweeping-git-stage.sh`, `hooks/scan-staged-for-secrets.sh` and
`hooks/block-destructive-git-commands.sh` enforce the mechanically checkable rules from
`git-conventions.md` and `security-conventions.md` — a `PreToolUse` hook on `Bash` that
refuses `git add .`/`-A`/`--all`, `git commit -a`/`--all`, a bare `git stash`, a commit
whose staged diff contains secret-shaped content, and the *Destructive Commands* (force
push, `reset --hard`, `--no-verify`, amending a pushed commit, rebasing a tracked branch). This
repo wires them in its own `.claude/settings.json`, so it enforces its own rules on
itself.

To adopt them in another project: copy the `hooks/` directory into that project, then
merge (don't overwrite) the `PreToolUse` block from this repo's `.claude/settings.json`
into the project's own. **Claude Code loads hooks at session start** — they don't
hot-swap into a running session, so start a new session after wiring them in to pick
them up.

---

## Working on the conventions themselves

- **`CONVENTIONS_CORE.md` restates rules rather than only indexing them, on purpose.** An
  always-loaded file needs the hard-and-fast rules inline, not just a link to them — an agent
  can act on a rule before it ever thinks to open the file a bare index would point to. Each
  restatement ends in a pointer, `` `file.md` → "Heading" ``, checked by
  `scripts/check-core-drift.sh` for two kinds of drift: an anchor that no longer resolves, and a
  source file committed more recently than the core. Run it, and keep the core at or under its
  current byte count, whenever you touch it (`CONVENTIONS_CORE.md` — "Every rule pays rent in
  context"). A ticket allowed to grow the core states it as a delta — `+N bytes` against the
  count when it is claimed — never an absolute figure fixed at design time: in a gate building
  several core-touching rows the two diverge after the first, and one row ended 161 bytes over.
- `companies/` holds **only `_template.md`**, the documented interface. Real profiles live in each company's own private repo, so this one can be shared (consulting, handoff, a future employer) without leaking anyone's constraints. Onboard a company by copying `companies/_template.md` into their repo. The ignore rule on `companies/*/` stays as a regression guard.
- Keep general files **company-agnostic** — no company name, product, or tooling in a tracked file. Company specifics live only in that company's profile.
- When adding a rule, classify it by the core's test: justified by correctness or safety → **principle**; by consistency, where reasonable choices differ → **preference**. Mark a preference in the rule's body and in any core restatement, never in a heading — headings are anchors other files cite. **When unsure, leave it a principle**: a wrong principle costs an argument, a wrong preference costs a safeguard nobody notices is gone.
- **Keep every file slim.** These load into sessions across all projects, so a rule earns its length (`CONVENTIONS_CORE.md` → "Every rule pays rent"). Write the rule and the failure it prevents, in the surrounding file's style — usually one bullet. Cut the justification, the worked example that restates the rule, and the paragraph re-explaining why it matters.
- **Prefer editing an existing rule to adding one.** A new lesson is usually a sharper version of a rule already there. A new bullet beside it says the same thing twice, and the two drift apart later.
- **Check the diff size before committing.** Lessons from one session growing a file by more than a few lines means the reasoning went in with the rule. Compress, then commit — and **compress by naming what leaves first**, a category or a section belonging in another file, before shaving words. Word-level passes move a fraction of what moving one category does, and take several passes to reveal it.
- **Put it in the narrowest file that covers it.** The core is loaded always; everything else loads on demand. A rule that only applies while editing this repo belongs here or in `CLAUDE.md`, not in the core.
