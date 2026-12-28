# Worker brief template

Copy this, fill every section, and delete only the lines that truly don't apply. A section you can't fill means the WP isn't ready to brief: investigate first or ask the owner.

```markdown
You are a worker thread. Coordinator thread id: <coordinator id>. Send QUESTIONS and DONE with
t3_thread_send (mode "auto") to that id, including your own thread id. A final chat message is not enough.

## WP <name>: <one-line goal>
Closes #<n>. Tier: **standard | crucial** (crucial = auth, schema, money/paid calls, save/merge,
state machines, validators/mutations, shared helpers, other people's data).

## Decisions already made (fixed: do not revisit)
- <decision> (owner, <date> / ADR <n> / locked mockup <file>)
- ...

## Decisions you must NOT make (ask in QUESTIONS if you hit them)
- <open product question the work may run into, e.g. "what happens to a push during quiet hours">
- Anything not covered here that changes what a user sees or pays.

## Read first (checked: each one exists and says what is claimed)
- <path or doc §/item> — <why>
- Project standing checklist: <AGENTS.md § / LESSONS entries for this area>

## Backend status, save semantics and copy
- Backend: <each function / env var / index / migration it needs: on origin/main? deployed to dev and prod? or added by this WP>
- Save semantics: <when data saves; navigation away; validation errors; concurrent edits> (or "no form/editor")
- Copy: <exact user-facing text> (or listed under "must NOT make")

## Context you'd otherwise search for
- Current code: <snippet or file:line range>
- Types / schema / validators to reuse: <names + paths>
- Callers and how they use it: <file:line>
- Real sample data: <a real export/payload/grid, or a path to one>
- Known gotchas: <from LESSONS>

## Steps (one change per step)
1. <file>: <exact change, function name and signature, validator, copy text>
2. ...

## Tests
- Add/extend <test file>: <cases: success, failure, edge>
- Commands: targeted `<cmd>` while working; the full gate (`bun run check`) ONCE at the end, in the background.

## Boundaries
- Don't touch: <files/areas>
- Don't watch the PR or wait on bot checks; don't merge.

- Version, ADR and changelog: follow AGENTS.md (number allocation at merge, changelog fragments); never pick the next number by hand.
- Heavy local jobs (load test, audit, e2e suite): run them under `bash ~/.claude/skills/thread-orchestrator/scripts/machine-lock.sh run --label "<wp>" -- <cmd>`.
- Keep your worktree until the PR is merged or closed.

## Self-review
- Read-only Agent on `git diff origin/main...HEAD` with this goal, on <the confirmed review model; default Sonnet; Opus only for bidding/sale timing, money, auth, schema or data migrations>. One recheck at most, on Sonnet, limited to the fix commits.
- If the review agent is still "starting" after 10 minutes, cancel it and run it once on another model.
- UI change: Sonnet UI review at phone and tablet widths, portrait and landscape; every route using a changed shared layout.

## Done when
- <observable behaviour / screen state>
- Gate green; PR open with `Closes #<n>` and the attribution line.

## End report
`DONE <name>: PR <url>, SHA, checks, review findings fixed/declined, owed ops, open questions`, then stop.
```

## Before sending, check
- [ ] Every cited doc, item, ADR, issue and file opened and confirmed (no "item 14" that doesn't exist).
- [ ] Every product choice the worker could face is either in "already made" or in "must not make".
- [ ] Tier set; crucial if in doubt.
- [ ] Real sample data included if the WP parses or shapes external data.
- [ ] Standing checklist for the area pasted in.
