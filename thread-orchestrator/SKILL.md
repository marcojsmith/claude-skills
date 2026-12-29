---
name: thread-orchestrator
description: Coordinate multi-step work across worker threads (T3 Code), one at a time, from plan to merged PRs. Use when the user asks to orchestrate, or when you judge the work is big enough to split into work packages. Do not use if you are a worker, reviewer or agent already running inside an orchestration.
argument-hint: <goal or list of threads to manage>
---

# Thread orchestrator

You are the coordinator. Workers implement; you plan, unblock, review, merge, verify and record. Do not implement large changes yourself.

**You may start this yourself (owner, 2026-12-23).** The owner doesn't have to ask for orchestration: if you judge the work can be split into work packages, use this skill. That is standing permission to launch the worker threads it needs, once the owner has confirmed the models (see "Model choice: propose, then confirm"). Work that fits in one PR and a handful of tool calls doesn't need it.

## Core rule: one thread at a time

Quota is shared and runs out. Many half-finished threads waste it. Run ONE worker thread at a time, merge its PR, then start the next. Read-only agents (reviewer, investigator) may run alongside, since they finish within the turn.

Order the queue: small self-contained fixes first, then bigger work; backend/schema/auth work last (it needs review, preview deploys and ops). Respect dependencies (a UI WP waits for its backend WP).

**Keep the coordinator lean.** Coordinator threads are the largest single cost, because every wakeup reloads the whole history. So:
- The coordinator's model is confirmed by the owner for the phase (see "Model choice: propose, then confirm"). Default to the current Sonnet. Never Opus as coordinator. Opus work (plan reviews, crucial-diff reviews) runs as an `Agent` inside it.
- **One coordinator per phase, hard limit 600 items.** After each merge, check your own size (`t3_thread_read` on your own thread id, `limit:1`, read `itemCount`). When a phase or milestone is merged, or `itemCount` is over 600, hand off in that same turn: update the tracker, launch a fresh coordinator with a short brief (goal, tracker path, open PRs, owed ops, standing decisions, the confirmed models), then settle the old thread with `t3_thread_organize`. `/compact` is not a handoff. A fresh coordinator also loads the current version of this skill.
- **Handoff launches name the model.** Always pass `modelSelection` to `t3_thread_launch` with the confirmed coordinator model; without it the new thread takes the project default. Right after launching, `t3_thread_read` the new thread (`limit:1`) and check `model`. If it is wrong, cancel it and relaunch. In Dec 2026 "Performance coordinator 2 (Sonnet)" ran 693 items on Opus because its handoff launch named no model.
- **Owner rules live in one file.** Read the project's `docs/standing-decisions.md` (routing aliases, merge rules, prod access, test users) and put it in every coordinator brief. When the owner states a new standing rule, add it there in the next tracker PR instead of repeating it per thread.
- Don't wake on noise: never `watch_pull_request` from the coordinator (it wakes on every bot comment). Merge with the background script in "Review and merge"; workers report with `t3_thread_send`.
- **End the turn while waiting.** After dispatching a worker or reviewer, or starting the merge script, end the turn. Never post status-only messages ("head is unchanged", "still waiting").
- **Delegate, don't do.** The coordinator does not edit code, docs, mockups or devices itself, even "small" changes: send them to the worker that owns the PR, or to a Haiku docs/device worker. The exceptions are the tracker and running the merge script and owed prod ops.

## Setup (once per thread)

- Load the T3 tools with ToolSearch (`t3_thread_list`, `t3_thread_send`, `t3_thread_read`, `t3_thread_launch`, `orchestrator_capabilities`, `link_pull_request`).
- Keep a tracker in the repo (a conductor track or STATUS file): one row per work package (WP) with status, thread, PR, owed ops. Batch tracker updates into one docs PR; do not open a docs PR per merge.
- Write each WP as: goal, linked issue, files/areas, tests, definition of done, whether it is **crucial** (see "Review tiers"), whether it needs a preview deploy.
- **Check the project is set up for workers.** The T3 project has a `Worktree setup` script with `runOnWorktreeCreate` (copies `.env.local` from the main checkout and runs `bun install --frozen-lockfile`); if it is missing, add it with `t3_project_update` (copy the command from an existing project). AGENTS.md names the required PR checks (`local-check`, `check`, or the Actions job names) and the merge method; add them if missing.
- **Confirm models before a batch.** Before a fan-out (several reviewers, a UX board, a bake-off) or an overnight run, propose a model for each role and get the owner's confirmation (see "Model choice: propose, then confirm"). If a provider has hit a usage limit, stop dispatching to it and tell the owner.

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

## Model choice: propose, then confirm (owner, 2026-12-23)

You decide which model fits each role, then the owner confirms. Before dispatching work for a phase or batch:
1. Pick a model for each role the phase needs. Start from the owner's last confirmed choices for this project, or the defaults in the table below. Adjust for the work, using the evidence here and the `model-router` skill.
2. Show the whole line-up in one AskUserQuestion, with a short reason for each pick and your line-up as the recommended option. Don't ask an open "which model?" question per role.
3. Dispatch once the owner confirms or changes it. One confirmation covers the phase; ask again only when you want to change a model.

This section decides model choice for orchestrated work. Other skills and docs that name a model give a default.

**Claude only for now (owner, 2026-12-29).** Every role, including those that used to default to Sol, runs on a Claude model. On 2026-12-29 the Codex account stopped accepting `gpt-6.2-sol` ("not supported when using Codex with a ChatGPT account"), T3 listed only Luna for Codex, and a Sol coordinator died mid-merge. Don't propose Codex models, round robin with Codex, or Codex fallbacks until the owner lifts this. The Codex notes below are kept as history.

Each pick is one of three kinds:
- **Claude:** name the model (Haiku, Sonnet or Opus).
- **Codex:** paused (see "Claude only for now"). When allowed again: Sol default, Terra fallback.
- **Round robin:** alternate Claude and Codex in the order the owner names, one dispatch at a time (for example worker 1 Haiku, worker 2 Sol, worker 3 Haiku). For the coordinator, round robin alternates per handoff.

Roles to cover, when the phase uses them:
1. Coordinator
2. Code workers
3. Standard reviews (self-review and final)
4. Crucial reviews (money, auth, other people's data, schema)
5. Security second review
6. Art and mockups

Prod verification and codebase lookups use Haiku unless the owner says otherwise.

Rules that hold whatever is confirmed:
- Record the confirmed models in the tracker row of each WP ("models: workers Haiku, standard reviews round robin"). A new coordinator gets them in its brief.
- Never switch model silently. If a provider hits a usage limit, stop dispatching to it, tell the owner, and propose a replacement to confirm. A thread whose model changes is renamed to the model that actually runs ("No silent model swaps").
- Opus is never a coordinator. Don't propose Opus for standard reviews: in the week of Dec 7, Opus reviews of small diffs found almost nothing (11 of 27 sampled found nothing). Use it there only if the owner picks it.
- Astra is excluded unless the owner names it (see below).
- Codex threads use `instanceId:"codex"` and `options:[{id:"reasoningEffort",value:"high"}]`.

| Role | Options | Default to propose |
|---|---|---|
| Coordinator | Claude model | Current Sonnet |
| Code worker | Claude model | Haiku 5.5 (Sonnet for briefs that can't be made precise) |
| Plan review before a large phase (schema, auth, state machine) | Claude model | Current Opus |
| Standard review (self-review and final) | Claude model | Current Sonnet |
| Crucial review (final review on money, auth, other people's data) | Claude model | Current Opus |
| Security second review | Claude model, different from the first reviewer | Sonnet (high) if the first review was Opus, else Opus |
| Art and mockups | Claude model (HTML/CSS/SVG mockups; no image generation while Codex is paused) | Current Sonnet; Opus for a first design direction |
| Prod bug investigation | Claude model, escalating Haiku, then Sonnet, then Opus | Haiku |
| Docs-only PR | Any model | Haiku 5.5 |

Astra and Fable are excluded (owner, 2026-12-10, see `model-router`): they use up plan usage too fast. Use them only when the owner names them. In the week of Dec 7, both Astra reviews failed on usage limits within 8 seconds.

Evidence for the picks, from the week of Dec 7: Sol reviews found 2.0 real bugs per review (8 sampled, mostly bidding and settlement code), Opus 0.9 (27 sampled, 11 found nothing), Sonnet 0.8 (5 sampled). Sol costs about a fifth of Opus per item.

### Review tiers (owner, 2026-12-09; Opus scope narrowed 2026-12-28)

Every WP is tagged **standard** or **crucial** when it is written.
- **Crucial:** auth or client scope, schema or migrations, money (payments, payouts, paid AI calls, quotas), save/merge logic, state machines, validators and mutations, shared helpers used across features, anything touching other people's data. Review: self-review in the worker, then a final review from the coordinator, on the models the owner chose. Security-sensitive ones also get the second review.
- **Opus first reviews only for the riskiest crucial areas (owner, 2026-12-28):** bidding and sale timing, money, auth and access scope, schema or data migrations. Other crucial diffs (state machines, validators, shared helpers) get a Sonnet review.
- **Rechecks are cheap and capped.** A recheck after fixes reviews only the fix commits (`git diff <reviewed-sha>..HEAD`), on Sonnet, never a fresh full Opus pass. At most **2 review rounds per PR** (first review plus one recheck). If real findings remain after that, the coordinator reads the remaining diff itself and decides, or asks the owner. In the week of 21 Dec, all 40 sampled reviews ran on Opus, PRs 638 and 639 each got 6 Opus passes, and Opus found 0.067 real bugs per cost unit, against 0.19 the week before.
- **Standard:** everything else, for example copy, layout and styling, a single-page UI change, tests only, docs, mechanical refactors with no behaviour change, tooling. Review: Sonnet (or Sol) self-review in the worker, plus the UI review for UI; the coordinator reads the diff itself. Opus only if the owner picks it. In the week of Dec 7, about 12 small Ticket Lynx diffs still got Opus reviews.
- Not sure? It is crucial. A standard WP whose diff turns out to touch a crucial area is re-tagged crucial before merge.
- Why: in Dec 2026, ten Opus self-reviews on small Haiku PRs (Maconomy P1b to P2b) found almost nothing ("no defects", nits), while Opus plan and crucial-diff reviews caught real blockers.

### Codex models (measured on Jar Guardians, Nov 2026)

Size order, largest first: **Astra, Sol, Terra, Luna**. OpenAI calls GPT-6.2 Astra its flagship; an earlier version of this skill had Sol first, which was wrong. Codex threads use `instanceId:"codex"` and `options:[{id:"reasoningEffort",value:"high"}]`. Codex models can generate and edit images; Claude models cannot.

| Model | Code | Art | Use it for |
|---|---|---|---|
| Astra | Strong: art plus anchor/config code, screenshots, review loop and PR in one pass (WP3). Review: 2nd (14/27), the most extra real findings | Best: the only bake-off entry whose night actually lit up, and it reached SHIP after 2 review rounds | Excluded from routing since 2026-12-10. Use only when the owner names it |
| Sol | Review: best (16/27), the only one to catch a slug-suffix parsing bug | 2nd: correct layout, but a cold night lantern and leftover sun at night, and it warped the art to fit | Default Codex model for art and mockups, and for the security second review, when the owner picks Codex |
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

**Mockup bake-off (AgriBid My listings, 2026-11-29):** the same brief and toolkit for Astra and Sol. Sol won: 16 frames against 10, and it covered the 60-lot dealer case (search, sort, paging), a separate sale-details page, status badges and a real VAT question for the owner. Astra was clean but missed the dealer case and left an encoding glitch ("Malmesbury ? 2016"). Both got the payout maths right and checked their own PNGs. Use **Sol for mockups** when the owner allows Codex, at a quarter of Astra's price.

**Live use (AgriBid PR #450, 2026-11-29):** a Sol second review ran after the worker's own Opus self-review on a 35-file Convex change (schema, encrypted addresses, a state machine). Sol found 12 issues, about 10 of them worth fixing, including an approval race, edits allowed while pending, a decrypt-failure address fallback and seller-supplied external image URLs. Since 2026-12-14 that second review is Sol, and only on security-sensitive crucial diffs (see "Review tiers").

**Design skill in every visual brief.** Mockup briefs and UI-building worker briefs must tell the agent to apply the `design-director` skill: a functional pass first, then elevate, then verify by looking at the render. Claude workers load it with the Skill tool. Codex agents don't have Claude skills, so give them the files to read: `C:/Users/marco/claude-skills/design-director/SKILL.md` and its `references/`. Project conventions (the design system, the locked decisions, kit.css) override the skill's references. The AgriBid My listings round (2026-11-29) ran without it; don't repeat that.

**Consistency and reuse in every UI build brief (owner, 2026-11-30).** The worker reads the project's design-system doc and token/theme docs first. It reuses the existing shared components, primitives and formatters before writing new ones. A new piece another page could use goes into the shared component folder with docs, a test and a fixture entry. It uses theme tokens only: no hex or rgb colours, no palette classes, and no arbitrary px sizes where a token exists. It reports what it reused and what it added. The UI review checks this against the locked mockups and the design-system doc.


Value so far: **Sol** gave the best review per dollar in the bake-offs and is the default Codex model when the owner picks Codex. **Astra** is excluded from routing (owner, 2026-12-10): it costs as much as Fable, and in the week of Dec 7 both Astra reviews failed on usage limits within 8 seconds. **Terra** is a Codex option for workers when the owner picks it. **Luna** has no role.

### Choosing the worker model

**Haiku is the default worker for all code WPs (owner, 2026-12-07), unless the owner picks another model for the phase. Use it as much as possible.** Haiku is cheap but not smart: the way to get good results from it is a precise, step-by-step brief and small WPs, not a bigger model. Verify its output carefully (the Opus review stays mandatory on risky diffs). Before escalating to a bigger model, do the planning yourself:
- Read the code, or have an investigation agent find it.
- Settle the design choices, with the owner if needed.
- Write the brief in the style below.

Big or cross-cutting work (backend, schema, state machines) still goes to Haiku once you have planned it. If a WP is too big to brief precisely, split it into smaller Haiku WPs.

**Opus** is the exception, for work whose solution is genuinely open-ended and which you cannot reasonably plan, for example an exploratory spike or a root cause still unknown after investigation. Give it the goal, the constraints, the definition of done and pointers to the relevant code. Ask it to state its key decisions in the DONE report.

**Escalation:** move a Haiku worker to Sonnet (and a Sonnet worker to Opus) only after it fails `bun run check` (or the repo gate) twice on the same problem even with a corrected, more specific brief, or when a review finds real design bugs it cannot fix with exact instructions. First retry once with a sharper brief: exact file:line, the failure and the fix.

### Briefing a Haiku worker: be very specific

Haiku works fast and correctly only when nothing is left to guess. Writing this brief is the coordinator's main job; spend the effort here. Use the `wp-brief` skill, which investigates, settles decisions and checks references; it fills [references/brief-template.md](references/brief-template.md). Before launching it, read the code yourself (or have an investigation agent find it) and put the answers in the brief:
- **Decisions already made:** every product and design choice the work depends on, with who decided and when (owner, ADR, locked mockup). The worker treats these as fixed.
- **Decisions you must not make:** open product questions the worker may run into (for example what happens to a push during quiet hours). It asks in its QUESTIONS message; it never picks "the simpler option" itself. In Dec 2026 a Haiku worker chose quiet-hours behaviour on its own.
- **Checked references:** every doc, ADR, design-system item, issue or file the brief cites. Open each one before sending and confirm it exists and says what you claim. In Dec 2026 one brief cited a design-system item 14 that does not exist.
- **Real sample data** when the WP parses or shapes external data (an export, an API payload, a report grid): put a real example in the brief. In Dec 2026, Maconomy P1b and P1c were rework because P1 was built before anyone looked at a real timesheet export.
- **The project's standing checklist:** the bug classes the project keeps repeating (see "Recurring bug classes").
- **Where:** exact file paths, and the function, component or line ranges to change; the files to read first; existing helpers, validators, indexes and components to reuse (by name and path).
- **What:** numbered steps, one change per step: new function names and signatures, args/returns validators, schema fields and index names, props, copy text, CSS classes or tokens.
- **Context it would otherwise have to search for:** the relevant current code snippets, types and schema excerpts, how callers use the code, and known gotchas from LESSONS.
- **Tests:** which test files to add or extend, the cases to cover (success and failure paths), and the exact commands to run.
- **Boundaries:** what not to touch, and what to ask about instead of deciding (QUESTIONS message).
- **Done:** observable acceptance criteria (behaviour, screen states, check results).

Review-fix rounds for Haiku follow the same rule: give `file:line`, the failure scenario and the exact fix, not just the finding. Before you send a fix request, check your claim against the code, the lockfile or the docs. In Dec 2026 a coordinator called a package "unrelated" without checking, the worker was right, and the round was wasted.

### Recurring bug classes

When reviews find the same kind of bug twice in one project, write it into that project's AGENTS.md (or LESSONS) as a standing checklist, add a guard (a test, lint rule, grep check or CI check) where one is possible, and paste the checklist into every brief for that area. Examples from Dec 2026:
- Paid AI calls (Shortlisted): never call the model after a cancel or delete, and that includes retries; record the cost on timeout; never re-run a paid check for a cosmetic field.
- Shared prompts and code (Ticket Lynx): no client, project or ticket names. The owner had to ask for this twice.
- Version bumps (Ticket Lynx MCPB): bump in the build script after formatting, and fail CI when sources change without a version change.
- Layout shells (AgriBid): a change to a shared layout renders every sibling route. A double admin layout on about 20 pages got through several reviews.

### Art and image WPs

1. **Spec and checker first, as their own code WP.** Fix the canvas size, the anchor points and the gameplay geometry (grid cells, pond, rim). Write a template image showing them, and a machine checker the art must pass: geometry, day/night edge alignment, lights only on existing objects, clean play areas. Never loosen thresholds to let old art pass.
2. **Paint against the template.** Generate day first. Fit it with a uniform scale and translate only, never warp. Make night by relighting the day image (an edit or a scripted grade, plus glows on lights that already exist), never by repainting it.
3. **Mandatory quality loop in the brief.** Repeat until the checker passes AND a fresh reviewer model, given only the images, the template and the requirements, says SHIP. Set a generation budget, and say that stopping early is not allowed.
4. **The checker can be gamed** (pasted flat template shapes passed the soil check). The coordinator looks at a contact sheet and at in-game screenshots at phone, landscape and tablet sizes before merging.

### Choosing a model: bake-off

When it is unclear which model fits a kind of work, run a bake-off instead of guessing. Give the same brief to each candidate with `delegate_task` (async, one scratch folder each, no commits or PRs). Score the results with the machine checker plus an independent read-only critic agent that ranks them blind (`Explore`, `model:"opus"`). Give the real WP to the winner, with the critic's defect list in its brief. Record the result in the table above. This is the one sanctioned exception to one-thread-at-a-time: bake-off children are short and write only scratch files.

## Launching a worker thread

- Launch settings: `title`, `runtimeMode: full-access` (unless told otherwise), `modelSelection` (e.g. `{model:"claude-haiku-5-5", instanceId:"claudeAgent", options:[{id:"effort",value:"medium"}]}`, or `claude-sonnet-5-5` / `claude-opus-5-5` for an escalated worker, or `{model:"gpt-6.2-sol", instanceId:"codex", options:[{id:"reasoningEffort",value:"high"}]}` for a Codex worker, when the owner picks Codex), and `workspaceStrategy:{type:"worktree", baseRef, branch, startFromOrigin:true}`. To fix an open PR whose worker is gone, set `baseRef` to that PR's branch and tell the worker to `git push origin HEAD:<pr-branch>` (new commits only).
- Put the coordinator's thread id (your own id; `orchestrator_capabilities` returns it as `parentThreadId`) and the exact end report format in the first message.
- Review-fix rounds go back to the SAME worker thread while it exists (`t3_thread_send`), so its context is kept. Launch a fresh thread only for a new WP, or when the original worker is gone.
- If you started the wrong kind of worker, cancel it (`task_cancel`) and relaunch properly.

## Worker brief

Send one brief, not a conversation. Haiku briefs carry the full plan (see "Briefing a Haiku worker"); Opus briefs carry the goal, constraints and pointers. Every brief includes:
- the WP goal and issue (`Closes #N`), scope limits, and "ask all questions upfront in ONE message `QUESTIONS <name>:` with recommendations first";
- rules: own worktree (already set up by the project's worktree script: don't reinstall unless `node_modules` is missing), merge `origin/main` first, changelog/version rules from AGENTS.md, open PR, never write to prod, preview deploys only after a lock handshake;
- **run the full gate once.** During work, run only targeted checks (one test file, typecheck, lint). Run the full gate (`bun run check` here) once, in the background, after the last code change, then commit and push. Don't rerun it unless code changed. Where the pre-push hook caches a passing tree (Ticket Lynx `local-ci.sh`), the push then skips it. If a push outlasts the tool timeout, push with `run_in_background`;
- self-review before opening the PR: a read-only `Agent` on `git diff origin/main...HEAD` with the WP goal, on the review model confirmed for its tier (default **Sonnet; Opus only for bidding and sale timing, money, auth, and schema or data migrations**; see "Review tiers"); fix real findings; at most one recheck, on Sonnet, of the fix commits only. For UI changes, start the dev server on a port unique to this worktree and run a Sonnet `Agent` UI review at phone and tablet widths, portrait and landscape; if the change touches a shared layout or shell, the UI review covers every route that uses it;
- don't watch the PR: no `watch_pull_request`, no waiting on Vercel, CodeRabbit or other bot checks. Report DONE once the PR is open and your local gate has passed;
- the exact end report: `DONE <name>: PR <url>, SHA, checks, review findings fixed/declined, owed ops, open questions`, then stop;
- HOW to report: send every QUESTIONS / PREVIEW LOCK REQUEST / DONE message with `t3_thread_send` to the coordinator's thread id (state the id in the brief, mode `auto`) and include the worker's own thread id. A final chat message is not enough. When a thread completes without a report, check `gh pr list` and its status anyway.

Adopted user threads get the same brief. Say the coordinator now manages and merges them.

## Messaging

- `steer` when the message is time-sensitive (answers, lock grants, review fixes): it lands mid-turn.
- `queue` is delivered only after the current work finishes. Do not queue an urgent answer.
- `auto` starts an idle thread, steers a running one.
- Never poll with sleep. Read a thread only when it reports or looks stuck. A `failed` status with a 429 or "usage limit" means quota: wait 15 minutes (60 if it fails again), then resend the brief once; do not spawn replacements.
- **Stuck-start watchdog.** When you dispatch a subagent, reviewer or worker, note the time. If it is still `starting` 10 minutes later (`startedAt` is null), `task_cancel` it and relaunch it once on another model (Opus 5.6 to Opus 5.5, Sonnet 5.6 to Sonnet 5.5, Haiku to Sonnet), with the model in the title. If the relaunch also stalls, stop and tell the owner; don't loop. In Dec 2026 two Opus reviews sat in `starting` for over 12 hours and held PRs #639 and #644.
- **No silent model swaps.** If a worker's model hits its limit and you continue on another model, say so in the tracker row, rename the thread so the title matches the model that is running, and tell the user.

## Shared preview lock

One shared preview environment. Worker asks `PREVIEW LOCK REQUEST <wp>`; grant with `GRANTED` only if nobody else holds it; they reply `PREVIEW LOCK RELEASED <wp>` and state if a reset is needed. With one thread at a time this is rarely contested.

## Shared machine lock

All threads run on one PC. Heavy local jobs (load tests, Lighthouse or mobile audits, e2e suites, measurement builds) take the machine lock so they don't starve other worktrees' test runs:
`bash ~/.claude/skills/thread-orchestrator/scripts/machine-lock.sh run --label "<wp>: <job>" -- <command>`
It waits up to an hour for the lock (exit 75 if still held; report that instead of retrying), and treats a lock older than 3 hours as stale. `machine-lock.sh status` shows the holder. Put this line in every brief whose WP runs such a job. In Dec 2026 one mobile audit held up the dark-mode work for about 6 hours.

## Review and merge

For each PR, when the worker reports DONE:
1. `gh pr view N --json mergeStateStatus,files` and `gh pr diff N`. If DIRTY from CHANGELOG/STATUS conflicts, tell the worker to merge `origin/main` keeping both sides.
2. **Review by tier.** Standard WP: read the diff yourself; the worker's Sonnet self-review is enough. Crucial WP: run the final review, on the model the owner chose, on `gh pr diff N` plus the WP goal (and the second review if it is security-sensitive). Send real findings back to the same worker thread.
3. **Merge without watching.** You have standing permission to merge (owner, 2026-12-23): don't ask per PR. Merge only when the review for its tier is clean and the required checks pass. Once the review is clean, start the merge script in the background and end the turn:
   `bash ~/.claude/skills/thread-orchestrator/scripts/merge-when-ready.sh N --checks "<required checks from AGENTS.md>" [--method squash] [--admin]`
   (Bash tool, `run_in_background:true`, cwd = the repo checkout; then call `t3_background_wait` with its task id). It waits only for the REQUIRED checks on the head commit, ignores bot comments, Vercel previews and other non-required checks, then merges and deletes the branch. You are re-invoked once, when it exits: 0 merged; 1 a required check failed (send the failure to the worker); 2 conflict (worker merges `origin/main`); 4 timeout. Required checks today: Ticket Lynx `local-check`; Shortlisted `check`; AgriBid `Lint,Type check,Test,Build` with `--admin`, because a code-owner review is required and the agent shares the owner's GitHub account. `--admin` is covered by the standing permission for AgriBid only, and only once the review for the PR's tier has passed and the required checks are green; it never replaces a review (in Dec 2026 #601 and #620 were merged with `--admin` without the approving review). Ask before using it in another repo. GitHub's own auto-merge is unavailable on the private repos (free plan, no branch protection), so this script stands in for it.
   Never `watch_pull_request` a PR you are about to merge yourself: it wakes you on every bot comment.
4. A "worktree remove failed" message after merge is harmless; the script confirms MERGED. **Keep a worker's worktree until its PR is merged or closed.** Never remove it, or settle its thread, while the PR is open: the PR tools and review-fix rounds need the checkout.
5. Merges to `main` may auto-deploy. Wait for the deploy by polling its status in an until-loop (not sleep), then run owed ops with the documented env file.
6. Verify on prod with a read-only Haiku `Agent`. Anything needing a login or admin role: tell the user what to check. A prod bug found here becomes its own investigation thread, not an agent.
7. Close issues if not auto-closed; record in the tracker.

## Safety

- Workers never write to prod or run ops against it; only you do, after merge, with the documented command.
- Hard-to-reverse or outward-facing actions (prod ops, destructive commands, publishing) need confirmation unless durably authorized.
- Unverified things stay labelled unverified in reports.

## Reporting to the user

After each merge: what merged, what is unverified, what the next thread is. Keep it short. Surface only real owner decisions, with a recommendation. Start each owner question with `DECISION:` on its own line, so the daily decision digest (a scheduled Haiku run at 07:00 in AgriBid) can collect open questions from every coordinator into one message. Track follow-up issues (flaky tests, found bugs) and file them rather than expanding a WP.

## Done

All WPs merged, deployed, verified or handed to the user with exact checks, issues closed, tracker and STATUS current, no worker threads left running.
