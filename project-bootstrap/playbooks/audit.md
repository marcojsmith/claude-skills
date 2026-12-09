# Playbook: audit (read-only drift review)

Goal: find where a project has gone out of sync with the doc system, or with its own reality (code, config, branches), and where files are missing, duplicated or stale. **Read-only: change nothing.** Output a findings report that `sync` can act on.

Honour `--scope` (`docs` = S, D, P, H checks on docs; `conductor` = C checks; `memory` = M checks; `all` = everything, including G).

## How to run

1. Detect the stack and load its module from `templates/stacks/` (its `## Files to check in audit` list feeds D-checks).
2. Run the checks below. Independent groups can be given to subagents in parallel when delegation is on (one group each: S+M, D, C, P+H, G); tell them read-only and to return findings in the format below.
3. Do the judgement checks (J) yourself; they need reading.
4. Merge, de-duplicate and rank findings; print the report.

Use Glob, Grep and Read where possible. The commands below are POSIX shell (Git Bash); in PowerShell use the equivalent.

## Finding format

One row per finding:

`ID | severity | where (file:line) | what is wrong (evidence) | proposed fix | fix kind`

- **Severity:** `high` = wrong or misleading (dead link, command that does not exist, rule contradicting config, tracked scratch, secrets); `medium` = drift or missing file; `low` = hygiene.
- **Fix kind:** `safe` (mechanical, no judgement: fix a link, render a missing file from a template, format), `approve` (changes content or removes files), `decision` (the user must choose which side is right).

Group the report by severity, then show counts per group and a "Present and in sync" list so the user sees what passed.

## Checks

### S: Structure

- **S1 Required files.** Expect: `AGENTS.md`; `CLAUDE.md` containing `@AGENTS.md` **or** `.claude/rules/claude.md` importing it; `README.md`; `docs/STATUS.md`, `CHANGELOG.md`, `LESSONS.md`; `docs/decisions/README.md`; `docs/architecture/overview.md`; `docs/product/vision.md`, `roadmap.md`; `conductor/README.md`; `.github/pull_request_template.md`. Missing -> `medium` (`safe` if renderable from `templates/`).
- **S2 AGENTS.md shape.** Line count (`wc -l AGENTS.md`); warn above ~200 (`medium`). Must contain a "where things live" table and the rule "update `docs/STATUS.md` in the same PR". Must not contain delegation instructions (those belong only in `.claude/rules/claude.md`). Must not restate linter/formatter rules or copy the stack/structure tables that `overview.md` owns.
- **S3 Dead links.** For every markdown file outside archives and `node_modules`, extract relative link targets `](path)` and verify they exist. Dead -> `high`.
- **S4 Import chain.** The Claude entry file imports `@AGENTS.md`; other tool entry files (for example `.gemini/GEMINI.md`) point to `AGENTS.md` instead of holding their own rules. Duplicate rule files -> see P2.
- **S5 PR template.** Exists and contains the docs checklist (STATUS, LESSONS, ADR, CHANGELOG; version bump if the project versions). Missing items -> `medium`.
- **S6 .gitignore.** Contains `conductor/opencode_tasks/` (if delegating) and local-settings/env entries; tracked files under ignored paths (`git ls-files conductor/opencode_tasks`) -> `high`.
- **S7 Stack module fit.** The project's actual stack still matches the module used at init (for example a `next` dependency appeared). Mismatch -> `low`.

### D: Drift (docs vs reality)

Reality wins for facts (commands, versions, directories); rules are decisions and are never silently rewritten.

- **D1 Commands.** Extract every command in `AGENTS.md` (tables and code spans, also `STATUS.md` Operations and `README.md`). Verify each `run <script>` exists in `package.json` `scripts` and each binary/`bunx <pkg>` is a dependency or installed. Also list real scripts that no doc mentions. Missing -> `high`; undocumented -> `low`.
- **D2 Thresholds and gates.** Coverage numbers and other gates stated in docs vs the real config (`vitest.config`, `jest.config`, hooks, CI). Compare the hook to what `AGENTS.md` says must pass before commit (`.husky/*`, `lint-staged`, `.github/workflows`). Mismatch -> `high` (`decision` if the rule is intentionally stricter than the enforcement).
- **D3 Stack and versions.** Versions and technologies in `overview.md`, `README.md` and badges vs the manifest (`package.json` dependencies, `packageManager`, `engines`, lockfile). Stale -> `medium`. Technologies documented but not installed, or installed but undocumented -> `medium`.
- **D4 Repo map.** Directories in the `overview.md` tree vs the real listing (`ls`, Glob). Missing or extra -> `medium`.
- **D5 Referenced paths.** Backticked file paths in docs that do not exist (config files, scripts, folders). -> `medium`.
- **D6 STATUS freshness.** `Last updated` date vs the last commit touching non-doc files (`git log -1 --format=%cs`); more than ~2 weeks behind an active repo -> `medium`. "In progress" items vs reality: open PRs (`gh pr list`), remote branches (`git branch -r --no-merged origin/<default>`), and merged PRs (`gh pr list --state merged --limit 30`). Items whose PR is merged but still in progress, and open PRs missing from STATUS -> `medium`. More than ~10 Done items -> `low` (move older ones to CHANGELOG).
- **D7 CHANGELOG coverage.** Latest merged PRs (from `gh pr list --state merged`) missing from `CHANGELOG.md` -> `low`.
- **D8 Stack-module files.** For each file in the module's `## Files to check in audit`, check that the doc claims about it still hold (tsconfig strictness, eslint config, next.config options, vitest thresholds, and so on).

### C: Conductor (only if `conductor/` exists)

- **C1 Track shape.** Every folder in `conductor/tracks/` and `conductor/archive/` follows `<name>_<YYYYMMDD>` and has `plan.md` (active ones also `spec.md`). Missing -> `medium`; archived folders without `spec.md` are `low` (historic).
- **C2 Finished but not archived.** Active track where every task is `[x]` (`Grep -c "\[ \]"` and `"\[~\]"` are 0) -> `medium`, fix `approve` (move to `archive/`, update STATUS and CHANGELOG).
- **C3 Archived but unfinished.** Archived plan with `[ ]` or `[~]` tasks -> `low` (decision: reopen or accept).
- **C4 Stale active tracks.** Active track with no commit in ~30 days (`git log -1 --format=%cs -- <dir>`) -> `medium`.
- **C5 STATUS linkage.** Every active track is linked from STATUS "In progress" or "Next"; every track link in STATUS exists. -> `medium`.
- **C6 Leftovers.** Registry/index/metadata files from older layouts (`tracks.md`, `index.md`, `metadata.json`, `setup_state.json`, `code_styleguides/`, product/tech-stack/workflow files that duplicate `docs/`) -> `medium`, fix `approve`.
- **C7 Scratch committed.** `conductor/opencode_tasks/` tracked -> `high` (fix: `git rm -r --cached`, ensure gitignored). Task files older than ~30 days on disk -> `low`.

### P: Duplication

- **P1 Repeated facts.** Search for the stack names, framework versions, directory trees, command tables and coverage numbers across `README.md`, `AGENTS.md` and `docs/`. The same fact stated in more than one place (other than a link) -> `medium`; keep the copy in its home (`overview.md` for stack and map, `AGENTS.md` for commands and rules).
- **P2 Duplicate files.** Identical or near-identical files (`git hash-object`, then compare line counts and diffs) such as rule files kept for two tools -> `medium`.
- **P3 Backlog files.** Checklists or TODO files that duplicate the issue tracker; task lists duplicated between STATUS and a `plan.md` -> `medium`.

### H: Hygiene

- **H1 Stray files.** Untracked or oddly named files at the root or in `docs/`/`conductor/` (`git status --short`, listings) -> `low`.
- **H2 Merged branches.** Remote branches already merged into the default branch (`git branch -r --merged origin/<default>`) -> `low`.
- **H3 Open questions.** Entries in STATUS "Open questions" that have not moved for a long time, or answered ones still listed -> `low`.
- **H4 LESSONS format.** Entries missing a date or the `what -> do instead` shape -> `low`.
- **H5 ADRs.** Numbering gaps or duplicates, ADRs longer than ~25 lines, superseded ADRs not marked -> `low`.
- **H6 Frozen docs.** Archived originals without a dated banner explaining that they are historical -> `low`.
- **H7 Oversized docs.** Any doc over ~600 lines that is not reference material -> `low`.

### G: Slop guards and sweep

Guards are described in `templates/guards/README.md`. Running a guard is read-only; do not pass `--update`.

- **G1 Guards present.** `max-lines` in the ESLint config, `scripts/check-slop.ts` + `scripts/slop-baseline.json`, knip (dependency + config), `scripts/security-scan.sh`. Missing -> `medium`, fix `approve` (see "Existing repos" in the guards README).
- **G2 Guards wired.** Each guard runs in the `check` script and in the pre-push hook or CI, and `AGENTS.md` names them. Present but not run anywhere -> `high` (a guard nobody runs is a false promise).
- **G2b Check runs once and merges are gated on named checks.** `AGENTS.md` names the required PR checks and merge method; a pre-push hook that repeats the full check caches passing trees; the T3 project (if any) has a `Worktree setup` script on worktree create. Missing -> `medium`, fix `approve`.
- **G3 Guards loosened.** `max-lines` has `skipComments: true`, raised limits, or exemptions beyond generated/vendored files; the slop baseline grew (`git log -p -- scripts/slop-baseline.json`: any commit adding entries or raising numbers after adoption); `RULES` entries removed; knip `ignore` lists that hide real code. -> `high`, fix `decision`.
- **G4 Guards green.** Run `check:slop`, knip and lint on the default branch. Failures -> `high`.
- **G5 Coverage-ignore markers.** `Grep` for `v8 ignore`, `istanbul ignore`, `c8 ignore`. Markers with no `-- reason` -> `low`; markers whose reason is generic, or that cover more than the one unreachable line -> `medium` (list them; confirming reachability is a follow-up, not part of the audit).
- **G6 Slop sweep** (what the guards cannot catch; report counts and the worst offenders, not every hit):
  - Files over the `max-lines` limit when comments count, if the limit skips comments.
  - Comment density per source root (comment lines / code lines) and the ten densest files.
  - Duplicated blocks: `npx jscpd --min-lines 12 --reporters console <roots>`; pairs that are the same logic -> `medium`.
  - Re-export-only files (every statement is `export ... from`), pass-through wrappers, one-use helpers.
  - Catches that swallow errors (`catch` blocks that neither rethrow, return an error, nor surface it).
  - Doc comments that restate the signature; commented-out code.

  Rank G6 findings into work packages and **offer to file them as one tracking issue** (sections with file lists and checkboxes), so the cleanup runs as small PRs rather than one large one. Do not file it without a yes.

### M: Memory

- **M1 Memory dir.** `MEMORY.md` exists; every index line points to a real file; every memory file has valid frontmatter (`name`, `description`, `metadata.type`) and appears in the index; `project_status_doc.md` exists. -> `medium`.
- **M2 Stale memories.** Memories that name files, functions or flags that no longer exist (verify each) -> `medium`, fix `approve`.

### J: Judgement (read, do not script)

- Rules that contradict the code, config or hooks (for example a rule says "never X" and the codebase does X everywhere).
- Rules with no enforcement that are clearly ignored; rules the user overrode in practice.
- Rules that invite slop (for example "document every export", "comment complex logic" without "why, not what").
- README versus `AGENTS.md` giving different guidance for the same task.
- Stale prose describing replaced tools or processes (auth provider, hosting, test runner).
- Content in `AGENTS.md` that should be a LESSON or an ADR, and lessons that are really rules.
- Roadmap or STATUS items that shipped (visible in the code or changelog) but are still listed as pending.

Report each J finding with the exact quotes and files that conflict and a recommended side; fix kind is `decision`.

## Output

1. Summary line: counts of `high`, `medium`, `low`; number of checks passed.
2. Findings table grouped by severity (format above).
3. "Present and in sync" list.
4. Suggested order to run `sync`: safe fixes first, then approved fixes, then decisions.
5. Offer: run `sync`, or save the report (only write `docs/audit-<date>.md` if the user asks).

Do not fix anything in this mode, even the `safe` items.
