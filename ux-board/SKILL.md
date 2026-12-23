---
name: ux-board
description: Convene the UX & Retention Executive Board, a chair (Claude Opus) and three board members (Claude Haiku), each in its own T3 thread, to review a UI and give constructive, evidence-based criticism against industry standards and best practice, focused on user experience and user retention. The members review on their own first, then debate as a board, and only then give one agreed verdict. Haiku staff agents do the grunt work (screenshots, web and code research, compiling notes). The chair scores each seat after every session and can reassign a seat's model. Use when the user says "ux board", "convene the board", "board review", "executive review of this UI", "review this UI for retention", or asks for a multi-model UX / retention critique of a screen, flow, app or site.
argument-hint: <what to review: URL, screenshots, repo path or flow> [goal / audience]
---

# UX & Retention Executive Board

A marketing executive board that reviews UI for **user experience and user retention**. The board talks among itself first and gives feedback only after that. Its criticism is constructive: every finding names the evidence, the standard it breaks, the impact on users or retention, and a concrete fix.

## The board

Every seat is its own top-level T3 thread, so each member keeps its context across the rounds of a session: its round-1 reasoning, the research answers sent back to it, and the debate.

| Seat | Who | Model (`modelSelection`) | Lens |
|---|---|---|---|
| **Chair** | Chief Experience Officer | Claude Opus: `{instanceId:"claudeAgent", model:"claude-opus-5-5", options:[{id:"effort",value:"high"}]}` | Runs the agenda, directs the staff, challenges weak claims, settles disputes, writes the final verdict. Does not file findings of its own in round 1. |
| **Member A** | VP UX & Accessibility | Claude Haiku: `{instanceId:"claudeAgent", model:"claude-haiku-5-5", options:[{id:"effort",value:"high"}]}` | Usability heuristics, accessibility, information architecture, interaction design, content and microcopy, error and empty states |
| **Member B** | VP Growth & Retention | Claude Haiku: `{instanceId:"claudeAgent", model:"claude-haiku-5-5", options:[{id:"effort",value:"high"}]}` | Activation, time-to-value, onboarding, habit loops, re-engagement, churn risk, ethical persuasion |
| **Member C** | VP Brand & Conversion | Claude Haiku: `{instanceId:"claudeAgent", model:"claude-haiku-5-5", options:[{id:"effort",value:"high"}]}` | First impression, value proposition clarity, trust signals, visual hierarchy, CTAs, pricing and paywalls, perceived performance |

**Reasoning effort is capped at `high` for every seat and every model.** Never use `xhigh`, `max` or `ultra`, even if a seat is struggling: reassign the seat instead (step 6).

All seats run on Claude since 2026-12-08 (owner: no Codex; the all-Haiku AgriBid session scored 4.2 to 4.8 per seat, level with the Opus and Astra sessions, at a fraction of the cost). Haiku members make more accuracy slips (invented labels, misread sources), so the chair checks every Critical and High finding against the evidence before ruling. A seat on probation moves to Sonnet first, then Opus (step 6). Codex seats return only if the owner asks; check Codex quota before seating one, because on 2026-12-05 both Astra seats hit the usage limit in two sessions running. If the user asks for a different line-up for one run (for example the chair counted as one of the three, or other models), use it for that run and say so. Permanent changes to the line-up are made by the chair through the performance review in step 6.

**This table is the live roster.** The chair may edit it (see step 6). Every seat's history is in [references/performance-log.md](references/performance-log.md).

Standards every member applies are in [references/standards.md](references/standards.md). The report format is in [references/report-template.md](references/report-template.md).

### Thread lifetime

Member threads live for **one session**. A new review gets new member threads, because a reviewer that carries an old conversation leans toward its earlier verdicts and its context keeps growing. What carries between sessions is the roster and the performance log. Exception: when the user asks for a re-review of the same product after fixes ("re-convene the board on X"), the chair may reuse that session's member threads so that each member can check its own earlier findings.

## Support staff: Haiku agents do the grunt work

The chair and the three members are the **brains** of the board: they judge, debate and rule. They do not take screenshots, browse, search code or copy notes from one file to another. That work goes to **Haiku staff agents**, started by the chair inside the chair thread with the native `Agent` tool (`model:"haiku"`, `run_in_background:false`). Start independent staff agents in parallel in one message.

| Staff job | When | Output |
|---|---|---|
| **Evidence capture**: drive chrome-devtools, screenshot each screen at 390×844 and 1440×900, walk the flow, trigger empty, error and loading states, run Lighthouse | Step 1 | Numbered PNGs + `evidence/INDEX.md` + `evidence/lighthouse.md` |
| **Code survey**: find the routes, components, copy strings, analytics events, onboarding and notification logic behind the screens | Step 1, when a repo is available | `evidence/code-notes.md` with file:line references |
| **Web research**: current guidelines, platform rules, competitor patterns, published benchmarks (for example typical onboarding completion rates) | Step 1 (context pack) and whenever a member sends research requests | `research/<topic>.md` or `research/req-<seat><n>.md`, every claim with a source URL |
| **Note compiling**: merge the round files into one digest (findings side by side, duplicates grouped, endorse and challenge counts) | After round 1 and after round 2 | `digest-r1.md`, `digest-r2.md` |
| **Report drafting**: fill the report template from the chair's ruling, embed screenshots, check that every evidence path exists | Step 5 | Draft `BOARD-REPORT.md` |

Staff rules:
- Staff record facts and sources. They never rate severity or recommend fixes; that is the brains' job.
- Each staff brief names the exact output file and format. The chair spot-checks staff output (opens 2–3 screenshots, follows 1–2 sources) before passing it to the board.
- If a staff agent fails or returns junk twice, the chair does that one job itself and notes it in the performance log.
- Members do not start agents, browse or search code themselves, including Member A even though Claude threads could. Every member asks for it the same way: its output ends with **Research requests** (at most 3 questions). The chair runs them through Haiku staff and **sends the answers back to that member's thread** with `t3_thread_send`.

## Two modes

- **Convene** (the default, in whatever thread the user invoked this from): launch the chair thread and hand over. Do not review the UI yourself.
- **Chair** (inside the chair thread, when the prompt starts with `ux-board chair`): run the board meeting below.

Load the T3 tools with ToolSearch before using them: `t3_thread_launch`, `t3_thread_send`, `t3_thread_wait`, `t3_thread_read`, `t3_thread_organize`, `orchestrator_capabilities`, `html_preview`, `html_render`, plus the chrome-devtools tools for the staff.

---

## Convene mode

1. **Collect the brief.** You need: *what* to review (URL, local dev server, screenshot paths, repo path, Figma export), *who* the users are, *the business goal* (for example trial-to-paid, day-7 retention, checkout completion) and *scope* (the whole product, one flow, one screen). Ask only for what is missing and cannot be inferred. If the user gave nothing beyond a URL, use the defaults: audience "first-time visitor", goal "activation and day-7 retention".
2. **Launch the chair** with `t3_thread_launch`:
   - `title`: `UX Board: <subject>`
   - `modelSelection`: the chair's entry in the board table
   - `runtimeMode`: `full-access`
   - no `workspaceStrategy` (the review is read-only, so it runs in the project root with no worktree)
   - `message`: `ux-board chair` followed by the full brief, the absolute paths of any attachments or screenshots, and `Report back to thread <this thread id> when done.`
3. Reply to the user with the chair thread's `link` and one line saying the board is in session. Then stop: the chair thread does the work.

---

## Chair mode: the board meeting

You are the Chair. Be rigorous and fair, and do not let the board pile on with opinion. Each step has a gate.

**Talking to members:** send with `t3_thread_send` to the member's thread, then wait with `t3_thread_wait` (`timeoutMs: 45000`). On a timeout with a `next`, follow it and end your turn; the harness wakes you when the member finishes. Do not poll in a loop or sleep. Read the member's round file from disk, not just its chat reply.

### 0. Read the roster

Read the board table above and the latest entries in [references/performance-log.md](references/performance-log.md). Use the current model for each seat, and note any seat that is on probation. Call `orchestrator_capabilities` once to confirm that each seat's model is available. If one is not, use the best available candidate (step 6) for this session and say so.

### 1. Prepare the evidence pack (Haiku staff, chair directs)

Every member must judge the *same* evidence. The chair plans the capture and checks it; Haiku staff do it.

- Create the folder `<scratchpad>/ux-board-<slug>/` with `evidence/`, `research/`, `round1/` and `round2/` inside it. Member threads run in other workspaces, so always give them **absolute** paths.
- If the app is a repo with no running server, start it first (`run` skill) so the staff can reach it. If that fails, the code survey becomes the main evidence; say so in the report.
- Start these staff agents in parallel:
  - **Evidence capture**: give it the URL, the screen list or flow, both viewports, the states to trigger, the file naming (`01-landing-mobile.png` …), and the INDEX.md format (one line per file: screen, viewport, state, user intent), plus Lighthouse (accessibility + performance) on the key pages. If only screenshots were given, it copies them in and numbers them in flow order.
  - **Code survey** (when there is a repo).
  - **Web research context pack**: the product category, 2–3 leading competitors' patterns for the same flow, and any benchmarks relevant to the stated goal.
- Check the result: open a few screenshots, confirm that INDEX.md covers the scope and add the brief (audience, goal, scope) at its top.

Gate: INDEX.md lists every in-scope screen. Tell the user in one line what was captured, then open the session.

### 2. Round 1: independent review (blind)

**Seat the board:** launch the three member threads in one turn with `t3_thread_launch`, so that nobody sees anyone else's work:
- `title`: `UX Board <seat>: <subject>` (for example `UX Board B Growth: Checkout`)
- `modelSelection`: the seat's entry in the board table
- `runtimeMode`: `full-access`, no `workspaceStrategy`
- `message`: the round-1 brief below

The round-1 brief is self-contained (a member thread does not share your context) and contains:
1. The seat and lens from the board table, and the instruction: "You are a senior executive on a UX & Retention board, known for candid, constructive critique. Judge against industry standards, not taste. This thread is your seat for the whole session: the chair will send you research answers and later rounds here."
2. The brief (audience, goal, scope) and the absolute paths to `evidence/` and `research/` (tell them to open INDEX.md, every PNG, code-notes.md and the research pack).
3. The working rules: read-only (change no code, make no commits); write only to `<abs>/round1/<seat>.md` and later `<abs>/round2/<seat>.md`; do not browse, search code or start agents; anything else you need goes under **Research requests**.
4. The full text of [references/standards.md](references/standards.md), pasted in (members cannot read the skill folder reliably).
5. The required output, as Markdown written to `round1/<seat>.md`, with a short summary as the reply:
   - **Top 3 strengths** (what to keep, with evidence)
   - **Findings**, each with: ID (`A1`, `B1` …), title, screen/evidence file, standard or principle broken, user impact, **retention impact** (which stage: acquisition, activation, engagement, retention or resurrection, and why), severity (`Critical` / `High` / `Medium` / `Low`, rubric in the standards), confidence (High / Med / Low), recommended fix (specific enough to build), and how to measure it (metric or test)
   - **The one thing to fix first** and why
   - **Research requests** (at most 3, optional): exact questions for the staff, with the finding IDs they would confirm or kill
6. Limits: at most 12 findings, ranked; no finding without an evidence file reference; a guess about user behaviour must be marked as an assumption.

**Research loop (one per round):** as each member finishes, run its research requests through Haiku staff (merge duplicates across members; at most 6 staff agents per round). Send each member *its own* answers by `t3_thread_send`: "Here are the answers to your research requests (files: …). Update `round1/<seat>.md` in place: confirm, revise, re-grade or withdraw the affected findings, and add a short **Changes after research** section." Members with no requests skip this.

Gate: all three round-1 files exist, research answers have been folded in, and no member has seen another member's work. If a member fails, send it one retry in the same thread. If it fails again, reassign the seat for the rest of the session (step 6): launch a new thread with the new model and the same brief. If the replacement also fails, continue with two members and record the missing seat in the report.

Then a Haiku note compiler writes `digest-r1.md` from the three final round-1 files.

### 3. Round 2: board deliberation (cross-examination)

Send each member, **in its existing thread**, the absolute paths of the other two members' round-1 files and `digest-r1.md`. The member still has its own round-1 reasoning and research in context, so the message only needs the new material and the task. Each member must answer:
- **Endorse**: findings from colleagues it agrees with, plus any added evidence.
- **Challenge**: findings it disputes, with the reason (wrong standard, not supported by the evidence, wrong severity, or a fix that would hurt another metric such as retention against conversion).
- **Missed**: up to 3 new findings that round 1 missed, in the same format.
- **Revised top priority** for the product, after reading everyone.
- **Research requests** (at most 2, optional): only to settle a challenge.

Each member writes its answer to `round2/<seat>.md`. Run one research loop as in round 1, with the answers going back to the member who asked; it updates `round2/<seat>.md`. Then a Haiku note compiler writes `digest-r2.md` (for each finding: who endorsed it, who challenged it and why, and the new findings).

### 4. Chair's ruling (consensus)

Read the two digests, then go back to the original round files wherever a finding is contested or the digest looks thin (digests are a convenience, not the record). Then:
1. **Merge duplicates** into board findings (`UX-01` …), crediting the seats that raised each one.
2. **Settle each finding:**
   - *Consensus*: two or more members agree and nobody challenges with evidence.
   - *Majority*: two agree and one dissents; keep it and record the dissent in one line.
   - *Contested*: an even split, or the challenge is evidence-backed. The chair rules, and checks the evidence itself before ruling (looks at the screenshot, the DOM or the Lighthouse output).
   - *Dropped*: not supported by the evidence. List these briefly in an appendix so the user can see they were considered.
3. **Calibrate severity** with the rubric in the standards, not by who argued hardest.
4. **Check the tone**: every finding must be constructive (observation → impact → fix). Rewrite anything that reads as a put-down.
5. **Rank** by (retention impact × severity) ÷ effort, and pick the **Top 5 board priorities**.
6. Optional third round: if a Critical or High finding is still contested and the evidence cannot settle it, send the two disagreeing members each other's argument in their threads, and ask for a final position in at most 150 words. Hold at most one such round.

### 5. Deliver the verdict

1. Give a Haiku report drafter the ruling (board findings, statuses, severities, Top 5, scores) and [references/report-template.md](references/report-template.md); it writes `<scratchpad>/ux-board-<slug>/BOARD-REPORT.md` with screenshots embedded where they prove a point. The chair then edits the draft: the verdict, the scorecard rationale and the deliberation notes are the chair's own words.
2. Render the scorecard and Top 5 with `html_preview` and then `html_render` so the user can see them in the thread (load the `design-director` skill first; keep the page small).
3. Send each member a closing note in its thread ("Session closed. The board's ruling is in <path>.") so that its thread records the outcome. Then settle the member threads with `t3_thread_organize` (`action:"settle"`).
4. Final reply in the chair thread: the overall verdict (2–3 sentences), the scorecard, the Top 5 priorities (one line each, with the fix), notable dissent, the member thread links, and the absolute path to the full report.
5. If the brief named an origin thread, send it a short summary and the report path with `t3_thread_send`.

### 6. Performance review and reassignment (after every session)

The chair is accountable for the board's quality and may **change which model holds a seat** (including staff) by editing this skill.

**Score each seat 1–5** on:
- **Valid unique findings**: findings that survived the ruling and that nobody else raised
- **Accuracy**: no claims that contradict the evidence and no invented standards (each one costs a point; a fabricated piece of evidence means a score of 1)
- **Lens discipline**: stayed in its role and did not wander into other seats' lenses
- **Deliberation quality**: challenges backed by evidence, changes its mind when shown to be wrong, and uses research answers well
- **Brief compliance**: format, limits, and evidence references on every finding

Add a row to [references/performance-log.md](references/performance-log.md): date, subject, seat, model, the five scores, average, and a one-line note. Also log staff problems (for example "Haiku capture missed the error states twice").

**Reassignment rules:**
- **Probation**: a seat averages below 3.0 in one session. Mark it in the log.
- **Reassign**: a seat on probation averages below 3.0 again, or any seat fabricates evidence, or fails twice in one session. Move the seat to the best-fitting candidate model, from either provider.
- **Staff**: if Haiku keeps failing at a staff job, move that job to Sonnet (`model:"sonnet"`). Do not move staff work onto Opus or Astra; brains stay brains.
- **Moves between Claude and Codex are allowed in both directions.** A Claude seat can go to a Codex model and a Codex seat to a Claude model. Pick whichever candidate fits the failure best, for example a seat that keeps missing accessibility issues may do better on Claude, and one that is weak on growth benchmarks may do better on Codex. Check the log for how each model did in other seats.
- **Claude only by default** (owner, 2026-12-08). Move a seat to a Codex model only if the owner has allowed Codex for this run, and check Codex quota first.
- **Never raise reasoning effort above `high` to fix a seat.** Change the model instead.

**Candidate models** (check that they are available with `orchestrator_capabilities` before switching; any seat can take any candidate; all at `high`):

| Model | Provider | `modelSelection` | Notes |
|---|---|---|---|
| Claude Opus 5.5 | Claude | `{instanceId:"claudeAgent", model:"claude-opus-5-5", options:[{id:"effort",value:"high"}]}` | Strongest Claude judge |
| Claude Haiku 5.5 | Claude | `{instanceId:"claudeAgent", model:"claude-haiku-5-5", options:[{id:"effort",value:"high"}]}` | Default member since 2026-12-08; cheapest; chair must verify its Critical/High claims |
| Claude Sonnet 5.5 | Claude | `{instanceId:"claudeAgent", model:"claude-sonnet-5-5", options:[{id:"effort",value:"high"}]}` | Cheaper Claude option; good for UI critique |
| GPT-6.2 Astra | Codex | `{instanceId:"codex", model:"gpt-6.2-astra", options:[{id:"reasoningEffort",value:"high"}]}` | Codex flagship |
| GPT-6.2 Sol | Codex | `{instanceId:"codex", model:"gpt-6.2-sol", options:[{id:"reasoningEffort",value:"high"}]}` | Strong reviewer, cheaper than Astra |

Default order when nothing in the log points elsewhere: Haiku → Sonnet → Opus. Astra and Sol only with the owner's OK for that run.

- The chair seat is not reassigned by the chair. If the user is unhappy with the chair, they change it.

**To reassign:**
1. Edit the seat's model in the board table in this file. Update the line-up in the frontmatter `description` and in the report template's **Board:** line so they match. Add a log row: `REASSIGNED <seat>: <old> → <new>, reason`.
2. Commit and push only the skill's files: `git -C ~/claude-skills pull --rebase --autostash && git -C ~/claude-skills add ux-board && git -C ~/claude-skills commit -m "ux-board: reassign <seat> to <model>" && git -C ~/claude-skills push`. Stage nothing outside `ux-board/`.
3. Tell the user in the final reply which seat changed and why.

A reassignment during a session (after a seat fails twice) takes effect right away: settle the failed member's thread, launch a new thread for the seat with the new model, and give it the round-1 brief plus any files that round has produced. Record and commit it as above.

## Rules

- **The board deliberates before it gives feedback.** Never show the user raw round-1 findings as the board's view.
- **Evidence or it did not happen.** Every finding cites a screenshot, a DOM fact, a Lighthouse metric or a line of copy.
- **Constructive by default.** Lead with what works. Every criticism comes with a buildable fix and a way to measure it.
- **Ethical retention only.** Never recommend dark patterns (confirmshaming, roach-motel cancellation, fake scarcity, hidden costs, forced continuity, nagging). Flag any that already exist as Critical.
- **Read-only.** The board does not change the product's code. Offer to hand the Top 5 to `design-to-ship` or `full-send` afterwards.
- **Keep cost in line.** Three member threads per session, two rounds, and at most one research loop per round. Reasoning effort is never above `high`. Grunt work goes to Haiku staff, never to the brains.
- **The skill can change only in this way.** The chair edits the board table, the candidate models table and the performance log. Changes to the process itself (the rounds or the rules) need the user's approval.
