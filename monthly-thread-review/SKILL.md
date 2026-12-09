---
name: monthly-thread-review
description: Audit the owner's T3 Code threads for a period (default the previous 7 days, Monday to Sunday) and report where process, efficiency, value, cost and leverage can improve, compared with the previous review's findings. Haiku agents read the threads; the coordinator synthesises. Use when the user says "weekly thread review", "monthly thread review", "review my threads", "audit my threads", "where am I wasting tokens", or when the weekly scheduled run fires.
argument-hint: [period, e.g. "last week", "2026-12" or "last 2 weeks"]
---

# Thread review (weekly)

Find where the owner's agent work wastes money, time or attention, and what to change. Evidence over opinion: every finding cites a thread and a number or quote.

You run on Sonnet (or whatever the session runs on). Reading goes to **Haiku `Explore` agents** (`model:"haiku"`, `run_in_background:false`), one per batch, started in parallel in one message. Do not read transcripts yourself beyond spot checks.

## 0. Period

A scheduled run reviews the previous 7 days (Monday 00:00 to Sunday 23:59, local time). A manual run uses the period the user gives, default the same. A week is small: if fewer than 10 top-level threads ran in it, keep the report short (what changed against the baseline, at most 5 findings) and use at most 2 investigator agents.

## 1. Collect thread metadata (you, ~5 tool calls)

1. `t3_thread_list` with `allProjects:true`, `limit:100`, paging with `cursor` until `updatedAt` is before the period start. Results are large and get saved to a file; parse them with `python` in Bash, never read them into context.
2. Keep threads created or updated in the period. Save a compact JSON (`threadId, projectId, title, status, model, parentThreadId, relationshipToParent, itemCount, createdAt, updatedAt, pullRequestCount`) to the scratchpad.
3. Print the aggregates: threads per model and status, items per model (the cost proxy: threads carry no token counts), top-level vs subagent, threads per day, failed threads, the 10 largest threads.
4. Write one batch file per project (top-level threads, each with its subagents indented under it), plus one cross-cutting file: every review subagent, every failed thread, and the small projects. Map project ids to names with `t3_project_list`.
5. Read `references/baseline.md` (the previous review's findings and numbers).
6. Also list scheduled tasks per project (`list_scheduled_tasks`) with their cadence and last status.

## 2. Investigate (Haiku agents, in parallel)

One `Explore` agent per batch file, `model:"haiku"`. Use the prompt in [references/investigator-prompt.md](references/investigator-prompt.md), filling in the batch file path and a 2-line description of the project. The cross-cutting agent gets the reviewer and failure variant in the same file.

## 3. Synthesise

Check the agents' biggest claims yourself (open 2 or 3 cited threads with `t3_thread_read`, `view:"messages"`, small limits). Then write the report:

- **Data limits:** what was read, what was not, that cost is proxied by model and item count.
- **Where the money goes:** a table of model, threads, items and the main use.
- **Versus the previous review:** for each baseline finding, whether it is fixed, better, the same or worse, with the number. This is the point of running every week.
- Then sections: **Save cost**, **Efficiency**, **Same effort, more value**, **Get more done**. Each item: what is happening, evidence, a concrete change (a skill edit, a script, a schedule change, a project rule).
- Owner decisions: only where the change needs one, with a recommendation.

Publish the report as an Artifact (the owner may share it) and give the key points in chat.

## 4. Record

Rewrite `references/baseline.md` with this period's numbers and open findings (keep it under 80 lines), commit it in `~/claude-skills` (`git pull --rebase --autostash`, stage only this skill's folder, commit, push).

Do not change other skills, projects or schedules in a scheduled run: propose the changes in the report and let the owner approve them.
