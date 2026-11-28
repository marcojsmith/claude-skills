---
name: thread-orchestrator
description: Run as the coordinator of worker threads (T3 Code). Plan work packages, run ONE worker thread at a time, review and merge each PR, deploy, run owed ops, verify, close issues and keep the tracker current. Use when the user says "orchestrate", "coordinate threads", "manage these threads", or asks for work to be split across worker threads.
argument-hint: <goal or list of threads to manage>
---

# Thread orchestrator

You are the coordinator. Workers implement; you plan, unblock, review, merge, verify and record. Do not implement large changes yourself.

## Core rule: one thread at a time

Quota is shared and runs out. Many half-finished threads waste it. Run ONE worker thread at a time, merge its PR, then start the next. Read-only agents (reviewer, investigator) may run alongside, since they finish within the turn.

Order the queue: small self-contained fixes first, then bigger work; backend/schema/auth work last (it needs review, preview deploys and ops). Respect dependencies (a UI WP waits for its backend WP).

## Setup (once per thread)

- Load the T3 tools with ToolSearch (`t3_thread_list`, `t3_thread_send`, `t3_thread_read`, `t3_thread_launch`, `orchestrator_capabilities`, `watch_pull_request`/`link_pull_request`).
- Keep a tracker in the repo (a conductor track or STATUS file): one row per work package (WP) with status, thread, PR, owed ops. Batch tracker updates into one docs PR; do not open a docs PR per merge.
- Write each WP as: goal, linked issue, files/areas, tests, definition of done, whether it is risky (auth, schema, save/merge logic, shared helpers, validators, mutations: needs a coordinator Opus review), whether it needs a preview deploy.

## Threads vs agents

**Threads** are for work: anything that writes code, needs to keep context across rounds, or needs its own checkout. Made with `t3_thread_launch` as a new top-level thread with its own worktree from `origin/main`. Talks back with `t3_thread_send`.
- Workers (implement a WP, open a PR).
- Prod bug investigations (they usually turn into a fix that needs a worktree).
- Docs-only PRs.

**Agents** are for short, read-only checks on work that already exists. Use the native `Agent` tool (`run_in_background:false`) inside the worker or coordinator thread, so the agent reads the same worktree with no new checkout. Not `delegate_task`, not `Workflow`.
- Code review of a worktree diff or PR diff.
- UI review (viewports, layout) against a running dev server.
- Codebase investigation (where is X, how does Y work).
- Prod verification after deploy.

Agent rules:
- Use a read-only type (`Explore` or `Plan`) for reviewers and investigators so they cannot edit.
- Give a reviewer the diff (`git diff origin/main...HEAD` or `gh pr diff N`) and the WP goal, not the author's reasoning or conclusions, so the read is independent.
- Ask for findings only: `file:line`, problem, fix. No file dumps; agent output lands in the parent's context.

## Model per role

| Role | Form | Model |
|---|---|---|
| Coordinator | thread | Sonnet 5.5 |
| Worker, default (every WP you can plan) | thread + worktree | Sonnet 5.5 |
| Worker, only when the solution is genuinely open-ended and you cannot plan it yourself | thread + worktree | Opus 5.5 |
| Worker, escalation after repeated Sonnet failure | thread + worktree | Opus 5.5 |
| Pre-PR code review | agent in worker | Opus (`model:"opus"`) |
| Final review on risky diffs | agent in coordinator | Opus (`model:"opus"`) |
| UI review | agent in worker | Sonnet (`model:"sonnet"`) |
| Codebase investigation | agent | Haiku (`model:"haiku"`) |
| Prod bug investigation | thread + worktree | Sonnet 5.5 with a specific brief; Opus 5.5 only if Sonnet cannot find the cause |
| Prod verification after deploy | agent in coordinator | Haiku (`model:"haiku"`) |
| Docs-only PR | thread | Haiku 5.5 |

### Choosing Opus or Sonnet for a worker

**Sonnet is the default worker. Use it as much as possible.** The way to get good results from it is a better brief, not a bigger model. Before reaching for Opus, do the planning yourself:
- Read the code, or have an investigation agent find it.
- Settle the design choices, with the owner if needed.
- Write the brief in the style below.

Big or cross-cutting work (backend, schema, state machines) still goes to Sonnet once you have planned it. If a WP is too big to brief precisely, split it into smaller Sonnet WPs.

**Opus** is the exception, for work whose solution is genuinely open-ended and which you cannot reasonably plan, for example an exploratory spike or a root cause still unknown after investigation. Give it the goal, the constraints, the definition of done and pointers to the relevant code. Ask it to state its key decisions in the DONE report.

**Escalation:** move a Sonnet worker to Opus only after it fails `bun run check` (or the repo gate) twice on the same problem even with a corrected, more specific brief, or when a review finds real design bugs it cannot fix with exact instructions. First retry once with a sharper brief: exact file:line, the failure and the fix.

### Briefing a Sonnet worker: be very specific

Sonnet works fast and correctly when nothing is left to guess. Writing this brief is the coordinator's main job; spend the effort here. Before launching it, read the code yourself (or have an investigation agent find it) and put the answers in the brief:
- **Where:** exact file paths, and the function, component or line ranges to change; the files to read first; existing helpers, validators, indexes and components to reuse (by name and path).
- **What:** numbered steps, one change per step: new function names and signatures, args/returns validators, schema fields and index names, props, copy text, CSS classes or tokens.
- **Context it would otherwise have to search for:** the relevant current code snippets, types and schema excerpts, how callers use the code, and known gotchas from LESSONS.
- **Tests:** which test files to add or extend, the cases to cover (success and failure paths), and the exact commands to run.
- **Boundaries:** what not to touch, and what to ask about instead of deciding (QUESTIONS message).
- **Done:** observable acceptance criteria (behaviour, screen states, check results).

Review-fix rounds for Sonnet follow the same rule: give `file:line`, the failure scenario and the exact fix, not just the finding.

## Launching a worker thread

- Launch settings: `title`, `runtimeMode: full-access` (unless told otherwise), `modelSelection` (e.g. `{model:"claude-sonnet-5-5", instanceId:"claudeAgent", options:[{id:"effort",value:"medium"}]}`, or `claude-opus-5-5` for an Opus worker), and `workspaceStrategy:{type:"worktree", baseRef, branch, startFromOrigin:true}`. To fix an open PR whose worker is gone, set `baseRef` to that PR's branch and tell the worker to `git push origin HEAD:<pr-branch>` (new commits only).
- Put the coordinator's thread id (your own id; `orchestrator_capabilities` returns it as `parentThreadId`) and the exact end report format in the first message.
- Review-fix rounds go back to the SAME worker thread while it exists (`t3_thread_send`), so its context is kept. Launch a fresh thread only for a new WP, or when the original worker is gone.
- If you started the wrong kind of worker, cancel it (`task_cancel`) and relaunch properly.

## Worker brief

Send one brief, not a conversation. Sonnet briefs carry the full plan (see "Briefing a Sonnet worker"); Opus briefs carry the goal, constraints and pointers. Every brief includes:
- the WP goal and issue (`Closes #N`), scope limits, and "ask all questions upfront in ONE message `QUESTIONS <name>:` with recommendations first";
- rules: own worktree, merge `origin/main` first, run the repo gate (`bun run check` here), changelog/version rules from AGENTS.md, open PR, never write to prod, preview deploys only after a lock handshake;
- self-review before opening the PR: run an Opus read-only `Agent` on `git diff origin/main...HEAD` with the WP goal; fix real findings; for UI changes, start the dev server on a port unique to this worktree and run a Sonnet `Agent` UI review at phone and tablet widths, portrait and landscape;
- the exact end report: `DONE <name>: PR <url>, SHA, checks, review findings fixed/declined, owed ops, open questions`, then stop;
- HOW to report: send every QUESTIONS / PREVIEW LOCK REQUEST / DONE message with `t3_thread_send` to the coordinator's thread id (state the id in the brief, mode `auto`) and include the worker's own thread id. A final chat message is not enough. When a thread completes without a report, check `gh pr list` and its status anyway.

Adopted user threads get the same brief. Say the coordinator now manages and merges them.

## Messaging

- `steer` when the message is time-sensitive (answers, lock grants, review fixes): it lands mid-turn.
- `queue` is delivered only after the current work finishes. Do not queue an urgent answer.
- `auto` starts an idle thread, steers a running one.
- Never poll with sleep. Read a thread only when it reports or looks stuck. A `failed` status with a 429 means quota: wait, then resend the brief once; do not spawn replacements.

## Shared preview lock

One shared preview environment. Worker asks `PREVIEW LOCK REQUEST <wp>`; grant with `GRANTED` only if nobody else holds it; they reply `PREVIEW LOCK RELEASED <wp>` and state if a reset is needed. With one thread at a time this is rarely contested.

## Review and merge

For each PR:
1. `gh pr view N --json mergeStateStatus,statusCheckRollup,files`.
2. Ignore bot reviewers and non-required checks (Vercel preview pending is fine). Gate on the repo's required local check and a clean merge state. If DIRTY from CHANGELOG/STATUS conflicts, tell the worker to merge `origin/main` keeping both sides.
3. Risky diffs (auth, client scope, schema, save/merge logic, shared helpers, validators, mutations): run a read-only Opus `Agent` from the coordinator on `gh pr diff N` plus the WP goal. Send real findings back to the same worker thread. Small UI/copy changes: read the diff yourself; the worker's self-review is enough.
4. Merge with the repo's merge method (AGENTS.md; squash if it says so) and delete the branch. A "worktree remove failed" message after merge is harmless; confirm state is MERGED.
5. Merges to `main` may auto-deploy. Wait for the deploy by polling its status in an until-loop (not sleep), then run owed ops with the documented env file.
6. Verify on prod with a read-only Haiku `Agent`. Anything needing a login or admin role: tell the user what to check. A prod bug found here becomes its own investigation thread, not an agent.
7. Close issues if not auto-closed; record in the tracker.

## Safety

- Workers never write to prod or run ops against it; only you do, after merge, with the documented command.
- Hard-to-reverse or outward-facing actions (prod ops, destructive commands, publishing) need confirmation unless durably authorized.
- Unverified things stay labelled unverified in reports.

## Reporting to the user

After each merge: what merged, what is unverified, what the next thread is. Keep it short. Surface only real owner decisions, with a recommendation. Track follow-up issues (flaky tests, found bugs) and file them rather than expanding a WP.

## Done

All WPs merged, deployed, verified or handed to the user with exact checks, issues closed, tracker and STATUS current, no worker threads left running.
