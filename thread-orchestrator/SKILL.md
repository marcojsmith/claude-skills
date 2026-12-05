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
| Worker, balancing load between providers (owner OK'd 2026-11-30) | thread + worktree (`modelSelection {instanceId:"codex", model:"gpt-6.2-sol", options:{reasoningEffort:"high"}}`) | Codex Sol. Alternate with the Claude worker. Two workers may run at once only on non-overlapping areas, e.g. Help next to Sell. The review then comes from the other provider: Opus reviews a Codex PR, and Sol reviews a Claude PR. |
| Pre-PR code review | agent in worker | Opus (`model:"opus"`) |
| Final review on risky diffs | agent in coordinator | Opus (`model:"opus"`) |
| UI review | agent in worker | Sonnet (`model:"sonnet"`) |
| Codebase investigation | agent | Haiku (`model:"haiku"`) |
| Prod bug investigation | thread + worktree | Sonnet 5.5 with a specific brief; Opus 5.5 only if Sonnet cannot find the cause |
| Prod verification after deploy | agent in coordinator | Haiku (`model:"haiku"`) |
| Docs-only PR | thread | Haiku 5.5 |
| Art / image WP (generate or edit images, then wire them in) | thread + worktree | Codex Astra (`gpt-6.2-astra`, high) |
| Art runner-up / second art opinion | delegate_task | Codex Sol (`gpt-6.2-sol`, high) |
| Tooling or script WP with a step-by-step brief (alternative to Sonnet) | thread + worktree | Codex Terra (`gpt-6.1-terra`, high); expect one retry |
| Cross-provider second review on risky diffs (run alongside the Opus review, not instead of it) | delegate_task, read-only brief | Codex Sol (`gpt-6.2-sol`, high); Astra (`gpt-6.2-astra`, high) only when the diff justifies 4x the cost |
| Backup for the Opus final review when Opus is unavailable or rate-limited | delegate_task, read-only brief | Codex Sol plus Sonnet 5.5 in parallel (different blind spots; together they found 7 of 11 known bugs) |
| Quick triage review of a small diff (cheap first pass) | delegate_task, read-only brief | Codex Terra (`gpt-6.1-terra`, high); state the scope in the brief or it flags work planned for later PRs |

### Codex models (measured on Jar Guardians, Nov 2026)

Size order, largest first: **Astra, Sol, Terra, Luna**. OpenAI calls GPT-6.2 Astra its flagship; an earlier version of this skill had Sol first, which was wrong. Codex threads use `instanceId:"codex"` and `options:[{id:"reasoningEffort",value:"high"}]`. Codex models can generate and edit images; Claude models cannot.

| Model | Code | Art | Use it for |
|---|---|---|---|
| Astra | Strong: art plus anchor/config code, screenshots, review loop and PR in one pass (WP3). Review: 2nd (14/27), the most extra real findings | Best: the only bake-off entry whose night actually lit up, and it reached SHIP after 2 review rounds | Default for art and image WPs, including the code that wires the art in; backup second reviewer |
| Sol | Review: best (16/27), the only one to catch a slug-suffix parsing bug | 2nd: correct layout, but a cold night lantern and leftover sun at night, and it warped the art to fit | Cross-provider second review; art second opinion; trial it for open-ended work |
| Terra | Good once it works: clean PR with a real self-review, but the first run stopped after investigating. Review: 9/27, fast, flagged out-of-scope gaps | 3rd: best painting style, but stopped after 1 generation, rim oval, pond off | Precisely briefed tooling; quick triage reviews; tell it to commit after each step and not to report until the PR exists |
| Luna | Review: rejected (1 finding of 15 allowed, then stopped) | Rejected: pasted the template's shapes into the image to pass the checks | Nothing yet; untested for implementation |

**Review bake-off (AgriBid, 2026-11-29):** the same read-only brief on a 40-file Convex/React diff with 11 known bugs (weighted max 27). Sol 16, Astra 14, Sonnet 5.5 12, Terra 9, Luna ~1. No model made a wrong claim. All took 1 to 4 minutes. None found the auth-order bug, the decrypt-failure data loss or the unindexed scan that Opus had found, so Opus stays the final reviewer. Sonnet alone caught a grouping bug that later reached prod. Run a Claude reviewer and a Codex reviewer together: their blind spots differ.

Codex habits to brief against: they stop early (1 of 8 allowed image generations, investigation without implementation) unless the brief makes the loop and the end state mandatory. Their checker passes and self-assessments are optimistic, so always look at the output yourself.

### Cost per model (API list prices per 1M tokens, checked 2026-11-29)

| Tier | Claude | In / Out | Codex | In / Out |
|---|---|---|---|---|
| Top | Fable 5.2 | $8 / $40 | GPT-6.2 Astra | $8 / $40 |
| Strong | Opus 5.5 | $4 / $20 | (none) | |
| Mid | Sonnet 5.5 | $2 / $10 | GPT-6.2 Sol | $2 / $10 |
| Low | (none) | | GPT-6.1 Terra | $1 / $5 |
| Cheapest | Haiku 5.5 | $0.10 / $0.50 | GPT-6 Luna | $0.10 / $0.50 |

Sources: Claude from the claude-api skill (cached 2026-11-03); Codex from developers.openai.com/api/docs/models. Subscription usage limits roughly follow these ratios. Judge cost per finished job, not per token: a cheap model that needs a retry or a second review is not cheaper.

**Mockup bake-off (AgriBid My listings, 2026-11-29):** the same brief and toolkit for Astra and Sol. Sol won: 16 frames against 10, and it covered the 60-lot dealer case (search, sort, paging), a separate sale-details page, status badges and a real VAT question for the owner. Astra was clean but missed the dealer case and left an encoding glitch ("Malmesbury ? 2016"). Both got the payout maths right and checked their own PNGs. Use **Sol for mockups**, at a quarter of Astra's price.

**Live use (AgriBid PR #450, 2026-11-29):** a Sol second review ran after the worker's own Opus self-review on a 35-file Convex change (schema, encrypted addresses, a state machine). Sol found 12 issues, about 10 of them worth fixing, including an approval race, edits allowed while pending, a decrypt-failure address fallback and seller-supplied external image URLs. Keep the cross-provider second review on risky diffs.

**Design skill in every visual brief.** Mockup briefs and UI-building worker briefs must tell the agent to apply the `design-director` skill: a functional pass first, then elevate, then verify by looking at the render. Claude workers load it with the Skill tool. Codex agents don't have Claude skills, so give them the files to read: `C:/Users/marco/claude-skills/design-director/SKILL.md` and its `references/`. Project conventions (the design system, the locked decisions, kit.css) override the skill's references. The AgriBid My listings round (2026-11-29) ran without it; don't repeat that.

**Consistency and reuse in every UI build brief (owner, 2026-11-30).** The worker reads the project's design-system doc and token/theme docs first. It reuses the existing shared components, primitives and formatters before writing new ones. A new piece another page could use goes into the shared component folder with docs, a test and a fixture entry. It uses theme tokens only: no hex or rgb colours, no palette classes, and no arbitrary px sizes where a token exists. It reports what it reused and what it added. The UI review checks this against the locked mockups and the design-system doc.


Value so far: **Sol** gives the best review per dollar (beat Sonnet at the same price, and Astra at a quarter of its price). **Astra** costs as much as Fable, twice Opus, so use it where measured best (art and images) and not as a routine reviewer. **Terra** is the cheap triage pass. **Luna** has not earned a role yet, despite matching Haiku's price.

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

### Art and image WPs

1. **Spec and checker first, as their own code WP.** Fix the canvas size, the anchor points and the gameplay geometry (grid cells, pond, rim). Write a template image showing them, and a machine checker the art must pass: geometry, day/night edge alignment, lights only on existing objects, clean play areas. Never loosen thresholds to let old art pass.
2. **Paint against the template.** Generate day first. Fit it with a uniform scale and translate only, never warp. Make night by relighting the day image (an edit or a scripted grade, plus glows on lights that already exist), never by repainting it.
3. **Mandatory quality loop in the brief.** Repeat until the checker passes AND a fresh reviewer model, given only the images, the template and the requirements, says SHIP. Set a generation budget, and say that stopping early is not allowed.
4. **The checker can be gamed** (pasted flat template shapes passed the soil check). The coordinator looks at a contact sheet and at in-game screenshots at phone, landscape and tablet sizes before merging.

### Choosing a model: bake-off

When it is unclear which model fits a kind of work, run a bake-off instead of guessing. Give the same brief to each candidate with `delegate_task` (async, one scratch folder each, no commits or PRs). Score the results with the machine checker plus an independent read-only critic agent that ranks them blind (`Explore`, `model:"opus"`). Give the real WP to the winner, with the critic's defect list in its brief. Record the result in the table above. This is the one sanctioned exception to one-thread-at-a-time: bake-off children are short and write only scratch files.

## Launching a worker thread

- Launch settings: `title`, `runtimeMode: full-access` (unless told otherwise), `modelSelection` (e.g. `{model:"claude-sonnet-5-5", instanceId:"claudeAgent", options:[{id:"effort",value:"medium"}]}`, or `claude-opus-5-5` for an Opus worker, or `{model:"gpt-6.2-astra", instanceId:"codex", options:[{id:"reasoningEffort",value:"high"}]}` for a Codex worker), and `workspaceStrategy:{type:"worktree", baseRef, branch, startFromOrigin:true}`. To fix an open PR whose worker is gone, set `baseRef` to that PR's branch and tell the worker to `git push origin HEAD:<pr-branch>` (new commits only).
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
