---
name: project-bootstrap
description: Set up, adopt, audit or re-sync the agent-context doc system of any project (AGENTS.md rules incl. slop rules and guards, docs/STATUS/CHANGELOG/LESSONS/decisions/architecture/product, conductor tracks, PR template, project memory). Modes - init (new repo), adopt (migrate existing docs), audit (read-only drift review), sync (apply audit fixes). Stacks - react-vite, nextjs. Use when the user says "bootstrap project docs", "init agent docs", "set up AGENTS.md / STATUS.md / conductor", "adopt/migrate docs", "audit project docs", "is this project out of sync", "clean up the docs", "add slop guards", "check for slop", or starts a new project.
argument-hint: "[init|adopt|audit|sync] [--stack react-vite|nextjs|auto] [--scope all|docs|conductor|memory] [--dry-run] [--no-delegation] [--path <dir>]"
---

# Project bootstrap

One doc system for every project. Rules and templates live in this skill (`templates/`, `playbooks/`); nothing here is specific to any one project. Never overwrite an existing file: read it, then merge or ask.

## Arguments

`$ARGUMENTS` = `[mode] [flags]`.

| Mode    | Use when                                           | Reads/writes                                                            |
| ------- | -------------------------------------------------- | ----------------------------------------------------------------------- |
| `init`  | New or empty repo (none of the target files exist) | Creates all files from templates                                        |
| `adopt` | Existing repo with its own docs, notes, checklists | Classifies existing docs, proposes a migration, executes stage by stage |
| `audit` | Any repo; check it is in sync and complete         | **Read-only.** Produces a findings report                               |
| `sync`  | After `audit` (or on request)                      | Applies approved findings, one at a time                                |

Flags:

- `--stack react-vite|nextjs|auto` (default `auto`): which `templates/stacks/*` module to merge. `auto` detects from the manifest; ask if ambiguous or none match (then use core only).
- `--scope all|docs|conductor|memory` (default `all`): limit what is created or audited.
- `--dry-run`: print the file tree and the plan, write nothing.
- `--no-delegation`: skip the Claude-only orchestration rule and delegation notes.
- `--path <dir>`: target repo root (default: current working directory).

No mode given: run the detection below and **recommend** a mode; do not start writing until the user confirms.

- Target files absent (no `AGENTS.md`, no `docs/STATUS.md`, no `conductor/`) and few markdown files -> recommend `init`.
- Markdown docs exist but not this layout -> recommend `adopt`.
- This layout already exists -> recommend `audit`.

## The design (what every project ends up with)

One home per kind of information. Other files link, never copy.

| Kind                                   | Home                                                                                    |
| -------------------------------------- | --------------------------------------------------------------------------------------- |
| State: in progress / next / blocked    | `docs/STATUS.md` (read at every session start; updated in the same PR as the work)      |
| History: what shipped                  | `docs/CHANGELOG.md`                                                                     |
| Lessons: gotchas, non-obvious findings | `docs/LESSONS.md` (dated one-liners)                                                    |
| Decisions: why X was chosen            | `docs/decisions/NNNN-title.md` (short ADRs)                                             |
| Reference: stack, repo map, data flow  | `docs/architecture/overview.md` (+ topic folders)                                       |
| Product: vision, roadmap               | `docs/product/`                                                                         |
| Rules and commands                     | `AGENTS.md` (short; the one file agents must read fully)                                |
| Plans for work in flight               | `conductor/tracks/<name>_<YYYYMMDD>/{spec,plan}.md`; finished -> `conductor/archive/`   |
| Backlog and bugs                       | The issue tracker, not a file                                                           |
| Local scratch                          | `conductor/opencode_tasks/` (gitignored, never committed)                               |

Root also has `README.md` (for humans) and `CLAUDE.md` = `@AGENTS.md` (or `.claude/rules/claude.md` that imports it plus the Claude-only delegation rule).

Maintenance rules baked into the generated files: `AGENTS.md` stays under ~200 lines (detail moves to `docs/`); STATUS keeps only the last ~10 Done items; every PR updates STATUS; non-obvious findings go to LESSONS, real choices to an ADR; frozen documents get a dated banner and are not edited.

Code rules baked in too: `AGENTS.md` has a "Slop" section (every line must earn its place), and `init` installs guards that enforce what a machine can check — `max-lines` with comments counted, a comment slop script with a shrink-only baseline, knip, and a secret/dependency scan — wired into `check` and the pre-push step (`templates/guards/`). `audit` checks the guards are present, wired, green and not loosened, and sweeps for the slop they miss (G checks).

## Guardrails (all modes)

- Stage files by explicit path. Never `git add .` or `git add <dir>` while untracked files that are not yours exist; check `git status` first.
- Work on a new branch from the default branch (`git fetch`, then `git checkout -b <type>/<name> origin/<default>`). Never commit to the default branch. Do not commit or push unless asked; if asked, open a PR whose body ends with the attribution line the harness specifies.
- Delete or move only what an approved plan lists. Look at a target before deleting it. Prefer `git mv`, and keep originals in `docs/archive/` when their content is not fully migrated.
- Never invent facts. Versions, commands, thresholds and directory trees are read from the repo (manifest, scripts, config, listings). Anything unknown becomes a `<!-- TODO: ... -->` or a question to the user.
- Verify every command written into `AGENTS.md` exists (a script in the manifest, or the binary). Report any that do not.
- Run the project's formatter (e.g. Prettier) over generated markdown.
- Use the shell the user has (Git Bash on Windows). Do not rely on `python3` (it can be a Windows Store stub); prefer the dedicated tools (Read, Glob, Grep) and plain shell.
- Keep each file's existing line endings; do not churn whole files.
- Use stacked PRs only on request, and say so when a PR's base is not the default branch.

## Rendering templates

Templates are in `templates/` and end in `.tmpl`; the rendered file drops the suffix and lands at the path shown in `playbooks/init.md`.

The full placeholder table, block names and rules are in `templates/README.md`; read it before rendering. In short:

- `{{PLACEHOLDER}}` values come from detection or the user. Leave none unresolved: replace with a `<!-- TODO -->` and list it in the final report.
- `<!-- IF:name --> ... <!-- ENDIF:name -->` keeps the content when the feature applies; `<!-- IF:!name -->` keeps it when it does not. Dropped blocks lose their markers too. Names: `ui`, `delegation`, `coderabbit`, `versioning`, `deploy`.
- `{{STACK_RULES}}` is replaced with the rules from the selected stack module (`templates/stacks/<stack>.md.tmpl`); see `templates/stacks/README.md`.
- Delete each file's leading "delete when rendered" comment. After rendering, search for `{{`, `<!-- IF` and `ENDIF`; expect no hits.

## Delegation

If the user delegates (the project has `.claude/rules/claude.md`, or the user says so; skip with `--no-delegation`): do detection, planning, review and every approval step yourself. Hand well-scoped, mechanical work to subagents in parallel: rendering independent template groups, moving or merging a set of old docs into their new homes, distilling long notes into LESSONS and ADRs, checking a batch of links or commands. Give each subagent a disjoint set of files, tell it not to touch git, and review its output before it lands. Never put delegation instructions in `AGENTS.md` (other agents read it and must not chain-delegate).

## Modes

Read the playbook fully before starting.

- `init` -> `playbooks/init.md`
- `adopt` -> `playbooks/adopt.md`
- `audit` -> `playbooks/audit.md`
- `sync` -> `playbooks/sync.md`

`--dry-run` applies to every mode: produce the plan or report and stop.

## Finish (every mode)

1. Show the tree of created, changed and removed files, the assumptions made, and every unresolved TODO.
2. Remind the user: every PR updates `docs/STATUS.md`; finished tracks are archived; lessons and decisions go to their files.
3. Do not commit unless asked. If committing, use a branch and explicit paths.
