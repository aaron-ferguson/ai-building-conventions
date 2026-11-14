# Changelog

## Unreleased

- The links check and the machine-specifics check now refuse with exit 2 if they cannot read a file or a named workspace dir is missing, instead of reporting all clear (0017).
- Sessions now have a vendor-neutral agent-session-conventions.md covering context, delegation and handoff, indexed from the core under AI & tooling (0010).
- A new scripts/check-gitignore-essentials.sh reports which of git-conventions.md's .gitignore Essentials a project's .gitignore does not cover, as git itself would match them (0015).
