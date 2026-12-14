# Baseline: 2026-12-07 to 2026-12-13 (weekly review 2)

Scope: 195 threads (75 top-level, 120 subagents) across AgriBid, Shortlisted, Ticket Lynx, Xiaomi2.0 (new 12-12), scratch.
Previous: 2026-12-01..09, 299 threads, ~107k weighted units, Opus 42% of items.

## Numbers (new work: threads created in period + growth of carried-over coordinators)
Weights: Haiku 1, Sonnet 3, Sol 3, Terra 3, Opus 5, Astra 10.
| Model | New threads | Items | Weighted |
|---|---|---|---|
| Haiku | 72 | 9,940 | 9.9k |
| Sol | 21 + fe3b | ~4,230 | 12.7k |
| Opus | 55 (48 reviews) | 2,640 | 13.2k |
| Terra | 2 | 618 | 1.9k |
| Sonnet | 13 | 489 | 1.5k |
| Astra | 2 (both failed) | 8 | 0.1k |
Total ~39k units; Opus 15% of items, Haiku 55%.

- Coordinators: AgriBid `fe3b` 4,860 items / 455 runs (was 3,503 / 408), now on Sol. Xiaomi `bd05` 1,251 items in 21 h on Sol. Shortlisted `331e` 1,973 (Opus).
- Reviews: 71 (Opus 48, Sol 13, Sonnet 6, Astra 2). Real bugs/cost unit: Sol 0.67, Sonnet 0.27, Opus 0.19. 11 of 27 sampled Opus reviews found nothing.
- Later re-check rounds found real bugs in 5 of 7 multi-round chains.
- Failed: 5 (3 usage limit, 1 connection, 1 stale worktree failure from 11-29).
- Waiting posts: ~18 "still waiting" from fe3b in 54 min on 12-11.
- Title/model mismatches: 5.
- TL perf review last status failed (5-hour limit); mutation run 100% twice, no action.

## Status of 2026-12-09 changes
1. Coordinators Sonnet + fresh per phase: NOT followed (0 Sonnet coordinators).
2. merge-when-ready.sh: better (first real merge), polling persists.
3. Review tiers: NOT followed (Opus on small diffs).
4. No routine Codex: NOT followed; owner asked for Codex because Claude quota low.
5. Worktree setup: fixed. 6. TL check cache: in progress (PR #685).
7. Brief template: no visible effect. 8. UX board Haiku seats: fixed. 9. Unlinked-issue weekly: fixed.

## Proposed 2026-12-14 (awaiting owner approval)
1. Quota-aware routing table in thread-orchestrator + model-router (Sol fallback when Claude headroom < ~40%).
2. Small-diff reviews to Sonnet/Sol; Astra only security.
3. Hard coordinator handoff at phase end or 600 items; retire fe3b.
4. Coordinators end turn while waiting; no status-only posts.
5. Retry-once-then-close for failed delegates.
6. Brief template: invariants + test matrix for money code; facts checked by dry run; docs before review; report-back as last step.
7. Rename thread on model fallback.
8. tv-verify skill (Xiaomi); CI guards for MCPB version and Shortlisted paid re-runs.
9. Mutation testing every two weeks; move TL perf review slot.

## Open findings to re-check
- Owner repeating rules (routing, report-back, client names in prompts).
- Silent model swaps.
- Recurring bug classes: paid AI calls (Shortlisted #45), MCPB version (TL #672-679), sale-boundary bidding bugs (AgriBid #478).
- Spec gaps causing rework.
- Worker product decisions without asking.
- Coordinator doing worker work (worse: fe3b, Xiaomi, Maconomy, Shortlisted chair).
