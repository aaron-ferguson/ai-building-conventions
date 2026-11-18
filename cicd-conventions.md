# CI/CD & Code Review Conventions

This file defines continuous integration, automated checks, and the code-review process. It is loaded into AI context when a task touches pipeline config, branch protection, or review workflow.

**This is the most collaboration-mode-dependent file in the set.** Most of it describes the *collaborative* path. A solo project adopts the automatable parts (they're cheap and catch your own mistakes) and skips the human-coordination parts (there's no second human to coordinate with). Git branching strategy referenced here is a *preference*, not a principle — a company profile or project may override it (`CONVENTIONS_CORE.md` → "How overrides work").

---

## What CI Enforces (Both Modes, When CI Exists)

The value of CI is a consistent, un-skippable gate that runs the same way regardless of who (or what) made the change. When a project has CI, it runs, at minimum:

- **Tests** — the suite passes (`testing-conventions.md`).
- **Lint + format check** — the linter and formatter agree the code is clean (these are the style authority, not the conventions files).
- **Typecheck** — typed code actually typechecks (`coding-conventions.md`).
- **A secret scan** — no credential slipped into the diff (`security-conventions.md`). Cheap insurance, worth it even solo. Include a check that infrastructure state files never appear in a diff (`infrastructure-conventions.md`) — they carry plaintext secrets.

CI runs the same checks you're supposed to run locally. It exists because "supposed to" fails silently and CI doesn't.

**The local gate and CI run one command.** A pre-push hook and a CI job that each list their own steps drift apart, and the one that drifts is the one nobody watches: one project's CI failed on every run for three months, unnoticed, because its hook ran a passing set of suites while CI needed a database it never started. Define the full gate once (`npm run test:all` or its equivalent) and have both invoke it.

**A red default branch is checked, not assumed.** Before pushing, read the default branch's latest CI result. If it is red, fixing it comes before new work; a gate that cannot pass as configured is a defect in the gate, not noise. A gate that is always red guards nothing — the permanently-red check of the next paragraph, reached by neglect rather than by introduction.

**A check introduced against an already-dirty codebase gets a remediation decision in the same change, not silence.** A guard is allowed to find pre-existing violations it didn't create — but if nothing decides what happens to them (fix the baseline, scope the check to new work only, or accept it and say so), the check reports the same count forever, and a permanently red or permanently-warning check is one people learn to route around. The decision is often not the guard-writer's to make alone (rewriting shared history, say), so escalate it rather than picking silently — but escalate it now, while the gap is understood, not later when nobody remembers why it's there.

## By Collaboration Mode

**Solo:**
- Tests run locally in the TDD cycle. CI is *optional but recommended* once a project outlives a weekend — a green-check gate catches the mistake you'd otherwise push.
- No PR or approval required. Commit to `main`, self-review against the `coding-conventions.md` checklist first.
- Branch protection is unnecessary overhead — you are the only writer.

**Collaborative:**
- CI is **required and enforced.** The checks above must pass before merge — no merging red, no exceptions negotiated per-PR.
- **Branch protection is on:** no direct pushes to `main`; changes land through pull requests.
- Every PR gets **at least one approving review from someone other than the author** before merge.
- `--no-verify` and force-pushes to shared branches stay off (`git-conventions.md`).

## The Pull Request (Collaborative Mode)

- **One logical change per PR.** A reviewable PR is small enough to actually review; a 2,000-line PR gets rubber-stamped, which is the same as no review.
- The PR description says *what changed and why* — the reasoning that won't be obvious from the diff (mirrors the commit and comment rules).
- CI must be green before review is requested — don't spend a human's attention on something the machine would have rejected.

## Reviewing Code (Collaborative Mode)

The reviewer runs the `coding-conventions.md` review checklist against someone else's change, plus:

- Does it do what the PR says, and only that?
- Are there edge cases or failure modes the author missed?
- Does it match repo conventions, or introduce a divergent style?
- Does it touch auth, data visibility, or sensitive data? → trigger the `security-conventions.md` / `data-privacy-conventions.md` pass.
- Does it change a schema or infrastructure? → those get more scrutiny than ordinary code, not less, because review is the last cheap moment (`migration-conventions.md`, `infrastructure-conventions.md`).

**AI-generated diffs get a human author-of-record** who read and understood the change before requesting review (`coding-conventions.md` — "Review AI Output Like a Junior Engineer's PR"). "The AI wrote it" is never a reason a diff got less scrutiny — it's a reason it gets the same scrutiny a junior's PR would.

## Deploy Pipeline

CD specifics — what a merge triggers, rollback, the act of deploying — live in `deployment-conventions.md`; which environments exist and the promotion path between them live in `environment-conventions.md`. The one rule that spans all three: **a deploy is an explicit decision, never an automatic side effect the pipeline makes for you** without the approval gate.

Two things the pipeline should enforce rather than leave to habit:

- **Environment-scoped secrets.** A job that deploys staging cannot read production credentials. Where the platform supports environment-level secrets (GitHub Environments, for example), use them — a workflow gets a given environment's secrets only when it targets that environment.
- **An approval gate on production, in the pipeline.** Required-reviewer protection on the production environment turns "never deploy without approval" into a mechanism. Note that on GitHub this specific protection is limited to public repos on Free/Pro/Team plans — for private repos it needs Enterprise, so on smaller plans the gate stays a manual convention.

## Company Overrides

Required checks beyond this baseline, mandated branching strategy, and compliance sign-off gates are company-specific — record them in the company profile (see `companies/_template.md`), where they override the preference-level defaults here.
