# Board standards and rubric

Judge against these standards, not personal taste. Cite them by short name (for example "WCAG 2.2 1.4.3", "Nielsen #1", "Hick's law").

## 1. Usability
- **Nielsen's 10 heuristics** (#1 visibility of system status, #2 match with the real world, #3 user control and freedom, #4 consistency and standards, #5 error prevention, #6 recognition over recall, #7 flexibility and efficiency, #8 aesthetic and minimalist design, #9 help users recover from errors, #10 help and documentation).
- **Laws of UX**: Fitts (target size and distance), Hick (fewer choices per decision), Jakob (follow the conventions users already know), Miller / chunking, Tesler (complexity has to live somewhere, so keep it away from the user), Doherty threshold (respond in under 400 ms), peak-end rule, goal-gradient effect, Zeigarnik effect (unfinished tasks pull users back).
- **Platform guidelines**: Apple Human Interface Guidelines and Material Design 3, covering navigation patterns, touch targets (44×44 pt iOS, 48×48 dp Android), system gestures, and safe areas.
- **Forms and checkout**: Baymard Institute guidance, covering inline validation, no surprise costs, guest checkout, a minimum of fields, and correct input types and autofill.

## 2. Accessibility (WCAG 2.2 AA is the floor)
- Contrast: 4.5:1 for body text, 3:1 for large text and UI parts (1.4.3, 1.4.11).
- Target size at least 24×24 CSS px (2.5.8); focus not obscured (2.4.11); focus visible (2.4.7).
- Keyboard operable (2.1.1); labels and names (1.3.1, 4.1.2); text alternatives (1.1.1); reflow at 320 px (1.4.10); text resize to 200%.
- Respect reduced motion; never rely on colour alone (1.4.1); accessible authentication (3.3.8); no redundant entry (3.3.7).

## 3. Performance as UX (Core Web Vitals, "good" thresholds)
- LCP ≤ 2.5 s, INP ≤ 200 ms, CLS ≤ 0.1. Skeletons rather than spinners for waits over 1 s; optimistic UI where it is safe.

## 4. Retention and growth
- **Lifecycle stages (AARRR)**: acquisition, activation, retention, referral, revenue. Also resurrection (bringing back lapsed users).
- **Activation**: a clear aha moment, short time-to-value, progressive onboarding (show, don't tell), a sensible empty state that shows the first step, no sign-up wall before value where avoidable, progressive profiling.
- **Habit and engagement**: Fogg Behavior Model (B = Motivation × Ability × Prompt), the Hooked loop (trigger → action → variable reward → investment), used ethically; meaningful progress cues; stored value that grows with use.
- **Re-engagement**: notifications that are relevant, timed and controllable by the user; ask for permission in context (after value, not on first launch); return states that say "here's what changed".
- **Churn signals in UI**: dead ends, unclear next steps, a lost place or lost work, broken trust (surprise charges, data worries), friction in the core loop.
- **Monetisation UX**: transparent pricing, clear differences between plans, an honest trial (reminder before it is charged), easy downgrade and cancel (FTC "click-to-cancel" spirit, EU DSA dark-pattern rules).

## 5. Brand, trust and conversion
- A 5-second test: can a new user say what this is, who it is for and what to do next?
- Visual hierarchy: one primary action per view; a type scale; spacing rhythm; consistent components.
- Trust: social proof that is real and specific, security cues where money or data change hands, a human tone, clear privacy.
- Microcopy: plain language (aim for reading age 12 or under), verbs on buttons, errors that say what happened and how to fix it.

## 6. Ethics (non-negotiable)
Any dark pattern is automatically **Critical**: confirmshaming, roach motel, forced continuity, hidden costs, fake urgency or scarcity, disguised ads, nagging, pre-ticked consent, privacy zuckering, obstruction.

## Severity rubric
| Severity | Definition |
|---|---|
| **Critical** | Blocks the core task or activation for many users, breaks WCAG A/AA on a key path, a dark pattern, or likely to cause churn or loss of trust by itself. Fix before the next release. |
| **High** | Strong friction on a key path (onboarding, the core loop, checkout or return visit) with a likely measurable hit to activation or retention. Fix this cycle. |
| **Medium** | Noticeable friction or inconsistency off the key path, or a minor slow-down on it. Schedule it. |
| **Low** | Polish, or a nice-to-have. Batch it. |

## Effort guide (for ranking)
S = copy or style tweak (hours) · M = component or flow change (days) · L = new capability or re-architecture (weeks).

## Scorecard (1–5 each, chair-calibrated)
First impression & clarity · Onboarding & activation · Core-loop usability · Accessibility · Performance · Trust & ethics · Retention mechanics · Visual design & consistency.
5 = industry-leading · 4 = strong · 3 = adequate · 2 = weak · 1 = failing.
