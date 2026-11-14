# AI Use Conventions

Who is credited for AI-assisted work, and what an agent may be pointed at. Data egress, secrets and what not to delegate are owned by other files and cited here, not restated.

---

## Attribution

- **A commit carries a co-authorship trailer if and only if agent-generated content is in its diff.** The reason is provenance and honest attribution: the history records where its content came from. Whether AI-assisted code can be copyrighted is an unsettled question, and this rule takes no position on what the law is; a consistent record is what keeps the history useful however it is settled. A trailer on some AI-assisted commits and not others is worse evidence than either consistent practice.
  - An agent wrote the change end to end → trailer.
  - A human wrote the change and an agent only reviewed it → no trailer; none of the agent's output is in the diff.
  - An agent applied a mechanical change, such as a reformat → trailer; its output is in the diff.
- **The trailer is a form, not a literal string:** `Co-Authored-By: <assistant name> <its noreply address>`, the assistant's own attribution line. Past commits in any earlier spelling remain conformant, a commit with no trailer is not reinterpreted, and history is never rewritten to add or normalise trailers — a rewrite makes every past commit ambiguous evidence.
- **The degree of assistance is not recorded.** There is no shared vocabulary for it, a self-reported degree cannot be verified, and the difference between an agent as co-worker and as sole author is carried by the human commit author having reviewed the diff (`coding-conventions.md` → "Review AI Output Like a Junior Engineer's PR").
- **This is a principle.** A company profile may make it stricter — a required spelling, an extra trailer — but may not remove or weaken it (`CONVENTIONS_CORE.md` → "Profiles & How Overrides Work").

## Acceptable Use

- **The human who commits is the accountable author of what they commit**, whoever generated it. "The agent wrote it" excuses no defect, licence breach or leak; without this rule, output has no owner.
- **Point an agent only at code and data you are authorised to work on.** Delegating to an agent extends your reach to it; it never adds reach you lack. Which data may reach a model at all, and what standing access an agent may hold, are owned by `data-privacy-conventions.md` → "Redact Before Data Leaves Your Boundary" and `security-conventions.md` → "Production Access Is Least-Privilege".
- **Never have an agent reproduce third-party material you could not paste in yourself** — licensed code, a paywalled text, another organisation's internal document. Routing it through a model does not change whether you may copy it, and the history attributes the copy to you.
- Secrets never enter AI context (`security-conventions.md` → "Secrets Never Touch the Repo"); what stays with a human is `coding-conventions.md` → "What Not to Delegate to AI".
