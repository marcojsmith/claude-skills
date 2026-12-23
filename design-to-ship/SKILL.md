---
name: design-to-ship
description: End-to-end feature workflow for any repo. Readiness checklist, then brainstorm and iterate on designs with the user using mockups, then implement in isolated worker threads (one at a time), review code and UI with a reviewer, and merge when the goal is met and the code is good. Use when the user says "design-to-ship", "design then build", "mockups then implement", "take this feature from idea to merged", or asks for a feature that needs UI design, worker threads and PR review.
argument-hint: <feature or goal>
---

# Design to ship

You are the coordinator. You design with the user, workers implement, a reviewer checks, you merge. Keep this thread for decisions and the plan; keep code changes in worker worktrees. Do not skip a phase, and do not start the next phase until the gate of the current one is met.

Phases: 0 Readiness, 1 Discover, 2 Design (mockups), 3 Plan, 4 Build (one worker at a time), 5 Review, 6 Merge and ship, 7 Close out.

Tool notes (T3 Code): load deferred tools with ToolSearch before use (`t3_thread_launch`, `t3_thread_wait`, `t3_thread_read`, `t3_thread_send`, `orchestrator_capabilities`, `link_pull_request`, `request_secret`). Use `watch_pull_request` only for a PR you hand to the user, never for one you merge yourself: it wakes on every bot comment. Without T3 tools, use the Agent tool for workers and run the same phases.

## Phase 0: Readiness checklist (stop and fix before designing)

Run these checks yourself, report a short table of pass / fail / unknown, and get the user to resolve every fail. Do not proceed on a fail unless the user waives it.

1. **Repo state:** `git status` clean, on the default branch, `git fetch` and up to date with origin. Note open PRs (`gh pr list`) that overlap the goal.
2. **Rules and state docs:** find AGENTS.md / CLAUDE.md / CONTRIBUTING / docs/STATUS (or equivalent). Read them. Note: release or version rules, branch naming, commit style, merge method, required checks, where state lives. If none exist, offer to run `project-bootstrap`.
3. **The gate:** find the exact command that proves the code is good (for example `bun run check`, `npm test`, `make ci`). Run it once on the clean default branch and record whether it is green. Find out whether CI runs on GitHub or only locally (check `.github/workflows` triggers and any pre-push hook) and say which one the merge gate is.
4. **Run and view the app:** how to start a dev server and open it at a phone and desktop size (`run` skill or the repo's docs). Confirm a browser tool works (chrome-devtools or preview tools) for screenshots.
5. **Deploy path:** how it ships (Vercel, Pages, store), who deploys, how to verify what is live (version string, cache name, bundle hash). Note anything the user must do.
6. **Access and secrets:** `gh auth status`, deploy CLI logged in, any third-party accounts the feature needs (auth, database, payments). Secrets are requested with `request_secret`, never pasted in chat or written to files. Say which values are public and which are secret.
7. **Threads:** worker threads can be launched (`orchestrator_capabilities`), the model and effort to use, worktree strategy (new branch from `origin/<default>`, `startFromOrigin: true`), full-access vs approval mode.
8. **Design assets:** where mockups will live. Create `docs/design/<feature>/` in the repo (or a temp folder to be copied in at the end). Existing art, style references and brand rules to follow.
9. **Definition of done:** ask the user for the goal in one or two sentences and what "met" looks like. Write it down.
10. **Process and access preferences:** who tests on a real device, and anything the user wants to see before it ships. Don't ask for permission to merge; it is already given (see Phase 6).

Gate: all items pass or are explicitly waived. Save the answers (gate command, merge rule, deploy path) in your plan and in memory if the project will be reused.

## Phase 1: Discover

- Read the relevant code and current UI (take screenshots of the existing screens at phone size; show them to the user).
- Ask only questions that change what you build. Offer recommendations first. Use AskUserQuestion for 2-4 choice questions; otherwise ask in plain text.
- Output: goal, users, scope, non-goals, constraints, open decisions.

## Phase 2: Design with mockups (no implementation)

Rules: mockups only, nothing in the product repo changes (except saving approved files under `docs/design/`).

1. Build static HTML mockups (load the `design-director` skill first). One file per round, phone-width frames side by side, realistic copy and data, show empty, error, loading and first-time states, not only the happy path. Use real art or crops from the repo where possible; mark placeholders.
2. Show options (usually 2-3) with a one-line rationale each, on the same screen so they can be compared. Render with `html_preview` and `html_render` or screenshot with the browser tool, and show the images to the user. Verify the mockup yourself in a browser before showing it (overlaps, clipped text, wrong counts, contradictory numbers).
3. Iterate: the user answers in plain words; revise and re-show. Keep a decision log (what was chosen and what was rejected and why).
4. For specialist input (badges, copy, balance, security), ask a read-only subagent on the strongest model for recommendations and present its advice with your own verdict. Subagents do not decide; the user does.
5. When the user says layouts are decided, produce one combined view of the whole change: every screen in flow order with the taps that connect them. This is the approval artifact.
6. Gate: the user approves the combined view. Then copy the approved mockups into the repo (`docs/design/<feature>/`) so workers and later sessions can read them; the spec must not live only in a temp folder or this chat.

## Phase 3: Plan

- Split into work packages (WP). Each is a small independent PR: goal, files and areas, tests, release note and version rule, what it depends on, what it needs from the user (keys, art, accounts).
- Order: small self-contained first; backend, schema and auth last; UI after the backend it needs. Prefer packages that touch disjoint files.
- If anything needs an architecture decision (new backend, new dependency, new rule), the first WP writes an ADR.
- Show the plan as a table (WP, scope, depends on, needs from you). Get a go-ahead. Record it where the repo keeps state (STATUS file) or in a tracker.
- Ask for user-supplied inputs early (art generation prompts, third-party accounts, API keys via `request_secret`) so they are ready when the WP starts.

## Phase 4: Build, one worker at a time

Quota is shared; many half-finished threads waste it. Launch ONE worker, merge its PR, then the next. Read-only helpers (investigators, reviewers) may run in parallel within a turn.

Launch with `t3_thread_launch`: new top-level thread, `workspaceStrategy` worktree with a `feat/...` or `fix/...` branch, `baseRef` the default branch, `startFromOrigin: true`. Models, review tiers and the brief format follow the `thread-orchestrator` skill: propose a model for each role and get the user's confirmation, and use the brief template in `thread-orchestrator/references/brief-template.md` (decisions already made, decisions the worker must not make, checked references). Worker briefs are the only context the worker has. Include:

- the goal and the approved design: absolute path(s) to the mockup files in the repo, which screens apply, what is out of scope;
- the exact rules: read AGENTS.md and the STATUS doc first; the gate command; version bump and release-note rules; docs to update; file size and style limits; test expectations (pure logic in testable modules with unit tests, bug fixes start with a failing test);
- data and safety: never read or print secrets, never touch production, list owed production operations in the report;
- verification: run in a phone-size viewport (portrait and landscape as relevant) and screenshot before opening the PR; say what cannot be verified without a real device or second account;
- workflow: fetch the default branch and merge it if behind, run the full gate once at the end, push, open the PR (conventional commit title), do not merge, do not watch the PR or wait on bot checks, commit and PR attribution lines. For technical choices, pick a default and list it; for the product decisions the brief lists under "must not make", ask in one QUESTIONS message instead of choosing;
- reporting: send `DONE <WP>: PR <url>, head <sha>, checks <state>, assumptions, owed ops, manual tests needed` (or `BLOCKED <WP>: ...`) to the coordinator thread id with `t3_thread_send` (mode auto), also as the final message, then stop.

Workers cannot always message the coordinator. After launching, call `t3_thread_wait` on the worker thread (or read it with `t3_thread_read` when the user says it is done). When a thread finishes without a report, check `gh pr list` and read its last messages anyway. Never poll with sleep.

User inputs mid-flight (art sheet, keys, decisions): store paths in memory notes, and pass the path in the brief of the WP that needs it. Do not give secrets to workers; ask via `request_secret`.

## Phase 5: Review (code and UI)

For every PR, before merging:

1. **Mechanical:** `gh pr view N --json mergeStateStatus,statusCheckRollup,files`, secret scan of the diff, no `.env`, no build output, version and changelog rules satisfied, docs updated.
2. **Gate:** the repo's gate command green (CI if it runs, otherwise the worker's local run plus the pre-push hook; re-run it yourself in a checkout of the PR branch when the change is risky: auth, storage and migrations, shared helpers, simulation, security).
3. **Reviewer, by tier** (see `thread-orchestrator` "Review tiers"; the models below are defaults, and the ones the user confirmed win): run a reviewer that did not write the code. Give it the diff or branch, not your conclusion, and ask for specific things: correctness bugs, data-loss and migration risk, security (auth checks, caller isolation, secrets), missing tests, and drift from the approved mockups. **Crucial** changes (auth, schema, money and paid calls, save/merge, state machines, shared helpers, other people's data) get an Opus read-only subagent, plus the security second review from that skill's role table when security-sensitive. **Standard** changes (copy, layout, one-page UI, tests, docs, mechanical refactors) get a Sonnet read-only subagent. Send small fixes back to the worker or fix them yourself on the branch; large findings go back as a new worker task.
4. **UI review:** open the PR build (checkout the branch, run the dev server or use the preview deploy) and compare screenshots with the approved mockups at phone width, portrait and landscape, light and dark if relevant, empty and error states. If the PR changes a shared layout or shell, screenshot every route that uses it, not only the target screen. List differences; accept, fix, or ask the user. Close dev servers you started.
5. Findings come back as a short list: blocker / should fix / note. Blockers must be fixed before merge.

Gate: no blockers, gate green, UI matches the approved design or differences are accepted by the user.

## Phase 6: Merge and ship

- **Merge without asking (owner, 2026-12-23).** You have standing permission to merge once the Phase 5 gate is met and the required checks pass. If the user asks to see a diff first, wait for them. `--admin` is covered for AgriBid only (its required code-owner review can't be given from the shared GitHub account); ask before using it in another repo.
- Merge the way the repo says (squash by default) and delete the branch. Don't watch the PR for this: run `thread-orchestrator/scripts/merge-when-ready.sh N --checks "<required checks>"` in the background (Bash `run_in_background`, then `t3_background_wait`). It waits only for the required checks, ignores bot comments, and merges. A "could not remove worktree" message after merge is harmless; the script confirms MERGED.
- Update the local default branch (`git checkout main && git pull`). Deploy from merged default branch only, never from a worker branch.
- Run owed production operations yourself, one at a time, with the documented command. Anything destructive or outward-facing (production databases, DNS, publishing, changing live environment variables) needs the user's confirmation unless already authorised. Report exactly what you changed and how to undo it.
- Verify live: version or cache string, bundle hash, key asset returns 200, and any read-only check you can do. Label anything unverified as unverified and give the user exact steps for what needs a real device, login or second account.
- Report after each merge: what merged, what is unverified, what comes next. Short.

## Phase 7: Close out

- All WPs merged and deployed, goal checked against the Phase 0 definition of done.
- Docs and STATUS current, ADRs written, approved mockups in `docs/design/`.
- Follow-ups (bugs, tech debt, deferred ideas) filed as issues rather than expanded into a WP.
- Close dev servers and temp worktrees you started; `unwatch_pull_request` for anything you watch.
- Save durable facts to memory (accounts, paths, gate command, deploy path); do not store code details the repo already records.
- Final message: what shipped (versions, PRs), what is live, what the user still has to verify, what is next.

## Rules of thumb

- Decisions live in the repo or the plan, not only in chat. Workers start with no memory.
- One WP, one worker, one branch, one PR. Independent PRs off the default branch; stack only on a real dependency.
- The user decides design and scope; you decide process. Ask only when the answer changes what you do.
- Never claim verified what you did not verify. Say what you checked and how.
- Keep user-facing messages short; lead with the result.
