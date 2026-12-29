---
name: model-router
description: Choose which Claude or Codex model to run a task on, using AI benchmark scores, cost per task, and plan headroom across the user's Claude and ChatGPT subscriptions. Use when delegating work through T3 Code or picking a model for a coding task. Fable 5.2 and GPT-6.2 Astra are excluded by the user.
---

# Model router

## Scope

Never pick these, even if a task looks like it needs them:

- `claude-fable-5-2` (Claude Fable 5.2)
- `gpt-6.2-astra` (GPT-6.2 Astra)

The user excluded them because they use up plan usage too fast. If a task seems to need more than Opus, stop and ask the user. Don't escalate to the excluded models.

## Claude only for now (owner, 2026-12-29)

Route every task to a Claude model. On 2026-12-29 the Codex account stopped accepting `gpt-6.2-sol` and T3 listed only Luna. Ignore the Codex options and the plan-balancing step below until the owner lifts this. Tiers: 1 Haiku, 2 Haiku (medium), 3 Sonnet (high), then Opus (high) only if Sonnet fails twice.

## Available models

Checked through `orchestrator_capabilities` on 2026-12-10.

Claude (provider `claudeAgent`):

- `claude-haiku-5-5`: effort low to ultrathink, default medium
- `claude-sonnet-5-5`: effort low to ultrathink, default high
- `claude-opus-5-5`: effort low to ultrathink, default medium

Codex (provider `codex`):

- `gpt-6.1-terra`: reasoning effort low to ultra, default low
- `gpt-6.2-sol`: reasoning effort low to ultra, default low
- `gpt-6-luna`: reasoning effort low to max, default medium

`gpt-5.3-codex` is not in the T3 provider list, so don't route to it through T3.

## Benchmarks

Source: Artificial Analysis leaderboard, https://artificialanalysis.ai/leaderboards/models, read 2026-12-10. These are Max reasoning variants.

| Model | Intelligence Index | Cost per task (USD) | Time per task (min) |
|---|---|---|---|
| Claude Haiku 5.5 | 37 | 0.41 | 14.6 |
| Claude Sonnet 5.5 | 55 | 10.02 | 33.2 |
| Claude Opus 5.5 | 59 | 10.04 | 24.4 |
| GPT-6.1 Terra | 51 | 0.96 | 15.8 |
| GPT-6.2 Sol | 57 | 1.01 | 11.6 |
| GPT-6 Luna | 28 | 0.15 | 8.2 |

Caveats:

- The column mapping is inferred from a garbled header row. Treat the last two columns as provisional.
- Cost per task is what it costs to run Artificial Analysis's test suite. It is not a per-token price.
- The Intelligence Index is a general score, not a coding score. The page has no coding index, so add a coding benchmark before trusting these numbers for code routing.
- Claude Opus 5 isn't on the page.
- The leaderboard shows no date, so refresh the table at least monthly.

What the numbers say:

- Sol and Sonnet are close on index (57 vs 55), but Sol costs about a tenth as much per task.
- Terra gets 51 for under $1 per task.
- Haiku 5.5 is the cheapest Claude model at 37, and the cheapest option for routine coding work.
- Luna is the floor (28), good only for trivial work.
- Opus 5.5 has the highest Claude score (59) at about $10 per task.

## Routing rules

The result is a proposal. For orchestrated work, put it to the user for confirmation as part of the line-up in `thread-orchestrator` ("Model choice: propose, then confirm"), reviewers included. What the user confirms there overrides the rules below.

1. Classify the task.
   - Tier 1, lookup or small change: under about 50 lines, one file, clear spec.
   - Tier 2, routine coding: a feature or bug fix with a clear repro, a few files, tests.
   - Tier 3, hard: a multi-file refactor, an unclear bug, or a design decision.
2. Pick the model.
   - Tier 1: `claude-haiku-5-5` (low or medium), or `gpt-6-luna`.
   - Tier 2: `claude-haiku-5-5` (medium) by default, or `gpt-6.1-terra`.
   - Tier 3: `gpt-6.2-sol` (high) or `claude-sonnet-5-5` (high). Use `claude-opus-5-5` (high) only if both of those fail.
3. Balance the two plans. Tier 1 and Tier 2 work can go to either plan, so send it to the plan that is furthest behind its target share:
   - Work the share out from the last 7 days of threads across every linked T3 environment. Both plans are shared by all of them.
   - Compare each plan's actual share with its target share in `quota.md`.
   - Send the task to the plan with the larger gap (target minus actual). If the gap is under 5 points, send it to the plan with more headroom.
   - Tier 3 goes to whichever plan has the model it needs, and skips this rule.
4. Review production code by tier (owner, 2026-12-28). Changes to bidding or sale timing, money, auth, or schema and data migrations get an Opus review before they merge, whichever model wrote them. Everything else gets a Sonnet review. The review is read-only and reports findings; the author fixes them, and one recheck of the fix commits runs on Sonnet, not Opus. At most 2 review rounds per PR (see `thread-orchestrator`, "Review tiers").
5. Escalate once. If a model fails twice (tests keep failing, or the approach is wrong), move up one tier. If that also fails, stop and report to the user.
6. Scheduled tasks default to Sonnet for their own reviews and subagents, with Opus only under the rule above.

## Quota

T3 doesn't expose plan usage. `t3_environment_read` only reports machine load, and `orchestrator_capabilities` only lists models and options. Read the headroom and target split from `quota.md` in this folder, which the user updates by hand.

`quota.md` is per user and per machine. It is not committed to the repo. Start from `quota.example.md`.

Balancing uses two signals:

- **Work share.** Count threads from the last 7 days in every linked environment with `t3_thread_list`, grouped by provider. Weight each thread by its model. Placeholder weights until they're calibrated against each plan's usage meter: Haiku 1, Sonnet 3, Opus 6, Luna 1, Terra 2, Sol 4. Opus reviews are the heaviest Claude spend, so keep that weight high. Recalibrate once a week.
- **Headroom.** If a plan is above 80% used, route only to the other plan, unless the task needs a model only that plan has.

If the headroom or target values are unknown, use the Tier 2 defaults and split work evenly by work share.

## Delegating

Use `delegate_task` with the provider instance id and model from the lists above. Set effort in `target.options`.
