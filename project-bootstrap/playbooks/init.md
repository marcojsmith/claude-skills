# Playbook: init (new project)

Goal: a new repo gets the whole doc system, with the best-practice rules already in `AGENTS.md`, verified against the repo's real commands. Follow the guardrails in `SKILL.md`.

## 1. Detect (before asking anything)

Read the repo. Record each fact and where it came from.

| Fact                                      | Source                                                                                                                                |
| ----------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------- |
| Project name, purpose                     | `package.json` (`name`, `description`), README                                                                                        |
| Package manager and runner (`{{RUN}}`)    | lockfile: `bun.lock*` -> bun, `pnpm-lock.yaml` -> pnpm, `yarn.lock` -> yarn, `package-lock.json` -> npm; `packageManager` field       |
| Scripts for dev/lint/typecheck/test/build/format/coverage | `package.json` `scripts`; fallbacks in the stack module (`## Expected scripts`)                                   |
| Test runner, coverage thresholds          | `vitest.config.*` / `jest.config.*`                                                                                                   |
| Stack (`react-vite`, `nextjs`)            | `templates/stacks/*` `## Detect`; if more than one or none match, ask                                                                 |
| Default branch, remote URL                | `git symbolic-ref refs/remotes/origin/HEAD`, `git remote get-url origin`                                                              |
| CI, formatter, hooks                      | `.github/workflows`, `.prettierrc*`, `.husky`, `lint-staged`, `core.hooksPath`                                                        |
| Guards already present                    | ESLint `max-lines`, `scripts/check-slop.*`, knip, `scripts/security-scan.*`, `check` script; source roots and vendored/generated dirs |
| Existing docs                             | any `*.md` outside `node_modules`; if substantial, stop and recommend `adopt`                                                         |
| Repo map                                  | list real top-level and `src` directories; never invent                                                                               |
| User shell                                | tool shell (Git Bash / PowerShell); needed for the memory file                                                                        |

## 2. Ask (one batched question, only for what is missing)

- Purpose in one paragraph, if the README lacks it.
- Stack, if detection was ambiguous.
- Git flow: PRs to the default branch? (assume yes)
- Does the project have a UI? (`ui` block) A versioned release process? (`versioning`) Deploy target? (`deploy`) CodeRabbit in use? (`coderabbit`)
- Delegation to opencode/subagents? (`delegation`; default yes if `.claude/rules/claude.md` exists)
- Coverage threshold to enforce (`{{COVERAGE_THRESHOLD}}`); default: use the config's value, else ask.

With `--dry-run`, stop here and print the plan (section 3) instead of writing.

## 3. Plan and confirm

Show the user the file tree that will be created, the stack module used, the IF blocks kept, and every placeholder value with its source. Wait for a yes.

## 4. Create files

Branch first: `git fetch && git checkout -b docs/bootstrap-agent-docs origin/<default>`.

Render each template (see "Rendering templates" in `SKILL.md`). Independent groups can be rendered in parallel by subagents when delegation is on.

| Template                                    | Rendered path                                  | Notes                                                                           |
| ------------------------------------------- | ---------------------------------------------- | ------------------------------------------------------------------------------- |
| `core/AGENTS.md.tmpl`                       | `AGENTS.md`                                    | Insert the stack module at `{{STACK_RULES}}`; verify every command row         |
| `core/claude-rules.md.tmpl`                 | `.claude/rules/claude.md`                      | Only with the `delegation` block; otherwise create `CLAUDE.md` containing `@AGENTS.md` |
| `core/pull_request_template.md.tmpl`        | `.github/pull_request_template.md`             | Merge, do not overwrite, if one exists                                          |
| `core/gitignore.snippet.tmpl`               | appended to `.gitignore`                       | Append only lines that are not already present                                  |
| `docs/STATUS.md.tmpl`                       | `docs/STATUS.md`                               | Seed _Next_ from the user's goals and open issues, never invented               |
| `docs/CHANGELOG.md.tmpl`                    | `docs/CHANGELOG.md`                            | Backfill from `git log` merges if history exists                                |
| `docs/LESSONS.md.tmpl`                      | `docs/LESSONS.md`                              | Seed with the stack module's `## Common gotchas`                                |
| `docs/decisions/*.tmpl`                     | `docs/decisions/README.md`, `0000-template.md` |                                                                                 |
| `docs/architecture/overview.md.tmpl`        | `docs/architecture/overview.md`                | Stack table and repo map from detection; versions from the manifest             |
| `docs/product/*.tmpl`                       | `docs/product/vision.md`, `roadmap.md`         | Purpose and goals from the user; TODO for the rest                              |
| `conductor/README.md.tmpl`                  | `conductor/README.md`                          | Also create empty `conductor/tracks/.gitkeep` and `conductor/archive/.gitkeep`  |
| `conductor/spec.md.tmpl`, `plan.md.tmpl`    | (kept in the README as copy-paste templates)   | Not rendered until a track starts                                               |
| `memory/*.tmpl`                             | user memory dir (see section 5)                | Outside the repo                                                                |

Then install the slop and security guards (`templates/guards/README.md`): render `check-slop.ts` and `security-scan.sh` into `scripts/`, write `scripts/slop-baseline.json` as `{}`, add the `max-lines` rule (comments counted), knip and its config, the `check:slop` / `knip` / `scan` / `check` scripts, and run `check` and `scan` from the existing hook mechanism (or CI). Run each guard once; a new repo should be green. Fill `{{CMD_SLOP}}`, `{{CMD_KNIP}}`, `{{CMD_SCAN}}`, `{{CMD_CHECK}}`, `{{MAX_LINES}}`, `{{MAX_LINES_TEST}}` from what was wired. If the user declines a guard, drop its row from the command table and its mention from the "Slop" section rather than documenting a guard that does not run.

**Worker setup (T3 Code).** If the project is a T3 project, give it a `Worktree setup` script with `runOnWorktreeCreate: true` (`t3_project_update`), so every worker worktree has its env file and dependencies before the agent starts. Use one cross-shell `bun -e` command that copies `.env.local` from the main checkout when the worktree has none, then runs the package manager's frozen install, for example:
`bun -e "const fs=require('fs');const src='<main checkout>/.env.local';if(fs.existsSync(src)&&!fs.existsSync('.env.local'))fs.copyFileSync(src,'.env.local');const r=Bun.spawnSync(['bun','install','--frozen-lockfile'],{stdio:['inherit','inherit','inherit']});process.exit(r.exitCode)"`
Without it, every worker reinstalls dependencies and rediscovers missing env vars (Dec 2026: three projects, repeated in most workers).

Also ensure `README.md` exists (create a short one, or leave the existing one), and that it links to `AGENTS.md`, `docs/STATUS.md` and `docs/architecture/overview.md` instead of repeating stack and structure.

## 5. Memory (outside the repo)

Dir: `C:\Users\<user>\.claude\projects\<project-path-with-separators-as-dashes>\memory\` (for example `C--Users-marco-Projects-foo`). It already exists; write directly. If files exist, update them instead of duplicating.

- `project_status_doc.md` from `memory/project_status_doc.md.tmpl`.
- `user_environment.md` only if the user's shell differs from the tool shell.
- `MEMORY.md` index: add one line per memory, no frontmatter.

## 6. Verify

- Every command in `AGENTS.md` exists (script or binary). Fix or remove the ones that do not.
- No `{{...}}` or unrendered `IF` markers remain: search for `{{` and `<!-- IF`/`ENDIF`.
- Every relative link resolves (see `playbooks/audit.md`, checks S3).
- Run the formatter over the new markdown.
- `check` and `scan` pass, and a deliberately bad comment (`// used to do X`) makes `check:slop` fail (then remove it).
- `AGENTS.md` is at most ~200 lines.

Then follow "Finish" in `SKILL.md`. Recommend the user runs `audit` once after their first few PRs to confirm STATUS is being maintained, and then periodically (for example monthly) so the G checks catch slop the guards miss.
