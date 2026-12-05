---
name: ux-board
description: Convene the UX & Retention Executive Board, a chair (Claude Opus) and three board members (two Codex GPT-6.2 Astra, one Claude Opus), to review a UI and give constructive, evidence-based criticism against industry standards and best practice, focused on user experience and user retention. The members review on their own first, then debate as a board, and only then give one agreed verdict. Haiku staff agents do the grunt work (screenshots, web and code research, compiling notes). The chair scores each seat after every session and can reassign a seat's model. Use when the user says "ux board", "convene the board", "board review", "executive review of this UI", "review this UI for retention", or asks for a multi-model UX / retention critique of a screen, flow, app or site.
argument-hint: <what to review: URL, screenshots, repo path or flow> [goal / audience]
---

# UX & Retention Executive Board

A marketing executive board that reviews UI for **user experience and user retention**. The board talks among itself first and gives feedback only after that. Its criticism is constructive: every finding names the evidence, the standard it breaks, the impact on users or retention, and a concrete fix.

## The board

| Seat | Who | Model | How it runs | Lens |
|---|---|---|---|---|
| **Chair** | Chief Experience Officer | Claude Opus (`claude-opus-5-5`) | Its own new top-level T3 thread | Runs the agenda, captures the evidence, challenges weak claims, settles disputes, writes the final verdict. Does not file findings of its own in round 1. |
| **Member A** | VP UX & Accessibility | Claude Opus | Native `Agent` inside the chair thread (`model:"opus"`, `run_in_background:false`) | Usability heuristics, accessibility, information architecture, interaction design, content and microcopy, error and empty states |
| **Member B** | VP Growth & Retention | Codex GPT-6.2 Astra | `delegate_task` inside the chair thread (`instanceId:"codex"`, `model:"gpt-6.2-astra"`, `reasoningEffort:"high"`) | Activation, time-to-value, onboarding, habit loops, re-engagement, churn risk, ethical persuasion |
| **Member C** | VP Brand & Conversion | Codex GPT-6.2 Astra | `delegate_task` inside the chair thread (same settings as B) | First impression, value proposition clarity, trust signals, visual hierarchy, CTAs, pricing and paywalls, perceived performance |

Mixing providers is deliberate, because Claude and Codex miss different things. Any seat can move to either provider through step 6. If the user asks for a different line-up for one run (for example the chair counted as one of the three, or other models), use it for that run and say so. Permanent changes to the line-up are made by the chair through the performance review in step 6.

**This table is the live roster.** The chair may edit it (see step 6). Every seat's history is in [references/performance-log.md](references/performance-log.md).

Standards every member applies are in [references/standards.md](references/standards.md). The report format is in [references/report-template.md](references/report-template.md).

## Support staff: Haiku agents do the grunt work

Opus and Astra are the **brains** of the board: they judge, debate and rule. They do not take screenshots, browse, search code or copy notes from one file to another. That work goes to **Haiku staff agents**, started by the chair with the native `Agent` tool (`model:"haiku"`, `run_in_background:false`). Start independent staff agents in parallel in one message.

| Staff job | When | Output |
|---|---|---|
| **Evidence capture**: drive chrome-devtools, screenshot each screen at 390×844 and 1440×900, walk the flow, trigger empty, error and loading states, run Lighthouse | Step 1 | Numbered PNGs + `evidence/INDEX.md` + `evidence/lighthouse.md` |
| **Code survey**: find the routes, components, copy strings, analytics events, onboarding and notification logic behind the screens | Step 1, when a repo is available | `evidence/code-notes.md` with file:line references |
| **Web research**: current guidelines, platform rules, competitor patterns, published benchmarks (for example typical onboarding completion rates) | Step 1 (context pack) and step 3 (members' research requests) | `research/<topic>.md`, every claim with a source URL |
| **Note compiling**: merge the round files into one digest (findings side by side, duplicates grouped, endorse and challenge counts) | After round 1 and after round 2 | `digest-r1.md`, `digest-r2.md` |
| **Report drafting**: fill the report template from the chair's ruling, embed screenshots, check that every evidence path exists | Step 5 | Draft `BOARD-REPORT.md` |

Staff rules:
- Staff record facts and sources. They never rate severity or recommend fixes; that is the brains' job.
- Each staff brief names the exact output file and format. The chair spot-checks staff output (opens 2–3 screenshots, follows 1–2 sources) before passing it to the board.
- If a staff agent fails or returns junk twice, the chair does that one job itself and notes it in the performance log.
- Codex members cannot start Haiku agents, and Member A should not use its own effort on grunt work. Members ask for it instead: each member's output ends with **Research requests** (at most 3 questions needing web or code lookup). The chair runs those through Haiku staff and attaches the answers to the next round.

## Two modes

- **Convene** (the default, in whatever thread the user invoked this from): launch the chair thread and hand over. Do not review the UI yourself.
- **Chair** (inside the chair thread, when the prompt starts with `ux-board chair`): run the board meeting below.

Load the T3 tools with ToolSearch before using them: `t3_thread_launch`, `orchestrator_capabilities`, `delegate_task`, `task_cancel`, `t3_thread_send`, `html_preview`, `html_render`, plus the chrome-devtools tools for screenshots.

---

## Convene mode

1. **Collect the brief.** You need: *what* to review (URL, local dev server, screenshot paths, repo path, Figma export), *who* the users are, *the business goal* (for example trial-to-paid, day-7 retention, checkout completion) and *scope* (the whole product, one flow, one screen). Ask only for what is missing and cannot be inferred. If the user gave nothing beyond a URL, use the defaults: audience "first-time visitor", goal "activation and day-7 retention".
2. **Launch the chair** with `t3_thread_launch`:
   - `title`: `UX Board: <subject>`
   - `modelSelection`: `{instanceId:"claudeAgent", model:"claude-opus-5-5", options:[{id:"effort",value:"high"}]}`
   - `runtimeMode`: `full-access`
   - no `workspaceStrategy` (the review is read-only, so it runs in the project root with no worktree)
   - prompt: `ux-board chair` followed by the full brief, the absolute paths of any attachments or screenshots, and `Report back to thread <this thread id> when done.`
3. Reply to the user with the chair thread's `link` and one line saying the board is in session. Then stop: the chair thread does the work.

---

## Chair mode: the board meeting

You are the Chair. Be rigorous and fair, and do not let the board pile on with opinion. Each step has a gate.

### 0. Read the roster

Read the board table above and the latest entries in [references/performance-log.md](references/performance-log.md). Use the current model for each seat, and note any seat that is on probation.

### 1. Prepare the evidence pack (Haiku staff, chair directs)

Every member must judge the *same* evidence. The chair plans the capture and checks it; Haiku staff do it.

- Create the folder `<scratchpad>/ux-board-<slug>/` with `evidence/`, `research/`, `round1/` and `round2/` inside it.
- If the app is a repo with no running server, start it first (`run` skill) so the staff can reach it. If that fails, the code survey becomes the main evidence; say so in the report.
- Start these staff agents in parallel:
  - **Evidence capture**: give it the URL, the screen list or flow, both viewports, the states to trigger, the file naming (`01-landing-mobile.png` …), and the INDEX.md format (one line per file: screen, viewport, state, user intent), plus Lighthouse (accessibility + performance) on the key pages. If only screenshots were given, it copies them in and numbers them in flow order.
  - **Code survey** (when there is a repo).
  - **Web research context pack**: the product category, 2–3 leading competitors' patterns for the same flow, and any benchmarks relevant to the stated goal.
- Check the result: open a few screenshots, confirm that INDEX.md covers the scope and add the brief (audience, goal, scope) at its top.

Gate: INDEX.md lists every in-scope screen. Tell the user in one line what was captured, then open the session.

### 2. Round 1: independent review (in parallel, blind)

Start all three members in the same turn so that nobody sees anyone else's work:
- Member A: `Agent` with `model:"opus"`, `run_in_background:false`, sent in the same message as the two delegates.
- Members B and C: `delegate_task` (call `orchestrator_capabilities` once first), read-only, with no commits and no file writes outside `<scratchpad>/ux-board-<slug>/round1/`.

Every member brief is self-contained (children do not share your context) and contains:
1. The seat and lens from the board table, and the instruction: "You are a senior executive known for candid, constructive critique. Judge against industry standards, not taste."
2. The brief (audience, goal, scope) and the absolute paths to `evidence/` and `research/` (tell them to open INDEX.md, every PNG, code-notes.md and the research pack). Tell them not to browse or search code themselves: anything else they need goes under **Research requests**.
3. The full text of [references/standards.md](references/standards.md), pasted in (children cannot read the skill folder reliably).
4. The required output, as Markdown written to `round1/<seat>.md` and also returned:
   - **Top 3 strengths** (what to keep, with evidence)
   - **Findings**, each with: ID (`A1`, `B1` …), title, screen/evidence file, standard or principle broken, user impact, **retention impact** (which stage: acquisition, activation, engagement, retention or resurrection, and why), severity (`Critical` / `High` / `Medium` / `Low`, rubric in the standards), confidence (High / Med / Low), recommended fix (specific enough to build), and how to measure it (metric or test)
   - **The one thing to fix first** and why
   - **Research requests** (at most 3, optional): exact questions for the staff, with the finding IDs they would confirm or kill
5. Limits: at most 12 findings, ranked; no finding without an evidence file reference; a guess about user behaviour must be marked as an assumption.

Gate: all three files exist. If a member fails, retry once. If it fails again, give that seat to the next candidate model (either provider) for the rest of the session (step 6) and log it. If the replacement also fails, continue with two members and record the missing seat in the report.

**Between rounds (Haiku staff, in parallel):**
- Note compiler: write `digest-r1.md` from the three round-1 files.
- One web or code research agent per distinct research request (merge duplicates; at most 6 in total): answer in `research/req-<id>.md` with sources or file:line.

### 3. Round 2: board deliberation (cross-examination)

The members now review *each other's* work. Each member gets a new brief (a new `Agent` call for A, a new `delegate_task` for B and C, never a `t3_thread_send`) containing the other two members' round-1 files, `digest-r1.md`, the research answers, and the evidence path. Each member must answer:
- **Endorse**: findings from colleagues it agrees with, plus any added evidence.
- **Challenge**: findings it disputes, with the reason (wrong standard, not supported by the evidence, wrong severity, or a fix that would hurt another metric such as retention against conversion).
- **Missed**: up to 3 new findings that round 1 missed, in the same format.
- **Revised top priority** for the product, after reading everyone.

Write each answer to `round2/<seat>.md`. Then a Haiku note compiler writes `digest-r2.md` (for each finding: who endorsed it, who challenged it and why, and the new findings).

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
6. Optional third round: if a Critical or High finding is still contested and the evidence cannot settle it, run one short round between the two disagreeing seats only. Hold at most one such round.

### 5. Deliver the verdict

1. Give a Haiku report drafter the ruling (board findings, statuses, severities, Top 5, scores) and [references/report-template.md](references/report-template.md); it writes `<scratchpad>/ux-board-<slug>/BOARD-REPORT.md` with screenshots embedded where they prove a point. The chair then edits the draft: the verdict, the scorecard rationale and the deliberation notes are the chair's own words.
2. Render the scorecard and Top 5 with `html_preview` and then `html_render` so the user can see them in the thread (load the `design-director` skill first; keep the page small).
3. Final reply in the chair thread: the overall verdict (2–3 sentences), the scorecard, the Top 5 priorities (one line each, with the fix), notable dissent, and the absolute path to the full report.
4. If the brief named an origin thread, send it a short summary and the report path with `t3_thread_send`.
5. `task_cancel` any delegate that is still running.

### 6. Performance review and reassignment (after every session)

The chair is accountable for the board's quality and may **change which model holds a seat** (including staff) by editing this skill.

**Score each seat 1–5** on:
- **Valid unique findings**: findings that survived the ruling and that nobody else raised
- **Accuracy**: no claims that contradict the evidence and no invented standards (each one costs a point; a fabricated piece of evidence means a score of 1)
- **Lens discipline**: stayed in its role and did not wander into other seats' lenses
- **Deliberation quality**: challenges backed by evidence, and changes its mind when shown to be wrong
- **Brief compliance**: format, limits, and evidence references on every finding

Add a row to [references/performance-log.md](references/performance-log.md): date, subject, seat, model, the five scores, average, and a one-line note. Also log staff problems (for example "Haiku capture missed the error states twice").

**Reassignment rules:**
- **Probation**: a seat averages below 3.0 in one session. Mark it in the log.
- **Reassign**: a seat on probation averages below 3.0 again, or any seat fabricates evidence, or fails twice in one session. Move the seat to the best-fitting candidate model, from either provider.
- **Staff**: if Haiku keeps failing at a staff job, move that job to Sonnet (`model:"sonnet"`). Do not move staff work onto Opus or Astra; brains stay brains.
- **Moves between Claude and Codex are allowed in both directions.** A Claude seat can go to a Codex model and a Codex seat to a Claude model. Pick whichever candidate fits the failure best, for example a seat that keeps missing accessibility issues may do better on Claude, and one that is weak on growth benchmarks may do better on Codex. Check the log for how each model did in other seats.
- **Prefer a provider mix** (at least one Claude and one Codex member), because the two miss different things. A move that leaves every member on one provider is allowed only if it is clearly the better fit for that seat. Flag it in the report and the log, and next time look for a seat that would be just as good on the other provider.

**Candidate models** (check that they are available with `orchestrator_capabilities` before switching; any seat can take any candidate):

| Model | Provider | How the seat runs | Notes |
|---|---|---|---|
| Claude Opus 5.5 | Claude | `Agent`, `model:"opus"` | Strongest Claude judge |
| Claude Sonnet 5.5 | Claude | `Agent`, `model:"sonnet"` | Cheaper Claude option; good for UI critique |
| GPT-6.2 Astra (high) | Codex | `delegate_task`, `instanceId:"codex"`, `model:"gpt-6.2-astra"`, `reasoningEffort:"high"` | Codex flagship |
| GPT-6.2 Sol (high) | Codex | `delegate_task`, `instanceId:"codex"`, `model:"gpt-6.2-sol"`, `reasoningEffort:"high"` | Strong reviewer, cheaper than Astra |
| GPT-6.2 Astra (xhigh) | Codex | as Astra, `reasoningEffort:"xhigh"` | Only when a seat needs more depth than high gives |

Default order when nothing in the log points elsewhere: try the other provider's top model first (Opus ↔ Astra), then the same provider's next model (Sonnet or Sol).

- The chair seat is not reassigned by the chair. If the user is unhappy with the chair, they change it.

**To reassign:**
1. Edit the board table in this file: the model, and the "How it runs" column when the provider changes (Claude seats run as a native `Agent` and Codex seats as a `delegate_task`; the round briefs are otherwise the same). Update the line-up in the frontmatter `description` and in the report template's **Board:** line so they match. Add a log row: `REASSIGNED <seat>: <old> → <new>, reason`.
2. Commit and push only the skill's files: `git -C ~/claude-skills pull --rebase && git -C ~/claude-skills add ux-board && git -C ~/claude-skills commit -m "ux-board: reassign <seat> to <model>" && git -C ~/claude-skills push`. Stage nothing outside `ux-board/`.
3. Tell the user in the final reply which seat changed and why.

A reassignment made during a session (after a seat fails twice) takes effect right away for the rest of that session, and is also recorded and committed as above.

## Rules

- **The board deliberates before it gives feedback.** Never show the user raw round-1 findings as the board's view.
- **Evidence or it did not happen.** Every finding cites a screenshot, a DOM fact, a Lighthouse metric or a line of copy.
- **Constructive by default.** Lead with what works. Every criticism comes with a buildable fix and a way to measure it.
- **Ethical retention only.** Never recommend dark patterns (confirmshaming, roach-motel cancellation, fake scarcity, hidden costs, forced continuity, nagging). Flag any that already exist as Critical.
- **Read-only.** The board does not change the product's code. Offer to hand the Top 5 to `design-to-ship` or `full-send` afterwards.
- **Keep cost in line.** One round-1 and one round-2 call per seat. Use Astra on `high` reasoning, not `xhigh` or higher, unless the user asks or a reassignment requires it. Grunt work goes to Haiku staff, never to the brains.
- **The skill can change only in this way.** The chair edits the board table, the candidate models table and the performance log. Changes to the process itself (the rounds or the rules) need the user's approval.
