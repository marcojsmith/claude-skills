---
name: full-send
description: Take a requirement and implement it end to end, without stopping for check-ins, until it can be tested on the local dev server. Use when the user says "full send", "/full-send <requirement>", or "just build it all the way".
argument-hint: <requirement>
---

# Full send

Take the requirement in `$ARGUMENTS` from idea to a working, testable change on the local dev server. Do not stop for approval between steps. Stop only when blocked on a decision that is genuinely the user's (see "When to stop"). Do not commit, push or open a PR unless the project's rules or the user say so.

## Project rules come first

Read the project's `CLAUDE.md` / `AGENTS.md` (and any `.claude/rules/`, status or plan docs they point to) before anything else. They override this skill. In particular:

- If they define an orchestration split (e.g. a coordinator that must not edit code, an implementer agent or CLI, investigator/reviewer subagents), follow it: delegate code changes the way they say.
- If they define check commands (lint, typecheck, tests, build), use those.
- If they define how to start the dev server or what URL to report, use that.

With no such rules, do the work directly.

## Steps

1. **Orient.** Read the project docs above. Look at git status, the current branch and open work that might overlap.
2. **Investigate.** Find every file the change touches, the existing helpers to reuse, and any spec or conventions that apply. Use subagents for broad searches.
3. **Plan.** Settle files, data model, interfaces, edge cases and tests. Pick sensible defaults for anything ambiguous and note them as assumptions; do not ask. If the project keeps a status or plan doc, record the plan there.
4. **Design review (conditional).** For auth, security, schema or cross-cutting changes, or an unclear approach, get a second opinion (a reviewer/architect subagent if available) before building. Skip for small, obvious changes.
5. **Implement.** Work in small slices, tests first where the project expects it. After each slice, read the actual diff and confirm it matches scope.
6. **Verify.** Run the project's full check (lint, typecheck, tests, build). Fix failures at the cause. Never lower thresholds, skip tests or add lint disables to get green.
7. **Review.** For risky changes (auth, data access, mutations), review the diff against the project's checklist. For UI changes, view the rendered result at mobile and desktop widths with real data.
8. **Run locally.** Make sure the dev server is running (start it the project's way if not). Open the affected page and confirm it loads with no console errors. If the page needs a real record ID, look one up; never use a placeholder.

## When to stop

Stop and ask only if:

- The requirement has two materially different interpretations and a wrong guess would waste a large slice of work.
- It needs a secret, credential or external access you cannot obtain.
- It requires a destructive or outward-facing action not covered by the requirement (data deletion, production deploys, force-pushes).
- The same slice has failed twice and a changed approach did not fix it.

Everything else: decide, note the assumption, keep going.

## Final report

Short. Cover: what was built, assumptions made, check results (state failures plainly), and open follow-ups. End with the real, clickable local URL of the page to test, with the specific path, following the project's URL conventions.
