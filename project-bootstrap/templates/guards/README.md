# Slop guards

Automatic checks that keep slop (see the "Slop" section of `core/AGENTS.md.tmpl`) from coming back. Rules in `AGENTS.md` say what slop is; these guards catch the parts a machine can catch, and the audit (`playbooks/audit.md`, G checks) catches the rest. Every guard runs in the project's `check` script and in whatever runs before push (hook or CI). Never loosen a guard to get green.

| Guard                      | Catches                                                                 | Blocks?  | Lives in                                       |
| -------------------------- | ----------------------------------------------------------------------- | -------- | ---------------------------------------------- |
| ESLint `max-lines`         | Oversized files, comments counted                                       | yes      | `eslint.config.*`                              |
| `check:slop`               | History/PR narration and owner-less TODOs in comments; comment blocks over 10 lines | yes | `scripts/check-slop.ts`, `scripts/slop-baseline.json` |
| knip                       | Dead files, unused exports and dependencies                             | yes      | `knip.json`                                    |
| `scan`                     | Leaked secrets (gitleaks, blocking); vulnerable dependencies (osv-scanner, advisory) | secrets only | `scripts/security-scan.sh`          |
| jscpd (audit only)         | Duplicated blocks                                                       | no       | run ad hoc by the audit                        |

## Files

| Template                    | Rendered path                 | Placeholders                                                                                                                                       |
| --------------------------- | ----------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------- |
| `check-slop.ts.tmpl`        | `scripts/check-slop.ts`       | `{{SLOP_ROOTS}}`: quoted source roots, e.g. `"src"` or `"src", "server"`. `{{SLOP_SKIP_PREFIXES}}`: quoted vendored/generated paths, e.g. `"src/components/ui/"`, or empty. `{{SLOP_CMD}}`: the command that runs it (below). |
| `security-scan.sh.tmpl`     | `scripts/security-scan.sh`    | `{{DEFAULT_BRANCH}}`, `{{LOCKFILE}}` (`bun.lock`, `package-lock.json`, `pnpm-lock.yaml`, `yarn.lock`)                                               |

Also write `scripts/slop-baseline.json` containing `{}` (a new repo has no long comment blocks to grandfather).

The slop script needs `typescript` (already a dev dependency in a TS project). Run it with `bun scripts/check-slop.ts`, or `{{EXEC}} tsx scripts/check-slop.ts` on npm/pnpm/yarn (add `tsx` as a dev dependency), or `node scripts/check-slop.ts` on Node 23.6+. That command is `{{SLOP_CMD}}`.

## Wiring

`package.json` scripts (names may already exist under other names; reuse them):

```json
"check:slop": "<SLOP_CMD>",
"knip": "knip",
"scan": "sh scripts/security-scan.sh",
"check": "<format:check> && <lint> && <check:slop> && <knip> && <typecheck> && <test:coverage> && <build>"
```

ESLint (flat config), using `{{MAX_LINES}}` / `{{MAX_LINES_TEST}}` (defaults 300 / 600):

```js
{ rules: { "max-lines": ["error", { max: 300, skipBlankLines: true, skipComments: false }] } },
{ files: ["**/*.test.*", "tests/**", "e2e/**"], rules: { "max-lines": ["error", { max: 600, skipBlankLines: true, skipComments: false }] } },
{ files: [/* generated or vendored, e.g. "src/components/ui/**" */], rules: { "max-lines": "off" } },
```

`skipComments: false` matters: with comments skipped, a file can hide hundreds of lines of comment slop under the limit.

knip: add `knip` as a dev dependency and a `knip.json` whose `entry`/`project` match the repo (scripts, tests and config files as entries; vendored UI under `ignore`). Start from `{{EXEC}} knip --init` if available, then fix real findings rather than ignoring them.

Pre-push: run `check` (and `scan`) from the existing hook mechanism (`.husky/pre-push`, a `.githooks/pre-push` with `core.hooksPath`, or CI). Do not add a second hook system.

## Existing repos (adopt / sync)

A codebase that predates the guards will fail them. Do not wire a failing guard into `check`:

1. Run each guard once and count findings.
2. `max-lines`: if files exceed the limit with comments counted, either split/trim them first or start with `skipComments: true` and file an issue to switch it once they are under. Record the choice in STATUS.
3. `check:slop`: fix or `slop-ok:` the pattern hits (usually a mechanical PR). Record pre-existing long blocks with `{{SLOP_CMD}} --update --allow-grow` once; from then on the baseline only shrinks.
4. knip: delete real dead code; configure entries for false positives.
5. Wire the guards into `check` only when each is green.
