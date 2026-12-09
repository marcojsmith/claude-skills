# Baseline: 2026-12-01 to 2026-12-09 (first review)

Scope: 299 threads (~100 top-level, 198 subagents) across AgriBid, Shortlisted, Ticket Lynx, JarGuardians, scratch.

## Numbers
| Model | Threads | Items |
|---|---|---|
| Opus | 116 (~90 reviewer subagents) | 13.5k |
| Haiku | 94 | 11.0k |
| Sonnet | 35 | 3.2k |
| Sol / Astra | 27 / 23 | 3.1k / 1.0k |

- Largest coordinators: AgriBid `fe3b` 3,503 items / 408 runs (Opus, open since Nov 20); Shortlisted `331e` 1,973 items (Opus).
- Coordinator wakeups with nothing to act on: ~8 of 25 December runs on `fe3b` (Vercel bot comments).
- Failed threads: 7, all Codex usage limit or worktree provisioning.
- Opus self-reviews on small Haiku PRs: ~10 in the Maconomy series, almost all "no defects" or nits.
- Unlinked-issue nightly: 6 of 8 runs opened no PR.

## Changes made on 2026-12-09 (check their effect)
1. Coordinators on Sonnet, fresh per phase (~600 items).
2. No `watch_pull_request` from coordinators; `merge-when-ready.sh` instead.
3. Review tiers: standard = Sonnet, crucial = Opus (+ Astra if security-sensitive); Opus plan reviews.
4. No routine Codex; Astra only for art and security reviews; quota check before fan-out.
5. Worktree setup script on AgriBid, Shortlisted, Ticket Lynx (env file + bun install).
6. Ticket Lynx: full check cached so pre-push skips a passed tree.
7. Brief template with decisions made / not to make, checked references, real sample data.
8. UX board members on Haiku.
9. Unlinked-issue task weekly (Saturday).

## Open findings to re-check
- Owner repeating rules (model routing, "no client names in prompts").
- Silent model swaps (title says one model, another ran).
- Recurring bug classes: paid AI calls (Shortlisted), version bumps (Ticket Lynx MCPB), shared layouts (AgriBid).
- Spec gaps causing rework (Maconomy P1b/P1c).
- Worker product decisions made without asking (N1 quiet hours).
- Coordinator doing worker work.
