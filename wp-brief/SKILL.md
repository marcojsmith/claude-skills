---
name: wp-brief
description: Turn an issue, idea or review finding into a complete, checked work-package brief that a Haiku worker can implement without guessing. A Haiku agent investigates the code; the coordinator settles decisions, fills the thread-orchestrator brief template, and verifies every reference. Use when the user or a coordinator says "write a brief", "brief this WP", "wp-brief #123", "prepare this for a worker", or before launching any worker thread.
argument-hint: <issue number, URL, or description>
---

# WP brief

A Haiku worker only knows what its brief says. In Dec 2026 most worker rework came from the brief, not the model: a product decision the worker had to make by itself (quiet hours), a cited design-system item that didn't exist, and a parser built before anyone looked at real data (Maconomy P1b and P1c). This skill produces a brief with none of those gaps.

Output: the filled brief from `~/.claude/skills/thread-orchestrator/references/brief-template.md`, saved to the scratchpad as `brief-<wp>.md`, ready to pass to `t3_thread_launch`. This skill writes the brief; it does not launch the worker.

## 1. Understand the ask (you)

- Read the issue (`gh issue view N --comments`) or the description, and the project's `AGENTS.md`, `docs/STATUS.md`, and the LESSONS entries for the area.
- Write the goal in one line and the definition of done as observable behaviour.
- Tag the tier: **crucial** (auth or client scope, schema, money and paid AI calls, save/merge, state machines, validators and mutations, shared helpers, other people's data) or **standard**. Crucial if in doubt.
- If the WP needs more than ~8 steps or touches more than one feature area, split it and brief each part separately.

## 2. Investigate (one Haiku agent)

Start one `Explore` agent (`model:"haiku"`, `run_in_background:false`) with the goal and these questions. Ask for `file:line` answers and short snippets only, no file dumps:
1. Which files and functions change? Current code of each (the exact lines).
2. Existing helpers, validators, components, indexes, formatters and tokens to reuse (name and path).
3. Who calls the code being changed, and how?
4. Which tests cover it now, and where do new tests go? The exact test command.
5. Anything in the area that looks like a trap: duplicated logic, a shared layout used by other routes, generated files, env vars the build needs.
6. For data-shaping WPs: where a real sample of the input can be found (a fixture, a saved export, a prod pull script).

Spot-check two of its answers yourself (open the file at the cited line).

## 3. Settle decisions (you, then the owner)

List every choice the worker could face. Sort each one:
- **Technical, with an obvious default:** decide it yourself and put it under "Decisions already made".
- **Already decided elsewhere** (ADR, locked mockup, earlier owner message): cite it under "Decisions already made".
- **Product or UX choices** (what a user sees, pays or is told, timing, notifications, data retention): if unanswered, ask the owner now in ONE message with your recommendation first. If the owner isn't available, put it under "Decisions you must NOT make" so the worker asks rather than guesses.

Always settle these three explicitly; in the week of 21 Dec 2026 each caused rework when the brief left them open:
- **Backend status:** for every backend function, env var, index or migration the WP relies on, say whether it already exists on `origin/main`, is deployed to the dev and prod backends, or must be added by this WP. Name the env vars and where they are set (not their values).
- **Autosave and save semantics:** for any form or editor, say when data is saved (on change, debounced, on blur, on explicit save), what happens on navigation away, on validation errors and on a concurrent edit.
- **Copy:** give the exact user-facing text (labels, empty states, errors, toasts), or list it under "must NOT make".

Read the project's `docs/standing-decisions.md` and cite the rules that apply.

## 4. Write the brief

Fill every section of the template. Steps are numbered, one change each, with exact file paths, function names and signatures, validators, copy text and tokens. Paste the current code the worker would otherwise search for. Include real sample data for any parser or report. Paste the project's standing checklist for the area (recurring bug classes from AGENTS.md or LESSONS).

## 5. Verify the brief (you, before handing it over)

Run these checks and fix the brief until all pass:
- [ ] `git fetch origin main` first, so every check below runs against the current main, not a stale local ref.
- [ ] Every path in the brief exists on `origin/main`: `git cat-file -e origin/main:<path>` for each.
- [ ] Backend status, save semantics and copy are filled in (or listed under "must NOT make").
- [ ] Every cited doc item, ADR, section, issue and mockup exists and says what the brief claims (open each one; numbered items: count them).
- [ ] Every function, component and helper named for reuse exists: `git grep -n "<name>" origin/main`.
- [ ] Every product choice is in "already made" or "must NOT make".
- [ ] The test command runs (`<cmd> --help` or a dry run if cheap).
- [ ] Tier set; review agent named to match the models the owner confirmed for the phase (default: Sonnet for standard and most crucial work; Opus only for bidding and sale timing, money, auth, and schema or data migrations).
- [ ] Heavy local jobs (load tests, audits, e2e suites) wrapped in the machine lock (`thread-orchestrator/scripts/machine-lock.sh`).
- [ ] Coordinator thread id and the DONE format are filled in.

Report to the caller: the brief path, the tier, the decisions you made, and any owner questions still open.
