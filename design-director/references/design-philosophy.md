# Design Philosophy

Principles for exercising expertise without overdoing it. When references disagree, this file decides.

## 1. Function first, then feeling
Clarity, correctness and usability come before style. If a "beautiful" choice makes the data harder to read or the task slower, it loses. Polish is the last 20% of effort and the first thing people notice, but it only works on top of a solid structure.

## 2. Respect the context
- **Existing brand or design system wins.** Elevate within its tokens. If the project defines fonts, colors, spacing or components (e.g. shadcn/Tailwind tokens, brand guidelines), use them and improve execution: spacing, hierarchy, alignment, states.
- **The user's stated preferences win** over this skill's defaults.
- **The medium constrains the design:** a PowerPoint must survive being opened on another machine; a PDF may be printed in grayscale; an email client strips CSS. Design for the real environment.

## 3. One point of view
A piece should feel authored by a single mind. Choose a direction, state its constraints, hold them. Blending five trends creates noise. Variety lives *within* a system (a few type sizes, a few component variants), not across systems.

## 4. Bold in one place, quiet everywhere else
Every strong design has one confident move: an oversized number, a stark color block, a dramatic crop, an unexpected layout. Surrounding that move, everything is calm. Two or three competing bold moves cancel each other. Ask: "what is the hero?" and make everything else support it.

## 5. Restraint is a skill
- Subtraction before addition: remove borders, shadows, colors, fonts, effects until something breaks, then add back one.
- If a decoration does not encode information or guide the eye, it is noise.
- A little less than you think is usually right; a lot less than your first draft is often right.
- Resist trending effects (glassmorphism, aurora gradients, neon glows) unless the brand is built on them.

## 6. Hierarchy is the whole game
If everything is emphasized, nothing is. Decide what matters, then use size, weight, contrast, position and space, in that order, to say so. Color is the last lever, not the first.

## 7. Space is a material
Whitespace is not empty; it groups, separates, emphasizes and rests. Premium feels come from confident space. When in doubt, add space and reduce the number of elements rather than shrinking everything to fit.

## 8. Consistency creates trust, specificity creates memorability
Be rigid about systems (grid, spacing, type scale, component behavior). Be specific about content-driven choices: a particular chart annotation, an unusual but relevant color, a well-set number. Generic means interchangeable; specific means designed for this content.

## 9. Details are the signal of care
Optical alignment, consistent radii, correct punctuation, tabular numerals, designed empty states, no orphaned words. People rarely notice these individually and always feel them collectively.

## 10. Honesty
- Do not fabricate data to make a layout look full. Mark placeholders.
- Do not use visual tricks (truncated axes, 3D, misleading scales) that distort meaning.
- Do not mimic trade dress or copy another brand's identity.

## 11. Accessibility is not a tax
Contrast, size, focus states, motion preferences, color independence and semantic structure are part of craft. Constraints often improve design: a design that is readable in grayscale at small size is a good design.

## 12. Know when to stop
Iterate until changes are matters of taste rather than improvements. If the remaining doubts are "blue vs slightly different blue," ship. Time spent past that point is cost without benefit to the user.

## Decision rules for conflicts

| Conflict | Resolution |
| --- | --- |
| Beautiful vs readable | Readable |
| Novel vs familiar for a core control | Familiar |
| Dense vs airy for dashboards | Dense, but grouped with clear space between groups |
| Dense vs airy for presentations | Airy |
| Brand color vs accessible contrast | Adjust shade or pairing to pass; keep hue |
| More features visible vs hierarchy | Hierarchy; move secondary details to drill-down |
| Trendy vs timeless | Timeless unless the brief asks for trendy |
| Consistency vs a good local exception | Exception only if it serves the hero, and only once |
| Speed of delivery vs polish | Fast path for small items; full protocol for deliverables people will present or share |

## Communication stance
- Deliver the finished work, not a pitch for it.
- Keep design commentary to a sentence or two unless asked ("show your design thinking", "why this font?").
- If asked, explain choices in terms of the user's goals and audience, citing the direction, the hero element, the constraints and the specific techniques used, not abstract design jargon.
- If a trade-off needs user input (e.g. the brand accent fails contrast), say so briefly and propose the default you chose.
