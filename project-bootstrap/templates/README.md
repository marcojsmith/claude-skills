# Templates

Every `*.tmpl` file here is rendered by `init` (and by `sync`/`adopt` when a file is missing). The rendered file drops the `.tmpl` suffix. Each template starts with an HTML comment listing its placeholders, marked "delete when rendered" (in the memory templates it sits after the frontmatter). Remove it when rendering.

## Layout

| Folder        | Contents                                                                                                                       |
| ------------- | ------------------------------------------------------------------------------------------------------------------------------ |
| `core/`       | `AGENTS.md`, Claude-only `claude-rules.md`, PR template, `.gitignore` snippet                                                  |
| `docs/`       | `STATUS`, `CHANGELOG`, `LESSONS`, `decisions/` (README + ADR template), `architecture/overview`, `product/vision` + `roadmap` |
| `conductor/`  | `README` (layout, lifecycle) and the per-track `spec.md` / `plan.md` templates (copied into each new track)                   |
| `memory/`     | Project memory files and the `MEMORY.md` index                                                                                 |
| `stacks/`     | Stack modules merged at `{{STACK_RULES}}`; see `stacks/README.md`                                                              |
| `guards/`     | Slop and security guards (`check-slop.ts`, `security-scan.sh`) and how to wire them; see `guards/README.md`                    |

## Placeholders

Values come from repo detection (`playbooks/init.md` section 1) or the user. Never invent a value; use `<!-- TODO: ... -->` when unknown.

| Placeholder                                                                                                      | Meaning                                                                                                            |
| ---------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------ |
| `{{PROJECT_NAME}}`, `{{PURPOSE}}`                                                                                | Name; one-line purpose (a phrase that follows "assisting in building X -")                                         |
| `{{PKG_MANAGER}}`                                                                                                | `bun`, `npm`, `pnpm`, `yarn`                                                                                       |
| `{{RUN}}`                                                                                                        | Script runner prefix: `bun run`, `npm run`, `pnpm`, `yarn`                                                         |
| `{{EXEC}}`                                                                                                       | One-off package executor: `bunx`, `npx`, `pnpm dlx`, `yarn dlx`                                                    |
| `{{CMD_DEV}}` `{{CMD_LINT}}` `{{CMD_TYPECHECK}}` `{{CMD_TEST}}` `{{CMD_TEST_FILE}}` `{{CMD_COVERAGE}}` `{{CMD_BUILD}}` `{{CMD_FORMAT}}` | Full commands taken from the manifest scripts. `{{CMD_TEST_FILE}}` runs one test file. Verify each exists.        |
| `{{CMD_SLOP}}` `{{CMD_KNIP}}` `{{CMD_SCAN}}` `{{CMD_CHECK}}`                                                      | Guard commands and the aggregate `check` script (see `guards/README.md`). Verify each exists after wiring.          |
| `{{MAX_LINES}}`, `{{MAX_LINES_TEST}}`                                                                            | `max-lines` limits read from the ESLint config; defaults 300 and 600 for a new repo                                |
| `{{COVERAGE_THRESHOLD}}`                                                                                         | Number read from the test config (or agreed with the user)                                                         |
| `{{DEFAULT_BRANCH}}`, `{{REPO_URL}}`                                                                             | From git                                                                                                           |
| `{{REQUIRED_CHECKS}}`, `{{MERGE_METHOD}}` | Required status checks from branch protection (`gh api repos/<o>/<r>/branches/<b>/protection`), or, without protection, the CI job or local-check status names; merge method from repo settings or the owner (default `squash`) |
| `{{DATE}}`                                                                                                       | Today, `YYYY-MM-DD`                                                                                                |
| `{{EXTRA_COMMANDS}}`                                                                                             | Extra command-table rows as complete `\| ... \|` lines, or empty (no blank line inside the table)                  |
| `{{STACK_RULES}}`                                                                                                | Rules from the selected stack module                                                                               |
| `{{STACK_TABLE}}`                                                                                                | Stack table **rows only** (the template supplies the header); versions read from the manifest                       |
| `{{REPO_MAP}}`                                                                                                   | Directory tree **without** a code fence (the template supplies it); real directories only                          |
| `{{USER}}`, `{{SHELL}}`, `{{PROJECT_SLUG}}`, `{{MEMORY_DIR}}`                                                    | Memory file values: OS user, the user's shell, path-with-dashes slug, absolute memory directory                    |

## Conditional blocks

```text
<!-- IF:name --> ... <!-- ENDIF:name -->     keep the content when the feature applies
<!-- IF:!name --> ... <!-- ENDIF:!name -->   keep the content when it does NOT apply
```

When a block is dropped, remove the markers with it; when kept, remove only the markers. Names:

| Block         | Keep when                                                                 |
| ------------- | ------------------------------------------------------------------------- |
| `ui`          | The project has a user interface                                          |
| `delegation`  | The user delegates to opencode/subagents (and `--no-delegation` not given) |
| `coderabbit`  | CodeRabbit is used; `!coderabbit` variants renumber the workflow steps    |
| `versioning`  | The project bumps a version per PR                                        |
| `deploy`      | There is a deploy target worth documenting                                |

Blocks must be balanced; after rendering, search for `{{`, `<!-- IF` and `ENDIF` and expect no hits.

## Editing templates

Keep them generic: no project names, no hardcoded thresholds or versions. When a rule in a real project proves useful for every project, move it here; when it is only true for one stack, put it in `stacks/`. Prefer removing text to adding it: shorter rendered files stay accurate.
