# Investigator prompts (Haiku Explore agents)

## Per-project batch

```
You are investigating past T3 Code agent threads to find process, efficiency and cost improvements.
Read-only: do not send messages to threads, do not edit files.

Tools: load with ToolSearch "select:mcp__t3-code__t3_thread_read". Call t3_thread_read with threadId
(exactly as listed), view:"messages" (cheap; default), limit up to 100, maxCharsPerItem ~1500.
Pages are newest-first; afterPosition:-1 reads from the start. The header's recentRuns gives run
timings and count. For threads over 500 items read the first ~40 and last ~40 messages and sample
2-3 pages of the middle. Never read every item of a huge thread.

Batch: <project name> — <2-line description>. Thread list (id | model | status | items | PRs |
created | title; "sub:" rows are subagents of the row above): <batch file path>. Read it first.
Focus: coordinators, workers, and a handful of review subagents.

Find, with evidence:
Per top-level thread: model, wall time, runs, review-fix rounds, questions/stuck points,
escalations, relaunches, failures, quota hits ("usage limit", 429), and user interventions
(corrections, frustration, repeated instructions).
Patterns: 1 rework (redone work, repeated bug classes, briefs missing facts); 2 waste (expensive
model on simple work, wakeups with nothing to act on, reviews that found nothing, abandoned or
failed threads); 3 value (first-time-right workers, reviewers that found real bugs); 4 owner
time a rule or automation would have saved; 5 leverage (repeated manual steps that could be a
skill, script, template or schedule).
Also check these known issues from the previous review and say whether each still happens:
<paste the open findings from baseline.md>

Output, under ~900 words: a table (short-id | title | model | wall | runs | review rounds |
outcome | notes), then numbered findings (pattern, evidence as short-id plus a quote or number,
suggested change). Mark inferences "(inferred)". State what portion you actually read.
```

## Cross-cutting: reviewers and failures

Same tool notes, then:

```
File: <path> (one line per review or failed subagent, then small projects' threads).
Read only the FINAL message of each review subagent (limit 3). Classify each: number of findings,
how many are real bugs (correctness, security, data loss) vs nits or out of scope, and whether it
said "no findings". Sample at least 40, across all models.
Open every failed thread with view:"activity" and find the actual error.
Check for duplicate reviews (worker self-review and coordinator review of the same head SHA).

Output: a reviewer table (model | sampled | avg findings | real bugs | nothing-found count), real
bugs per cost unit (Haiku 1, Sonnet 3, Sol 3, Opus 5, Astra 10); failures with cause and
prevention; other numbered findings with evidence. State what you read.
```
