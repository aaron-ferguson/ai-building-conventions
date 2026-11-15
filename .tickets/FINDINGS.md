# Findings — parked, not yet placed

**One or two lines each, dated, newest at the top.** This is a buffer, not a second backlog: it
holds findings whose home is **not local and not yet decided** — a possible row, a suspected skill
or convention problem, a cost pattern nobody has named yet.

**If a finding's home is obvious, write it there instead and do not park it.** A mechanism goes in
a comment beside the code, a rule goes in a test that fails, a unit of work goes to `queue` as a
row. Parking those is how a session ends with nothing written down *and* a growing file.

**Two sweepers empty this file, and they take different things.** `queue` takes the entries that
are **units of work** and specifies and ranks each one properly. `retro` takes the **lessons** and
lands them where they will be read again. **An entry that is both is taken by both** — classifying
at write time would put friction exactly where it is least wanted, at the moment of noticing, so
nothing here is tagged and neither sweeper waits for the other.

**Each sweeper removes only the entries it processed, and commits in the same turn.** Leaving a
processed entry is how the next sweep pays to read it again; removing an unprocessed one is how the
other sweeper's half disappears silently.

Every entry ends as a row, an edit, or a drop with a stated reason — so the normal state of this
file is empty. Entries older than about two weeks are dropped rather than processed: a finding
nobody acted on in two weeks was not worth acting on, and saying so is more honest than re-reading
it forever.

- 2026-11-14 (verify 0015): `scripts/check-gitignore-essentials.sh .` exits 1 on this repo (7 of 8 essentials missing; it ignores only `.DS_Store`), and 0015's QA plan assumed it had no `.gitignore` at all. Possible row: decide whether a documentation repo with nothing to build is exempt, or simply add the essentials here — either way the check will red here if it is ever wired as a gate.
- 2026-11-14 (verify 0010/0011/0015 gate): writing QA evidence *about* the `check-convention-links.sh` red reproduces it — the verify pass's first draft of 0011's FAIL note quoted the mis-spelt core path and took the count from 3 to 5 until reworded. Any session describing that red names the path, so each round adds one; strengthens the 2026-11-14 develop-gate entry below that the checker should not scan quoted ticket prose.
- 2026-11-08 — [for ai-building-tools] **A `design` decision landed without clearing the ticket.** 0013 carried a dated *Decided* note and the built code (`bf603cb`), yet kept its *Open design question*, placeholder FRs/ACs and a ticked AC, with the item at `next: verify` and its `QUEUE.md` row still `design` — so `verify` would have closed on criteria nobody wrote. `design`'s clearing step (write FRs/ACs, delete the question, set `next:`) was skipped by whichever session built it; `./next --drift` caught the row/item mismatch but nothing catches `next: verify` on an item whose FR section is still a placeholder. Found by `/queue 13`; `tools.path` unresolved, parked locally.

**If this file has grown, that is itself the finding** — retros are not running, or not emptying.

Format: `- YYYY-MM-DD — what happened, why it might matter (pointer: file, item id)`

---

**Every remaining entry below is `[for tools repo]` — this project's `.tickets/config.yml`
has no `tools.path` set, so the `ai-building-tools` buffer cannot be resolved from here, and this
session was explicitly told not to edit that repo. `retro` (2026-09-26) read every entry below,
confirmed each is genuinely about the tools plugin rather than this project, and left them parked
rather than guessing a path per `references/CONVENTIONS.md`'s resolution rules. This buffer is at
8 entries against a `findings_threshold` of 8 — entirely tools-repo-bound findings this project
cannot drain. Setting `tools.path` (or running the next retro from inside the `ai-building-tools`
checkout) is the fix; until then this count will not go down.**

- 2026-09-14 — `[for tools repo]` `/sprint` Step 3 dispatches with
  `--json-schema "$(cat skills/sprint/outcome.schema.json)"`, but that file's
  `"$schema": "https://json-schema.org/draft/2020-12/schema"` key is unresolvable by the
  installed CLI: every dispatch dies instantly with *"--json-schema is not a valid JSON Schema:
  no schema with key or ref …"*, before the stage session starts. Two dispatches lost this way.
  Deleting that one key fixes it. **Step 1's probe cannot catch this** — its inline schema has no
  `$schema` key, so the premise check passes while every real dispatch fails. Either strip the key
  from the shipped schema or make the probe use the real one (pointer:
  `skills/sprint/outcome.schema.json`, `skills/sprint/SKILL.md` Steps 1 and 3). _(retro 2026-09-26:
  reviewed, destination confirmed, not forwarded — see note above.)_

- 2026-09-14 — `[for tools repo]` `/sprint` Step 3 pre-assigns `--session-id "$RUN_STAGE_UUID"`
  so "the transcript path is a dispatch-time fact in the run log rather than something a dead
  supervisor has to hunt for". It does not hold: the CLI minted its own ids, and none of the three
  dispatched ids appears in any transcript. Recovered the real ones by mtime instead. This breaks
  Step 6's ledger attribution — `sprint-ledger.sh record` pins its harvest to the dispatch events'
  session ids, so every GATE and DESIGN row came back `observed USD 0.00` and had to be annotated
  by hand. One stage also returned an all-zero uuid in its own outcome envelope, so the envelope
  is not a fallback (pointer: `skills/sprint/SKILL.md` Step 3, `tools/sprint-ledger.sh`). _(retro
  2026-09-26: reviewed, destination confirmed, not forwarded — see note above.)_

- 2026-09-14 — `[for tools repo]` The `/design` skill's Step 1/Step 4 instructions call
  `./claim <id>` and `./handoff <id> <token> <stage>`, but this project's vendored
  `.claude/backlog/` only ships `claim`, `close`, and `next` — no `handoff` script exists.
  Released 0003 manually by replicating `claim`'s lock → edit QUEUE.md (by header-resolved
  column, not position — a first attempt at this by fixed index clobbered the Title column)
  → edit item frontmatter → commit → unlock sequence. Either this project's toolkit predates
  a `handoff` script the skill now assumes, or `handoff` was never vendored for projects set up
  before it existed — worth checking whether other projects on this backlog toolkit have the
  same gap. `tools.path` is unset in `.claude/backlog/config.yml`, so this couldn't route to
  the tools repo's own buffer directly (pointer: `.claude/backlog/claim`, item 0003). _(retro
  2026-09-26: reviewed, destination confirmed, not forwarded — see note above.)_

- 2026-09-14 — `[for tools repo]` `./close` refuses with "no DONE.md at ... — nowhere to move
  the row to" if `DONE.md` doesn't already exist, but nothing in `queue`'s scaffolding or
  `develop`'s vendoring creates it — this repo had `QUEUE.md`, `claim`, `close`, `next` and
  `config.yml` but no `DONE.md` until the first ticket (0001) actually closed. Created it by
  hand with the `| ID | Title | Type | QA | Closed | Item |` header `close` expects (matched
  against the plugin's own installed template for this backlog toolkit). Worth having whichever
  script first sets up a project's backlog directory create an empty
  `DONE.md` up front, the same way it creates `QUEUE.md` (pointer: `.claude/backlog/close`,
  item 0001). _(retro 2026-09-26: reviewed, destination confirmed, not forwarded — see note
  above.)_

- 2026-09-14 — `[for tools repo]` **a long unattended run is illegible to the person watching it,
  and the turn budget is why.** The `sprint` skill's cost model (*What this costs, and the one
  number you can move*) sets "a budget of three turns per cycle — dispatch, read back, route" and
  rules that "the report turn is conditional on a state change, never automatic". Optimising the
  supervisor's own context that hard traded away the only signal a watching human has: with one
  develop gate running 36+ minutes across four tickets, the user had to ask "are the agents
  actually still working" because nothing was printed between dispatch and the run's end. A stage
  boundary IS a state change — a session finishing and the next being dispatched is exactly the
  condition that clause already permits a report on, so the skill's own rule allows what its turn
  budget discourages. Worth stating positively in Step 9: report at every stage boundary, naming
  what finished, what it produced, and what was dispatched next. One turn per boundary is a few
  hundred tokens against a run that costs dollars, and the alternative is a person polling the
  supervisor, which costs a full floor per question and yields less (pointer: `sprint/SKILL.md`
  *What this costs*, Step 9 *Report*; observed in run-20260914T144927Z). _(retro 2026-09-26: `[for
  tools repo]` tag added — this is about `skills/sprint/SKILL.md`, not this project; reviewed,
  destination confirmed, not forwarded — see note above.)_

- 2026-09-26 — `[for tools repo]` **the harness's auto-mode "Security Weaken" classifier blocks
  the exact mutation-test pattern `verify`'s Step 3 asks for on a security hook.** Verifying 0004,
  Step 3 calls for editing a committed guard to reintroduce the behavior it exists to catch,
  confirming the test suite goes red, then restoring — standard practice for proving a check isn't
  wired to nothing. Editing `hooks/scan-staged-for-secrets.sh` in place to reintroduce its
  pre-amendment fail-open behavior, then running that file's own `.test.sh`, was refused by the
  classifier as weakening a security control, even though the edit was local, immediately
  reverted, and never committed. Worked around by black-box testing the *unmodified* shipped hook
  against a stubbed `PATH` instead (proves current behavior; doesn't prove the test suite would
  catch a future regression the way a source mutation would). Worth knowing before the next
  security-hook ticket reaches `verify`: budget for the source-mutation step to be denied and have
  the stubbed-PATH black-box approach ready as the fallback, rather than discovering the denial
  mid-verification (pointer: `hooks/scan-staged-for-secrets.sh`, `verify` skill Step 3; observed
  verifying items/0004; fully reproduced and independently re-verified in that item's own QA
  evidence, 2026-09-26, token `af71`). _(retro 2026-09-26: `[for tools repo]` tag added — the
  action item is a change to `skills/verify/SKILL.md` Step 3's guidance, not to this project;
  reviewed, destination confirmed, not forwarded — see note above.)_

- 2026-09-25 — `[for tools repo]` **`--json-schema` outcome enforcement was unreliable across this
  run's stage dispatches: 3 of 4 failed to produce a schema-conforming object** — once returning
  prose instead of JSON, once returning valid JSON of the wrong shape (schema-conforming syntax,
  non-conforming structure), once returning prose again. `sprint` Step 4 ("Read the outcome, and
  nothing else") treats the envelope as the sole channel a driven run trusts — FR13's whole
  contract depends on the CLI actually enforcing `--json-schema` against what the stage prints, not
  merely accepting the flag. This is a different failure than the `$schema`-key rejection already
  parked above (that one kills the dispatch before the stage runs; this one is the stage running
  to completion and still not producing a conforming envelope). Worth a dedicated reliability check
  in `skills/sprint/SKILL.md` Step 4 or the outcome schema's own handling — an unattended run
  driving on `./next --drive` has no human to notice a prose reply and route around it (pointer:
  `skills/sprint/SKILL.md` Step 3–4, `skills/sprint/outcome.schema.json`; observed this run,
  flagged directly by the repo owner as a lesson that must not be lost). _(retro 2026-09-25:
  parked directly by `retro` at the dispatching supervisor's request — `tools.path` unresolved,
  not forwarded.)_

- 2026-09-25 — `[for tools repo]` **a supervisor dispatch prompt that over-constrains a stage's
  output can stop the stage from doing its job at all.** A dispatch that appended an instruction
  like "print only JSON, nothing else" to a `verify` invocation produced a session that returned a
  report and performed zero backlog action — no claim, no close, no commit — even though the
  `--json-schema` envelope is a separate, structured channel that does not require suppressing the
  stage's normal work. `sprint/SKILL.md` Step 3's dispatch already carries the schema as its own
  flag; an added prose instruction narrowing "what may be printed" apparently read as narrowing
  "what may be done." Worth an explicit warning in Step 3 (alongside its existing `--json-schema`,
  `--session-id`, and `< /dev/null` gotchas): a stage's own slash-command invocation should not be
  wrapped in supervisor instructions about its output shape beyond the `--json-schema` flag itself
  — the schema is the contract; anything layered in the prompt on top of it risks crowding out the
  stage's actual job (pointer: `skills/sprint/SKILL.md` Step 3; observed this run, flagged
  directly by the repo owner as a lesson that must not be lost). _(retro 2026-09-25: parked
  directly by `retro` at the dispatching supervisor's request — `tools.path` unresolved, not
  forwarded.)_
- 2026-11-08 — **`README.md` caps `CONVENTIONS_CORE.md` at its current byte count, but nothing
  checks it** — `scripts/check-core-drift.sh` has no size check (grep, 2026-11-08), so the cap is
  a mechanically checkable rule held only as prose, which the core's own "prefer enforcement"
  rule says to replace with a check. Surfaced designing 0005, which writes the cap into an AC
  (AC9) because no script would catch a breach. Home: a size guard in `check-core-drift.sh`.
- 2026-11-08 — **`scripts/check-convention-links.sh` scans `.tickets/items/`, so a ticket naming
  the file it will create turns the check red before `develop` runs.** Baseline exit 1 from 0011's
  `ai-use-conventions.md`; 0010's design added `agent-session-conventions.md`. Any AC asking for
  "links check passes" over the tree is then unreachable until the file lands. Surfaced designing
  0010, which scoped its AC9 to introduced references. Home: the links check, either excluding
  `.tickets/` or treating item references as forward references.
- 2026-11-08 — *(about `ai-building-tools`, parked locally)* **A `/sprint`-dispatched `/design`
  session has no WebFetch, yet a ticket can make reading URLs part of the design step** (0010:
  "after reading the three references"). The permission was refused with no prompt to grant it,
  so the decision went ahead with the references unread and AC6 was left for whoever has network
  access. Home: `queue` should flag network-dependent design steps, or `sprint` should escalate
  them before dispatching.
- 2026-11-08 — *(about `ai-building-tools`, parked locally)* **A queued design question can rest
  on a misreading of the paragraph it quotes.** 0012's Problem said the core's calibration section
  is TDD's escape hatch ("scaling down … written into the project's CLAUDE.md"); the next line,
  *"Scaling down never touches a principle"*, forbids it for TDD, and options 1 and 2 were framed
  on the misread. Found only by re-reading the source per design Step 2.4. Home: `queue` should
  re-read the lines a question quotes in context before it frames options on them.
- 2026-11-09 (design 0006): `scripts/check-convention-links.sh` exits non-zero on a clean tree — 11 unresolved references, all from `.tickets/` (items 0010, 0011, 0016 and FINDINGS.md naming convention files not yet written). `check-machine-specifics.sh` excludes `.tickets/`; the links check does not, so any AC requiring it to "exit zero" is unreachable and the CLAUDE.md pre-edit check is permanently red. 0006 AC2 was scoped to README.md/CLAUDE.md to route around it.
- 2026-11-08 (develop 0006): an `@` import of the core from outside the project — relative or absolute — is silently skipped until approved in that project's first interactive session (`hasClaudeMdExternalIncludesApproved` in `~/.claude.json`, Claude Code 2.1.319); `claude -p` never shows the prompt. `TrueNorth` imports the core with the flag `false` and warning shown, and a session there reports the core absent — it is running without the conventions today. Needs the author in that repo; and nothing in this repo or the plugin's resolution ladder detects it. Still needs a row if a check is wanted.
- 2026-11-08 (develop 0006): `scripts/check-convention-links.sh` pass 2 checks only that the filename after `ai-building-conventions/` exists, never that the import path reaches it from the importing file — a wrong `../` depth or a foreign absolute path passes. The 0006 design note called it the detector for a moved checkout; README now uses `test -f` for that. Still needs a row if the check should resolve paths.
- 2026-11-08 (develop 0010): `README.md` *How it's organized* cites `CONVENTIONS_CORE.md` → "How overrides work", but the heading is "Profiles & How Overrides Work"; `check-core-drift.sh` checks only the core's own pointers, so no check sees a stale anchor cited *into* the core. Still needs a row.
- 2026-11-08 (develop 0005/0010/0012 gate): ticket-local core byte budgets are measured against a baseline fixed at design time (0005, 0012 both cite 18,435), while `README.md` says "at or under its *current* count" — in a gate building several core-touching rows, the two diverge after the first row. 0012's AC6 (+400) was followed; the README rule ended 161 bytes over. Home: `README.md` *Working on the conventions themselves*, or `queue` should state budgets as deltas against the count at claim. Also: build notes naming not-yet-written files raise `check-convention-links.sh`'s `.tickets/` count (11 → 7 net this gate) — the earlier finding about that check scanning `.tickets/` covers it.
- 2026-11-14 (design 0011): `CONVENTIONS_CORE.md:71` fuses two AI Workflow bullets onto one line ("…how a plausible, wrong call gets written.- Don't delegate to AI…"), so the "What Not to Delegate" rule renders as the tail of the API-verification bullet; `check-core-drift.sh` exits 0 on it. 0011's FR10 edits that section, so its build can split the line. Still needs a row if a check is wanted.
- 2026-11-14 (design 0011) — **marked local park, for ai-building-tools; `tools.path` is unset in `.tickets/config.yml`.** No backlog script clears `status: waiting` once the person answers: `./claim` refuses a waiting row and `./handoff` needs a token, so resuming 0011 took a by-hand lock to flip `waiting` → `ready` in QUEUE.md and the item before `./claim` could run. Candidate: `./claim <id> --answered` (or a `./unwait`) that flips and claims in one locked commit. (pointer: references/CONCURRENCY.md, the five scripts; skills/design/SKILL.md Step 1)

- 2026-11-14 (develop 0010/0011/0015 gate): `scripts/check-convention-links.sh` exits 1 on a tree with no broken convention reference: its parent-directory path check flags a workspace path into this repo naming `CONVENTIONS_COR.md` (the core's name with the `E` dropped), a deliberate mutation quoted as QA evidence in 0006 (line 248) and re-quoted in 0017's evidence. Any ticket whose AC needs the links check "green" (0011 AC11) cannot meet it literally. Candidate fixes: the check skips `.tickets/` (the earlier finding about it scanning `.tickets/`), or evidence quotes a mutated path in a form the check does not match. Still needs a row.
- 2026-11-14 (develop 0015): `scripts/check-core-drift.sh` staleness is commit-time only, so any edit to a file the core cites reds it even where the core restates nothing from the edited section — 0015 added one sentence under git-conventions.md's *.gitignore Essentials*, which the core never mentions, and the only way back to green was a core commit (a small rewording, made after re-reading the core's Git section). Under README's byte rule that pushes a session toward cosmetic core edits. Candidate: staleness keyed on the cited anchors' sections, or an explicit reviewed-at marker. Still needs a row.
- 2026-11-14 (develop 0011): quoting the offending path in prose re-creates the red it describes — 0011's build notes named the mutated workspace path verbatim and added an unresolved reference to `check-convention-links.sh`; so did the first wording of the links-check finding above (since reworded). Write such a path without its `ai-building-conventions/` prefix. 0011's item still carries one (its notes, *Checks (AC11)*), which this develop session may not edit after its hand-off.
- 2026-11-14 (develop 0014): an unattended `develop` cannot write `.claude/settings.json` — the harness refuses the Edit as an ungranted permission, and that file configures the hooks, so routing around it with an interpreter is not the answer the backlog-path fallback is. Any ticket whose FR wires a hook (0014 FR7) therefore ends `waiting` on the person in a driven run. Candidate: `queue` flags an `expects:` entry under `.claude/` as needing an interactive session, or the supervisor routes such rows to the person. Still needs a row.
- 2026-11-14 (verify 0005/0011): the commit-time staleness red in `check-core-drift.sh` (develop 0015 entry above) now holds two finished tickets open. 0005 AC3 and 0011 AC11 both require the drift check green, and `40ebc1c` (0014, `git-conventions.md`) reds it while 0014 sits `develop | waiting` on a person (its FR7 needs `.claude/settings.json`). So neither ticket can close until someone outside both of them commits the core. An AC naming a repo-wide check inherits every other ticket's drift. Still needs a row; the next step is the owner's decision on a core touch for 0014.
- 2026-11-14 (develop 0014): second forced core touch from `check-core-drift.sh`'s commit-time staleness (see the develop 0015 entry above). The core restated nothing from the edited section, so the fix was a byte-neutral rewording of the Git index entry (`1912cfa`). Two in one day; the row this needs is now overdue.
- 2026-11-14 (verify 0011): `scripts/check-convention-links.sh` skips `.tickets/` when collecting references (0018) but not when listing what exists — its `find . -name "*.md"` includes `.tickets/`, so any `.md` there resolves a convention reference by basename. Verify parked a scratch copy of a deleted convention file under `.tickets/runs/` and the deletion read green. That looked like a guard that holds; it was a mutation that never landed. A stray ticket attachment can do the same thing silently. The existence list wants the same exclude.
