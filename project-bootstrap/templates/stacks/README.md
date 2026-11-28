# Stack modules

A stack module is a reusable block of stack-specific guidance. During `init` or `adopt`, the skill detects the project's stack, loads the matching `*.md.tmpl` here, and appends the relevant sections into the generated docs. Modules contain no project-specific facts (no product names, vendors, or versions).

## How a module is used

| Module section           | Lands in                                                                    |
| ------------------------ | --------------------------------------------------------------------------- |
| `## Rules`               | `AGENTS.md`, at the `{{STACK_RULES}}` placeholder                           |
| `## UI rules`            | `AGENTS.md` at `{{STACK_RULES}}`, only if the project has a UI (`IF:ui`)    |
| `## Stack table rows`    | Stack table in `docs/architecture/overview.md`                              |
| `## Expected scripts`    | Resolves `{{CMD_*}}` placeholders (see below); gaps reported in the audit   |
| `## Testing`             | Testing rules in `AGENTS.md` and `docs/`                                    |
| `## Repo map hint`       | Directory map in `docs/architecture/overview.md`                            |
| `## Common gotchas`      | Seeds `docs/LESSONS.md` (only entries verified against the repo)            |
| `## Files to check in audit` | Config-drift checklist used by the audit mode                           |
| `## Detect`              | Used only for stack selection; not copied into output                       |

Any `## Version differences` or top-of-file note is guidance to the skill, not output. Do not copy it verbatim into AGENTS.md.

## Required sections

Every module must have, in this order (headings are matched literally):

1. `## Detect`
2. `## Stack table rows`
3. `## Expected scripts`
4. `## Rules`
5. `## UI rules`, wrapped in `<!-- IF:ui -->` ... `<!-- ENDIF:ui -->`
6. `## Testing`
7. `## Repo map hint`
8. `## Common gotchas` (3-6 well-known, verifiable items)
9. `## Files to check in audit`

Optional: `## Version differences` (before `## Detect`) when rules depend on the installed major version, and a top-of-file blockquote for status notes (e.g. "not yet validated").

There is no YAML frontmatter; metadata is carried by the headings.

## Placeholders

- `{{RUN}}` - package-manager runner (`bun run`, `npm run`, `pnpm`, `yarn`)
- `{{PKG_MANAGER}}` - detected package manager
- `{{CMD_DEV}}`, `{{CMD_BUILD}}`, `{{CMD_LINT}}`, `{{CMD_TYPECHECK}}`, `{{CMD_TEST}}`, `{{CMD_FORMAT}}`, `{{CMD_COVERAGE}}` - resolved from the `## Expected scripts` table against the real `package.json`; if no script matches, use the fallback and record a gap
- `{{STACK_RULES}}` - the insertion point in AGENTS.md (owned by the core template, not by modules)

## Detection signals

Selection is by files and dependencies, evaluated at the package root (per package in monorepos). Read manifests; do not infer from directory names alone.

| Module       | Signals                                                                        |
| ------------ | ------------------------------------------------------------------------------ |
| `react-vite` | `vite.config.*` + `react` and `vite` deps; no `next`                            |
| `nextjs`     | `next` dep + `next.config.*` or `app/` / `pages/`                               |

If multiple modules match (e.g. a monorepo), apply each to its own package. If none match, skip stack rules and note it. If the match is ambiguous, ask the user.

## Grounding rules

- Versions are always read from the manifest or lockfile at run time; never written into a module.
- Verify each gotcha and rule against the repo before emitting it; drop what does not apply.
- Modules that were not derived from a real project must say so in a top-of-file note.
- Keep rules concise and actionable; put rationale in the gotcha, not the rule.
- Keep vendor-specific content (auth, backend, payment providers) out of stack modules; those belong in project docs.

## Adding a new stack

1. Copy `react-vite.md.tmpl` to `<stack>.md.tmpl`.
2. Fill every required section; keep the headings and order.
3. Define detection signals that do not overlap ambiguously with existing modules (state the exclusion, as `react-vite` does for `next`).
4. Base rules and gotchas on a real project where possible; otherwise add the "not yet validated" note.
5. Add the module to the detection table above.
6. Run the skill's init against a sample repo and check that placeholders resolve and all sections land in the right files.

## Current modules

- `react-vite.md.tmpl` - React + Vite + TypeScript SPA (grounded in a real production project, generalised)
- `nextjs.md.tmpl` - Next.js (App Router primary; not yet validated against a real project)
