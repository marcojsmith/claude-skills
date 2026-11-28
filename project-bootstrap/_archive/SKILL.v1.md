---
name: project-bootstrap
description: Set up OR audit the agent-context doc system in a project - AGENTS.md, CLAUDE.md, .claude/rules/claude.md, docs/STATUS.md, the conductor/ workflow (product, tech-stack, workflow, tracks) and project memory. Works on new repos (create everything) and existing repos (detect what is missing, add it, suggest cleanup). Use when the user says "bootstrap project docs", "set up conductor", "init agent docs", "audit project docs", "check project setup", or starts a new project and wants the same doc workflow as ticket-lynx/AgriBid.
---

# Project bootstrap

Creates the doc system where `docs/STATUS.md` is the live source of truth for project-level work state, `AGENTS.md` holds shared agent rules, `CLAUDE.md` only imports it, and `conductor/` holds product context, the dev workflow and per-feature tracks. Never overwrite an existing file: read it, then merge or ask.

## 0. Pick the mode

Run the audit (section 6) first, always. If the repo has none of the target files it is a **new project**: do sections 1-5. Otherwise it is an **existing project**: use the audit report to create only what is missing (using the templates below), then present cleanup suggestions. Never apply cleanup (deletes, moves, rewrites) without user approval; missing-file creation is fine to do after confirming the report.

## 1. Gather facts (ask only what you cannot detect)

Inspect the repo first (`package.json`, lockfile, `tsconfig`, framework config, `.github/workflows`, existing README/CLAUDE.md/AGENTS.md). Then ask the user, in one batch, only for what is missing:

- Project name and a one-paragraph purpose
- Stack, package manager, lint/typecheck/build/test commands
- Git flow (PRs to `main`? direct pushes?) and CI
- Delegation: use opencode/subagents? (if yes, add the Claude-only orchestration rule, section 4)
- User's shell (PowerShell vs bash) for the user-environment memory

## 2. Files to create

### `AGENTS.md` (tool-agnostic; opencode and others read this)
Sections, in order:
1. Framework/breaking-change warning block, only if the stack needs one (e.g. Next.js) - keep any auto-generated block verbatim.
2. `# <Project>` one-paragraph purpose.
3. `## Where work state lives` - exactly:
   - `docs/STATUS.md` is the source of truth for done / in progress / next, operations commands, decisions and open questions. Read it at the start of every session. When you start, finish or change scope of work, update it in the same PR. Do not rely on chat history for state.
   - Pointers to `docs/VISION.md`, `docs/specs/`, and any API/reference notes. New verified external-API behaviour goes in docs, not code comments.
4. `## Stack`, `## Code conventions`, `## Lint / formatting` (with the exact commands to run before done), `## Testing`, `## Git / GitHub`. Fill from detected facts; do not invent rules.

### `CLAUDE.md`
Just `@AGENTS.md` (single line). Keeps one source of truth.

### `docs/STATUS.md`
```markdown
# <Project> - Status

**This is the live source of truth for what is done, in progress, and next.** Read it at the start of every session (human or agent) and update it in the same PR as the work it describes. `docs/VISION.md` is the long-term map, `docs/specs/*.md` are per-feature designs; this file tracks reality against them.

Last updated: <YYYY-MM-DD>

## How to keep this file useful

- **Starting work:** move the item from *Next* to *In progress*, add the branch name and one line on scope.
- **Finishing work:** move it to *Done* with the date and PR number, and record any decision that was not obvious under *Decisions* (with the reason).
- **Unanswered product questions** go under *Open questions*, tagged with which item they block. Do not guess silently.
- **Keep entries short and specific.** Link to a spec or PR instead of copying detail here.
- One line per item. If an item needs a page of notes, put it in a spec under `docs/specs/` and link it.

## In progress
_Nothing in flight._

## Next (prioritised)
1. ...

## Done
_Nothing yet._

## Operations
<!-- Commands to run/deploy/sync. Shell-safe for the user's shell. -->

## Decisions
<!-- Non-obvious choices, each with the reason. -->

## Open questions
<!-- Tag each with the Next item it blocks. -->
```
Seed *Next* from the user's stated goals. Create empty `docs/specs/` (add `.gitkeep`) and a stub `docs/VISION.md` if the user has a long-term direction.

## 3. Memory (per-project, outside the repo)

Dir: `C:\Users\<user>\.claude\projects\<project-path-with-separators-as-dashes>\memory\` (e.g. `C--Users-marco-Projects-foo`). It already exists; write directly. Check for existing files first and update rather than duplicate.

- `project_status_doc.md`:
  ```markdown
  ---
  name: project-status-doc
  description: "docs/STATUS.md is the live source of truth for done / in progress / next work, ops commands, decisions and open questions - read it first, update it with every PR"
  metadata:
    type: project
  ---

  `docs/STATUS.md` in the <project> repo tracks what is done, in progress, the prioritised backlog, operations commands, decisions (with reasons) and open product questions. `AGENTS.md` tells every agent to read it at session start and update it in the same PR.

  **Why:** the user works across many chats and wants context of what needs doing, what is done and what is in progress kept outside chat history.

  **How to apply:** at the start of any <project> task, read `docs/STATUS.md` before planning. When starting, finishing or re-scoping work, update it. Do not rely on chat history for state.
  ```
- `user_environment.md` (type `user`) only if the user's shell differs from the tool shell: give shell-safe commands (e.g. PowerShell quoting), state which shell a command is for.
- `MEMORY.md` index: one line per memory, `- [Title](file.md) - hook`, no frontmatter. Create if missing.

## 4. Optional: orchestration rule (Claude-only)

If the user delegates to opencode/subagents, create `.claude/rules/claude.md` with `@AGENTS.md`, a "master delegator" paragraph, the opencode workflow (task files in `conductor/opencode_tasks/<name>.md` with Context / Instructions / Constraints / blank Results; run `opencode run "Read <file> and execute the plan exactly. Update the ## Results section when done."`; review; clean up), and use OpenRouter model ids. Do NOT put this in `AGENTS.md` (opencode reads that and must not chain-delegate). Also add `@.claude/rules/<stack>_rules.md` imports for any stack rule files.

## 4b. Conductor (product context, workflow, tracks)

`conductor/` is the planning layer. Division of labour: **`docs/STATUS.md`** = one-screen project snapshot (what's in flight, next, decisions); **`conductor/tracks/<id>/`** = detailed plan for one feature/bug/chore; **`conductor/tracks.md`** = registry of tracks. STATUS.md links to active tracks rather than duplicating their task lists.

Layout:
```
conductor/
  index.md              # links to everything below
  product.md            # vision, users, goals, scope
  product-guidelines.md # UX/design/dev principles
  tech-stack.md         # deliberate stack; change here BEFORE implementing
  workflow.md           # task lifecycle (TDD, coverage, commit, git notes, phase checkpoints)
  tracks.md             # registry: Active Tracks / Archive, [ ] [~] [x] legend
  code_styleguides/     # one file per language used (typescript.md, react.md, ...)
  tracks/<id>/          # active work
  archive/<id>/         # completed tracks (git mv from tracks/)
  opencode_tasks/       # only if delegating (section 4); delete after commit
  code_reviews/         # optional: prNN_review_findings.md
```
Track id = `<snake_case_name>_<YYYYMMDD>`. Each track dir has:
- `index.md` - links to spec, plan, metadata
- `spec.md` - overview, scope, acceptance criteria
- `plan.md` - phases > tasks > subtasks with `[ ]`/`[~]`/`[x]`; completed tasks get the 7-char commit SHA; phases end with a "Conductor - User Manual Verification" task and `[checkpoint: <sha>]`
- `metadata.json` - `{track_id, type: feature|bug|chore, status: planned|in_progress|completed, created_at, updated_at, description}`

Lifecycle: create track dir + register under *Active Tracks* in `tracks.md` -> work tasks per `workflow.md` (mark `[~]`, TDD, commit, mark `[x]` + SHA) -> on completion set metadata `status: completed`, `git mv` to `archive/`, move the entry to *Archive* with an updated link.

Bootstrapping steps: detect stack/commands (section 1), then draft `product.md`, `tech-stack.md`, `product-guidelines.md` from README/package.json/user answers (ask for anything unknown, do not invent); copy `workflow.md` adapted to the project's test/coverage/commit/branch conventions (drop git-notes and coverage-threshold steps if the user does not want them); create `tracks.md` with empty Active/Archive sections, `index.md`, and `code_styleguides/` only for languages present. Reference `conductor/` and its file table from `AGENTS.md`.

## 5. Finish

- Show the user a tree of created/changed files, the audit report (existing projects) and any assumptions made.
- Do not commit unless asked. If committing, use a branch, not the default branch.
- Remind the user: every PR updates `docs/STATUS.md`, and finished tracks get archived in `conductor/`.

## 6. Audit an existing project

Read-only pass; output a report with three lists: **Present & OK**, **Missing (will add)**, **Cleanup suggestions**.

Checklist (existence + sanity):
- `AGENTS.md`: has "Where work state lives", Stack, conventions, exact lint/test commands, Git rules. Commands match `package.json` scripts.
- `CLAUDE.md` is just `@AGENTS.md`, or `.claude/rules/claude.md` imports it. Flag duplicated rule text across the two.
- `docs/STATUS.md` present, `Last updated` not stale, In progress matches open branches/PRs (`git branch -r`, `gh pr list`).
- Conductor: every file in section 4b exists; `index.md` links resolve; styleguides match languages in repo.
- Memory dir: `MEMORY.md` index and `project_status_doc.md` exist; index entries point at real files.
- Delegation rule present only in Claude-only file, not in `AGENTS.md`.

Cleanup checks (suggest only):
- `conductor/setup_state.json` stuck at an intermediate step (setup never finished) - finish or delete.
- `tracks.md` vs disk: entries whose folder is missing, folders not registered, completed tracks still in `tracks/` (should be `archive/`), metadata `status` disagreeing with `tracks.md`, dead relative links.
- Active tracks with no recent commits (stale) or all tasks `[x]` but not archived.
- `workflow.md` / `AGENTS.md` referencing files that do not exist (e.g. `Checklist.md`, `codebase_notes.md`) or tools not installed (e.g. `coderabbit`); commands that differ from `package.json`.
- Overlap: task lists duplicated between `STATUS.md` and `plan.md`; product facts duplicated between `README.md`, `product.md`, `AGENTS.md`.
- `opencode_tasks/` files whose work is already merged (delete); stray one-off prompt/plan files at `conductor/` root (move to `archive/` or delete).
- Docs unreferenced from `index.md`/`AGENTS.md`; oversized `AGENTS.md` (move detail to docs, link it).
- Uncommitted or untracked conductor files worth committing.

For each suggestion give: file, problem, proposed action, and ask before applying.
