# Playbook: adopt (existing project, migrate its docs)

Goal: move a repo with its own notes, checklists, plans and rules onto the standard layout without losing information. This is the migration that turned a sprawl of root notes, checklists and a heavy `conductor/` into one home per kind of information. Follow the guardrails in `SKILL.md`.

Never delete before the content has a new home. Nothing is applied without an approved plan.

## 1. Inventory

List every markdown file (exclude `node_modules`, build output, changelogs of dependencies). For each record: path, line count, last commit date (`git log -1 --format=%cs -- <path>`), whether tracked, and what links to it. Also list `.claude/`, `.gemini/`, `.github/` docs and rule files, and check for duplicated copies (identical rule files in two places).

## 2. Classify

Assign every file one kind (a file can be split across kinds):

| Kind                | Typical current files                                       | New home                                               |
| ------------------- | ----------------------------------------------------------- | ------------------------------------------------------ |
| State               | status blurbs, "current focus", todo lists                  | `docs/STATUS.md`                                       |
| History             | build logs, checklists of done items, release notes         | `docs/CHANGELOG.md`                                    |
| Lessons             | scratchpads, "gotchas", post-mortems                        | `docs/LESSONS.md`                                      |
| Decisions           | "we chose X because"                                        | `docs/decisions/NNNN-*.md`                             |
| Reference           | stack docs, architecture notes, schema docs, data flows     | `docs/architecture/` (`overview.md` + topic folders)   |
| Product             | brief, vision, roadmap, product guidelines                  | `docs/product/`                                        |
| Rules               | contributing guides, agent rules, style guides, workflow    | `AGENTS.md` (short) and stack rules; link, do not copy |
| Plan (in flight)    | design docs, per-feature plans                              | `conductor/tracks/<id>/{spec,plan}.md`                 |
| Plan (finished)     | old plans and specs                                         | `conductor/archive/<id>/`                              |
| Backlog             | issue checklists, TODO files                                | the issue tracker; delete the file                     |
| Scratch/prompts     | task files, one-off prompts                                 | gitignored `conductor/opencode_tasks/`, or delete      |
| Frozen original     | original spec, historical logs with partial value           | `docs/archive/` with a dated banner                    |

Rules of thumb:

- One fact, one home: where the same stack, structure or version is stated in several files, keep the most detailed copy in `docs/architecture/overview.md` and link from the rest.
- Rule files that are byte-for-byte copies (for example a stack rules file kept for two tools) collapse to one.
- Never keep a checklist that duplicates the issue tracker.
- Old files that describe a superseded approach (for example a replaced auth provider) become archived originals with a banner, and the live docs state the current truth.

## 3. Plan and confirm

Produce a table: source file -> action (`merge into X`, `split: A to X, B to Y`, `git mv to archive`, `delete: content duplicated in Z`, `keep`) -> destination -> reason. Include, for each deletion, the evidence that nothing unique is lost. List the new files init would create (`playbooks/init.md` section 4) that do not yet exist.

Show the plan and get approval. With `--dry-run`, stop here. Approve deletions separately from moves and merges.

## 4. Execute in stages

Branch first: `git fetch && git checkout -b docs/restructure-docs origin/<default>`. One stage at a time; verify after each.

1. **Rules and duplicates.** Slim `AGENTS.md` to rules and commands using `templates/core/AGENTS.md.tmpl` as the target shape (keep project-specific rules that the template lacks, drop restatements of formatter/linter rules). Remove duplicate rule copies. Point tool-specific files (for example `.gemini/GEMINI.md`) at `AGENTS.md`.
2. **Reference.** Create `docs/architecture/overview.md` (the only stack and repo-map copy, verified against the manifest and directory listing). Move existing topic docs under `docs/architecture/` with `git mv` and fix links.
3. **History, lessons, decisions, product.** These are read-heavy and independent: delegate them in parallel, one subagent per output file, each told which sources to read, to drop status blurbs, to keep only durable content, and to report what it dropped. Review every report before accepting the output. CHANGELOG entries must come from verifiable sources (git history, PR titles), stated honestly when only titles were available.
4. **Conductor.** Keep only `README.md`, `tracks/`, `archive/`, `opencode_tasks/`. Move finished plans to `archive/`; give live plans `spec.md` and `plan.md`. Drop per-track index/metadata files and any registry file (the folder listing plus STATUS is the registry). Move originals with partial value to `docs/archive/`.
5. **STATUS.** Create it last, from what is now known: in-progress work (open branches and PRs), the prioritised next items, the last ~10 done items, ops commands, and every open question the migration surfaced.
6. **Housekeeping.** Add the docs checklist to the PR template, append the `.gitignore` snippet, untrack `conductor/opencode_tasks/` (`git rm -r --cached`), and update `README.md` to link instead of repeat.
7. **Guards.** Do not install them in the docs-migration PR. Run the audit's G checks, report what is missing and how much existing code each guard would flag, and propose the rollout in "Existing repos" of `templates/guards/README.md` as separate PRs (cleanup first, then wire each guard once it is green). Record the plan in STATUS "Next".

## 5. Verify

- Run `playbooks/audit.md` (all checks). The result should have no `high` findings.
- Search for references to every deleted or moved path (`Grep`), including code, CI and rule files, and fix them.
- Confirm each deleted file's content is present in git history or `docs/archive/`.
- Run the project's lint/test/build if hooks require them (the commit hook usually does).

## 6. Finish

Follow "Finish" in `SKILL.md`. Open one PR that contains the whole migration; if it builds on an unmerged PR, say the base is stacked. List in the PR body what was archived, deleted and dropped, and any open questions that were written to STATUS but not resolved.
