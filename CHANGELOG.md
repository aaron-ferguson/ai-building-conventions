# Changelog

## Unreleased

- A unit of work is now sized by its outcome rather than calendar time — one outcome is one ticket across sessions, split only where a part has its own outcome (product-definition-conventions.md, core).
- documentation-conventions.md gains "Where Knowledge Lives": status, project traps, project rules and cross-project rules each have a home, and assistant memory holds only a preference not yet promoted (also in the core).
- cicd-conventions.md: the local gate and CI run one command, and a red default branch is checked before pushing and fixed before new work.
- testing-conventions.md: the core journey gets an E2E test that plays it in sequence, not one spec per step.
- accessibility-conventions.md: an accessible name contains the control's visible text (WCAG 2.5.3), checked where an acceptance criterion first pins an `aria-label`.
- testing-conventions.md: four ways a UI assertion that waits or reads the DOM passes a mutant — a retrying absence over a self-clearing element, a text match over a hidden one, a focus check before a deferred move, and a keyboard walk that starts where a re-rendered element was.
- migration-conventions.md: a migration redefining a database function starts from its live definition, never the newest file's `CREATE` text, which an in-place patch leaves stale (also in the core).
- security-conventions.md: a role's need ("the host needs to…") is a server capability the client renders, never client logic.

- The links check and the machine-specifics check now refuse with exit 2 if they cannot read a file or a named workspace dir is missing, instead of reporting all clear (0017).
- Sessions now have a vendor-neutral agent-session-conventions.md covering context, delegation and handoff, indexed from the core under AI & tooling (0010).
- A new scripts/check-gitignore-essentials.sh reports which of git-conventions.md's .gitignore Essentials a project's .gitignore does not cover, as git itself would match them (0015).
- Style rules in coding-conventions.md — function verb names, abbreviations, the file case scheme, no clever one-liners, nesting depth — are now marked preferences a project's CLAUDE.md or company profile may override; every unmarked rule is still a principle (0005).
- Agent sessions in this repo are now stopped by a PreToolUse hook before a force push (including -f clusters and +refspec), git reset --hard, --no-verify or commit -n, an amend of a commit already on the upstream, or a rebase of a branch that has an upstream; hooks/block-destructive-git-commands.sh fails closed and can be wired into other projects (0014).
- A new ai-use-conventions.md says when a commit carries the AI co-authorship trailer: if and only if agent output is in the diff. The trailer is given as a form, not a fixed string, and history is never rewritten. The file also sets three acceptable-use rules. git-conventions.md now points there, and the company template gains sanctioned-uses and stricter-only attribution slots (0011).
