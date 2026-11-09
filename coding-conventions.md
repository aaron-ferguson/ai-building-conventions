# Programming Conventions

This file defines coding expectations for this project. Its Tier-1 essentials are summarized in `CONVENTIONS_CORE.md` (always loaded); load this full file when a change warrants the complete rules, the tier system, or the **Review Checklist** at the bottom — run that checklist before finalizing any change.

---

## Tier 1 — Always Apply

These rules apply to every line written — the tier says *when* a rule applies, not *who may override it*. A rule marked **preference** may be overridden only in a project's `CLAUDE.md` or a company profile, never ad hoc; every unmarked rule is a principle.

### Naming
- Name things exactly what they are. `createJiraBugFromDiscrepancy()` not `processItem()`.
- Files are named for what they do: `login.js`, `compare.js`, `report.js`.
- **Preference:** functions are verbs: `fetchPage`, `buildAdfBlock`, `compareScreenshots`.
- **Preference:** no abbreviations unless universally understood (`url`, `id`, `api`).

### File & Directory Naming
Case carries a signal — don't spend it on everything. **Preference:** the whole case scheme below; naming a file for what it does is the *Naming* principle above.

- **Code, source, and documentation files, and all directories:** `lowercase-kebab-case` (`data-privacy-conventions.md`, `user-service/`), or the language's established idiom where one exists (`snake_case.py`, `PascalCase.tsx` components). Named for what they do.
- **Reserve `ALL_CAPS` for canonical entry-point files that must stand out** — `README.md`, `LICENSE`, `CONTRIBUTING.md`, and a repo's always-loaded index (in this repo, `CONVENTIONS_CORE.md`). Caps only signals "start here" if it's rare; if every file shouts, none stands out.
- Don't mix separators within a category. Pick kebab for docs/dirs and stay consistent — a repo with both `data-privacy.md` and `DATA_PRIVACY.md` reads as unmaintained.

### Single Responsibility
- Each file does one thing. If you find yourself writing `// --- Section 2 ---`, that's a second file.
- Each function does one thing. If it needs a comment to explain what it does, it should be a named function instead.

### Fail Loudly and Early
- Validate required inputs at the top of every script and function boundary.
- Throw descriptive errors — never silently return `null` or `undefined` on failure.
- Do not catch errors unless you are explicitly handling them. Let them propagate.

```js
// Good
assert(process.env.APP_USERNAME, 'APP_USERNAME env var is required');

// Bad
const user = process.env.APP_USERNAME || '';
```

- **"Unrecognized" is not the same state as the safe default.** Where a lookup falls back — a hostname map, a feature registry, a role mapping — resolve safely *and* report that the input wasn't recognized. Collapse the two and a config typo is indistinguishable from correct operation, permanently, because the safe direction never hurts enough to investigate. Return the classification and let the caller log it.
- **A guard that covers most of the callers of a shared helper is worse than none**, because the uncovered caller is written under the belief that something is checking. When you add a rule to a shared function — a naming rule, a redaction rule, a validation rule — enumerate its callers and cover them, or change the *type* so the uncovered case cannot compile. A closed union in place of a string is the cheap version: nothing can be interpolated into it, so the next caller's leak is a type error rather than another hole. Beware the test that reports the rule as held by covering every path but one.

### Explicit Over Implicit
- No magic numbers or magic strings — define them as named constants.
- **Preference:** no clever one-liners that require a second read to understand.
- Side effects must be obvious from the function name or clearly documented at the call site.

### Use Types
Prefer typed code in all new work. TypeScript over JavaScript; Python with full type hints.

- Types are the cheapest form of documentation — they make intent explicit without requiring runtime tracing.
- Untyped code hides what values can be and is a common source of silent bugs.
- If adding to an existing untyped codebase, type the module you are touching.

### Constants at the Boundary
- All shared identifiers (API field IDs, project keys, cloud IDs, base URLs) live in a single `constants.js` (or equivalent) imported everywhere.
- Never hardcode these values inline — even once.

### One Concept, One Definition
Duplicated *knowledge* — a rule, value, type, or calculation — is a defect the moment it exists, not at the third instance. The rule-of-three trigger in Tier 2 governs duplicated *shape* only.

- A type, constant, or function is declared in exactly one module; if two files need it, it moves to a shared one and both import it. Two live definitions of one safety-critical type — a `Money` interface in one module and a `Money` inferred from a schema in another — is what rule-of-three permits and this forbids.
- **Derive, never restate.** Types come from the schema that validates them (`z.infer`, Pydantic), never hand-written beside it. A projection is the narrower schema applied, never a hand-listed field set — that silently drops the next field added, with no test failing.
- The test when unsure: *when this changes, must both places change together?* Yes → one definition. No → leave it alone.
- Shared domain primitives live in the shared module, not inside one feature another feature also needs. A lower layer never imports from a higher one; if a shared thing lives in a feature, moving it is the fix, not importing upward.

### Shallow Nesting
**Preference** — the whole section; 2 levels is the default depth.

- Max 2 levels of nesting inside a function. Extract early-return guards or named functions instead.
- Prefer flat over nested data structures when the shape is under your control.

### YAGNI — Don't Build for Hypothetical Requirements
- Only build what is needed for the current task.
- Do not add parameters, options, config flags, or code paths "in case we need it later."
- If a future requirement arrives, add it then — with full context. Speculative code is always wrong in ways you can't predict.

### Comments Explain Why, Not What
- Code should be self-documenting — if a comment is needed to explain *what* code does, rename or restructure instead.
- Comments are for *why* a decision was made: non-obvious tradeoffs, external constraints, known limitations.

```js
// Bad — explains what, which the code already says
// Loop through issues and build ticket objects
const tickets = issues.map(buildTicket);

// Good — explains why
// Jira rejects ADF with trailing newlines; strip before sending
const body = content.trimEnd();
```

### Command-Query Separation
- A function either **returns a value** or **causes a side effect** — not both.
- Fetching data: returns a value, causes no side effects.
- Saving/sending/mutating: causes a side effect, returns nothing meaningful (or a success/error signal only).
- Mixing both in one function makes behavior unpredictable and hard to test.

```js
// Bad — fetches AND saves, unclear what the return value means
async function fetchAndSaveIssues() { ... }

// Good — separated
const issues = await fetchIssues();
await saveIssues(issues);
```

### Immutability Preference
- Do not mutate inputs. If a function receives an object or array, return a new one instead of modifying it.
- Mutations that happen inside a function are invisible to the caller and a common source of silent bugs.

```js
// Bad — mutates the input
function addStatus(issue) {
  issue.status = 'open';
  return issue;
}

// Good — returns a new object
function addStatus(issue) {
  return { ...issue, status: 'open' };
}
```

---

## Tier 2 — Apply When Triggered

These are sound principles that create unnecessary complexity when applied too early. Each has a specific trigger condition. Do not apply them before the trigger is met.

### DRY — Extract duplicated *shape* at the third repetition
**Trigger:** The same code *shape* appears in 3 or more places and is stable (not still changing). Duplicated **knowledge** never waits — it is Tier 1, under "One Concept, One Definition".
- Before the third instance: duplicated shape is acceptable. Two components that merely look alike may diverge tomorrow.
- At the third instance: extract a named function or module — by then the shared abstraction is obvious rather than guessed.
- Do not DRY things that are still evolving — premature abstraction is worse than duplication.

### Fixing Duplicated Logic — Fix the siblings, or file the work
**Trigger:** You are fixing a defect in logic that exists in more than one place — copies of a script, a helper pasted into a second file, parallel implementations of one rule.
- The other copies are inside the change's blast radius, not collateral to it. Check them in the same pass.
- Fix them alongside it, or **file the work in the same turn**. A note in a commit message, a review comment or a findings buffer is not a fix: the next person to open that copy has no cue it is wrong, and the defect outlives every session that knew about it.
- Where the ticket's scope genuinely forbids widening it, filing the sibling row *is* how this rule is satisfied. What is never acceptable is the observation dying with the session that had it.

### Deep Modules — Wrap when the interface stabilizes
**Trigger:** A module has been in use across 2+ callers and its internal implementation has changed at least once.
- At that point, define a clean public interface and hide the internals.
- A deep module has a simple entry point and complex internals — not a shallow wrapper over complexity.

### Shared Utilities — Extract when copied across files
**Trigger:** A helper function has been copied (not just written once) into a second file.
- At that point, move it to a module named for what it does — `money.js`, `date.js`, `redaction.js`.
- **`utils`, `helpers`, `common`, and `misc` are banned as destinations.** One file holding money maths, date formatting, and SSN masking is three purposes wearing one name, and nothing ever leaves it once it lands there. Several small, obviously-named modules are cheap; a grab-bag is not.
- Do not create utility files speculatively, and keep a helper used only inside its own module private rather than exporting it.

### Interface Abstraction — Generalize when you have two implementations
**Trigger:** You are writing a second implementation of something that already exists.
- At that point, define a shared interface or base pattern both implementations follow.
- Do not abstract for a hypothetical second implementation that doesn't exist yet.

### Dependency Injection — Pass dependencies in when testing gets painful
**Trigger:** A function has 2+ external dependencies (API clients, file system, browser) and is difficult to test without running the real thing.
- At that point, accept dependencies as parameters instead of instantiating them inside the function.
- This makes the function testable by passing in a mock, and makes its dependencies explicit to the caller.

```js
// Bad — hardcoded dependency, untestable in isolation
async function fetchIssues() {
  const client = new JiraClient(process.env.TOKEN);
  return client.get('/issues');
}

// Good — dependency injected, testable with a mock
async function fetchIssues(client) {
  return client.get('/issues');
}
```

---

## Tier 3 — Revisit When the Codebase Matures

The practices a maturing project needs each have a fuller home elsewhere in these conventions. Tier 3's job is the **trigger**: notice when a project has crossed into needing them, then go apply the real convention.

Flag for review when any is true:
- The codebase spans 10+ files with shared dependencies.
- A second person starts making regular changes — this is the `collaboration: collaborative` switch (see `collaboration-modes.md`).
- The project gains real users — this is the `release: released` switch, which requires a staging environment (see `environment-conventions.md`).
- A bug escaped to production that a test would have caught.

When triggered, adopt the practices where they live:
- **CI-enforced tests and required checks** → `testing-conventions.md`, `cicd-conventions.md`.
- **Advanced testing techniques** (property-based, contract, mutation, fuzzing, load) — each with its own maturity trigger → `testing-conventions.md` ("Advanced Techniques — Reference, Not Rule").
- **PR + review gates before merge** → `cicd-conventions.md` (collaborative mode); the review criteria are the Review Checklist below.
- **Strict, documented module boundaries** (what each module exposes and hides) → `architecture-conventions.md`, `documentation-conventions.md`.
- **Observability before real users** (error tracking, logs, metrics) → `observability-conventions.md`, `deployment-conventions.md`.
- **A staging environment and a promotion path** once anyone but you depends on the project → `environment-conventions.md`.
- **Progressive release and a kill switch on risky paths** once there are real users to protect → `progressive-delivery-conventions.md`.
- **Infrastructure defined in code, and a restore you've actually tested** → `infrastructure-conventions.md`.

---

## Review Checklist

Run this before finalizing any change — new code, edit, or refactor. **42 items across 15
sections is too much for one pass from memory, so delegate it**: dispatch one subagent per
section, scoped only to the tools that section needs (read + grep covers all of them; none
need write access), run them in parallel, and read back a pass/fail-with-reason from each
before finalizing. Use judgment on which sections apply — a one-line doc fix doesn't need a
RELEASE or PERSISTED DATA pass, and running all 15 regardless of change size is the ceremony
this delegation exists to cut. An item marked "→ automated" below is already checked by a
committed guard; don't re-run it by hand.

```
NAMING
  [ ] Functions and files are named for exactly what they do
  [ ] No ambiguous names, no single-letter variables outside loops

RESPONSIBILITY
  [ ] Each function does one thing
  [ ] Each file has one clear purpose

SAFETY
  [ ] Required inputs are validated at the top
  [ ] Errors are thrown, not silently swallowed
  [ ] No hardcoded strings or magic numbers (use constants.js)
  [ ] Fixing a defect in logic that exists in more than one copy? → siblings fixed, or the work filed

SECURITY
  [ ] No secrets in the diff — not even "temporarily" → automated where a staged-diff
      secret scan is wired up (e.g. `hooks/scan-staged-for-secrets.sh`)
  [ ] External input validated server-side, not just in the UI
  [ ] Change touches auth/credentials/data visibility? → run security-conventions.md security pass

PRIVACY & DATA
  [ ] No PII/secrets in logs, traces, or analytics (identifiers, not contents)
  [ ] New sensitive data, new egress destination, or data sent to a model? → run data-privacy-conventions.md pass

USER-FACING UI
  [ ] Semantic, keyboard-operable, AA contrast, uses the design system → see accessibility-conventions.md

COMPLEXITY
  [ ] Nesting is 2 levels or fewer inside functions
  [ ] No clever code that requires a second read
  [ ] No speculative code — only what the current task requires (YAGNI)

SIDE EFFECTS
  [ ] Functions either return a value or cause a side effect — not both
  [ ] Inputs are not mutated — new values are returned instead

COMMENTS
  [ ] Comments explain why, not what
  [ ] If a comment explains what the code does, rename or restructure instead

TESTING
  [ ] Tests written before implementation — see testing-conventions.md

ENVIRONMENT & CONFIG
  [ ] New config is injected per-environment, not branched on in code, and added to .env.example
  [ ] Nothing outside production references production hosts, data, or credentials
  [ ] Infrastructure change is in the repo, not clicked into a console → infrastructure-conventions.md
  [ ] Change needs verifying in a deployed environment before users see it? → environment-conventions.md

RELEASE (released projects — progressive-delivery-conventions.md)
  [ ] User-facing behavior change ships dark, not on for everyone at once
  [ ] Writes data, sends communication, or costs money per call? → kill switch
  [ ] Every new flag has an owner and an expiry date recorded now
  [ ] Flag checked once at a boundary, not threaded through logic; both states tested
  [ ] Nothing gates access or permissions with a flag — that's authorization

PERSISTED DATA
  [ ] Schema change is additive, and separate from the code that depends on it
  [ ] Forward fix for this migration is written down; no reliance on rolling back
  [ ] Seeds/fixtures updated in the same commit as the shape they describe
  [ ] Destructive or irreversible step? → migration-conventions.md, and verify a restore first

TIER 2 TRIGGERS — check before adding abstraction
  [ ] Duplicated knowledge (a rule, value, type, calculation)? → Tier 1, fix now, don't wait for a third
  [ ] DRY extraction of duplicated *shape*: is this the 3rd+ instance?
  [ ] Utility extraction: was this actually copied from another file — and is the destination named for what it does?
  [ ] Interface abstraction: does a second implementation actually exist?
  [ ] Dependency injection: does this function have 2+ external deps that make it untestable?

TIER 3 CHECK — is it time to level up?
  [ ] Are we at 10+ files with shared dependencies?
  [ ] Has a bug escaped that a test would have caught?
  [ ] Is more than one person making regular changes?
  [ ] Does anyone but me depend on this now? → release: released, and staging is required
```

---

## Working with AI

AI coding tools (Claude Code, Copilot, Cursor) are the default development workflow. The conventions above already produce code that AI tools reason about well — explicit, typed, named, and flat. Two additional practices matter.

### Review AI Output Like a Junior Engineer's PR

AI-generated code is confident, fluent, and sometimes subtly wrong. Treat every AI-generated diff as a PR from a smart junior who may have missed a constraint.

- Does this match the intent, or just the letter of the instruction?
- Are there edge cases the AI didn't handle?
- Does this introduce any security vulnerabilities (injection, over-permissioning, exposed secrets)?
- Does this follow the conventions in this repo, or did the AI default to its own style?

Never ship AI-generated code without reading it. Test coverage is the primary defense against accumulated AI errors.

### What Not to Delegate to AI

- **Architectural decisions** — AI generates plausible architecture that fits common patterns, not your specific constraints.
- **Security-sensitive design** — always review auth flows, credential handling, and access control yourself.
- **Judgment calls about what to build** — that is product thinking, not code generation.

Use AI for: implementation within a defined structure, boilerplate, refactoring to a known pattern, test generation for known behavior.

---

## What This File Is Not

- It is not a style guide — use a linter and formatter for that (ESLint + Prettier).
- It is not exhaustive — if a principle isn't here, default to KISS.
- It does not define testing standards — those are in `testing-conventions.md`.
- It is not permanent — update it when a Tier 2 trigger is consistently met across the project, or when a Tier 3 threshold is crossed.
