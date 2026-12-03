# Playbook: sync (apply audit findings)

Goal: bring a project back in sync by applying audit findings safely, in a controlled order, with the user approving each group. Follow the guardrails in `SKILL.md`.

## 1. Get the findings

Use the audit report from this conversation. If there is none, or the repo changed since, run `playbooks/audit.md` first. With `--dry-run`, print the ordered fix plan and stop.

Create the branch first: `git fetch && git checkout -b docs/sync-agent-docs origin/<default>`.

## 2. Order

Apply in this order; within a group, one finding at a time when the diff is non-trivial.

1. **Safe** (`safe` kind): fix dead links; render missing files from `templates/` (same rendering rules as `init`); fix formatting; append missing `.gitignore` lines; add PR-template checklist items.
2. **Untrack scratch:** `git rm -r --cached conductor/opencode_tasks/` (files stay on disk) and confirm the ignore rule.
3. **Reality-to-docs** (drift where the code is right): update commands, versions, repo map, thresholds and referenced paths in the docs to match the repo. Read the real value again just before writing it.
4. **Structure** (`approve` kind): move finished tracks to `conductor/archive/` (and set their entry in STATUS and CHANGELOG), remove leftover registry/index/metadata files, collapse duplicate rule files, remove or link repeated facts, retire backlog files that duplicate the tracker. Each removal is listed and approved first; use `git mv` or `git rm` by explicit path.
5. **Decisions** (`decision` kind): present each conflict with both sides quoted and a recommendation. Apply only the chosen side. If a rule is stricter than enforcement, ask whether to add enforcement (hook, CI, lint) or relax the rule. Record any real choice as an ADR and any surprise as a LESSON.
6. **Guards** (G findings): wire a present-but-unwired guard; add a missing one following "Existing repos" in `templates/guards/README.md` (never wire a guard that fails; clean up first or record the plan). Revert a loosened guard only after the user confirms (`decision`). G6 sweep findings are not fixed here: file them as one tracking issue if the user agrees, and link it from STATUS "Next".
7. **STATUS last:** update `docs/STATUS.md` (in progress, next, done, open questions, `Last updated`) so it reflects the state after the sync, including anything left unresolved.

Rules for every change:

- Rules and decisions are never silently rewritten to match reality; docs of fact are.
- Read a file immediately before editing it. Keep its line endings.
- Independent, mechanical batches (for example updating versions across many docs) may be delegated to subagents with disjoint files; review their diffs.
- Never widen scope: fix what the finding names.

## 3. Approve and apply

For each group show the diff or the list of paths, get a yes, apply, then move to the next. Skip anything the user declines and list it under "Deferred" (it goes into STATUS "Open questions" if it is a decision).

## 4. Verify

- Re-run the audit (all checks in scope). The remaining findings must be exactly the deferred ones. No `high` findings may remain unless deferred by the user.
- Run the project's formatter over the changed markdown, and its lint/test/build if hooks require them.
- Check that no reference to a moved or deleted path remains (`Grep`).

## 5. Finish

Follow "Finish" in `SKILL.md`. If asked to commit: stage explicit paths only, one commit per group when the groups are unrelated, then push and open a PR that lists what was fixed, what was deferred and why.
