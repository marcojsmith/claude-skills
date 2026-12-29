# Baseline: 2026-12-21 to 2026-12-27 (weekly review 3)

Scope: ~103 top-level threads (98 AgriBid, 1 Bluffmap, 2 scratch, 2 ticket-lynx) + est. 110+ subagents (enumeration partial).
Gap: no review for 12-14..20 (the 12-21 scheduled run created no thread). Previous baseline: 12-07..13, ~39k units.
Report: scratch/2026-12-28-scheduled-weekly-run-load-the-f12c0b67/thread-review-2026-w52.html (local; Artifact unavailable).

## Numbers
Weights: Haiku 1, Sonnet 3, Sol 3, Terra 3, Opus 5.
| Model | Threads | Items | Weighted |
|---|---|---|---|
| Sonnet 5.6 top-level | 89 | 12,514 | 37.5k |
| Opus 5.6 top-level | 10 | 2,373 | 11.9k |
| Opus subagents (est.) | ~83 | ~1,900 | ~9.5k |
| Sol 6.2 | 3 | 2,967 | 8.9k |
| Terra subagents (est.) | ~24 | ~2,400 | ~7.2k |
Total ~75k units, ~22k items. Opus ~29% of units. Haiku ~0 (was 55% of items).

- ~108 PRs linked by coordinators. Workers Sonnet 5.6, 15-60 min, mostly 1-3 review rounds.
- Coordinators: Sol 10x b62f 1,938 items / 249 runs (no handoff); perf coord 2 03cd 693 (Opus, titled Sonnet); platform coord 2 629e 634. Handed off: 1413 at 473, f90d at 540, 2b34 at ~540.
- Reviews: 40/40 sampled on Opus. Opus 5.6 11 real bugs / 33 = 0.067 per cost unit (was 0.19). 1 "nothing found"; 86% of findings nits/docs/tests.
- Opus passes per PR: 638 6, 639 6+, 636 4, 640 4, 644 3+.
- Failures: 0 failed; 1 interrupted (429); 2 Opus subagents stuck "starting" 12h+ under b62f (open at review time). 429s hit >= 6 threads.
- Version/ADR/changelog collisions: >= 5 pairs (0.91.33, ADR 0066, ADR 0045, 0.82.1, changelog #520/#568).
- Scheduled: mutation every 14 d (done); TL perf Thu, duplicate run 12-23 (Sol + Sonnet); AgriBid weekly unlinked issue ran on Opus.

## Status of 2026-12-14 proposals
1. Quota-aware routing: applied 12-14, replaced by owner-confirmed line-ups (12-14, 12-23).
2. Small-diff reviews off Opus: NOT followed (owner chose Opus reviews).
3. Coordinator handoff 600: partial (3 handed off, 3 exceeded).
4. End turn while waiting: same (~40% status-only messages in b62f).
5. Retry-once-then-close: not done (stuck "starting" subagents).
6. Brief template: no visible effect (env status, autosave, copy gaps).
7. Rename on fallback: not done (03cd, 65b1).
8. tv-verify: done. 9. Mutation 2-weekly + TL perf slot: done.

## Proposed 2026-12-28 (owner approved 12-29; applied: skills 4168ec7, schedules updated, digest scheduled; 4/9/10/12 in AgriBid worker PRs)
1. Review tiers: Opus first review only for bidding/money/auth/migrations; rechecks and docs to Sonnet/Terra; cap 2 rounds.
2. Handoff launch passes the model explicitly; verify the launched model.
3. Scheduled tasks default to Sonnet; drop duplicate TL perf run.
4. AgriBid version/ADR allocation at merge, changelog fragments, CI check.
5. Watchdog: fail "starting" > 10 min, relaunch once on another model; 429 backoff.
6. Machine lock for heavy audits/load tests.
7. Keep worktrees until their PR settles.
8. wp-brief: backend status, autosave semantics, copy decisions, fetch origin/main.
9. Real-backend harness as a project script for query/index changes.
10. AgriBid docs/standing-decisions.md (routing aliases, merge, prod read-only, test users).
11. Daily Haiku decision digest across coordinators.
12. Worktree bootstrap script (deps, .gitattributes, backup); fix flaky #514.
Owner decisions: --admin merge only after green review; fix the weekly review schedule (fresh session); archive Shortlisted 331e.

## Open findings to re-check
- Opus review volume and round count per PR.
- Coordinators over 600 items; status-only waiting posts.
- Title/model mismatches on handoff launches.
- Sale-boundary bidding bugs (635, 636, 638, 642, 643, #520, #580).
- Spec gaps (env status, autosave, copy) causing rework.
- Owner repeating routing/merge rules across threads.
- Coordinator doing worker work (prod checks, secrets, deps).
- Version/changelog collisions.
- 12-29: Codex gpt-6.2-sol unsupported on the ChatGPT account (only Luna listed); Sol coordinator b62f dead, #639/#644 moved to platform coord 3.
