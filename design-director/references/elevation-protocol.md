# Elevation Protocol

A systematic sequence for turning a functional draft into designed work. Run passes in order: earlier passes constrain later ones, so fixing color before structure wastes effort.

## Pass 0: Direction (before touching anything)

Pick one design direction in a sentence: "Swiss editorial with one warm accent", "Linear-style dense dark UI", "Apple-keynote: huge type, one idea per slide". Choose from `reference-library.md` based on audience and medium. Write down 3 constraints that follow (e.g. one typeface family, max 2 colors plus neutrals, 8px grid). Everything after must obey these.

If the project has an existing design system or brand, the direction is "that system, executed with more care."

## Pass 1: Structure and hierarchy

- State the one takeaway. Make it the largest, highest-contrast element.
- Assign every element a tier: primary (1), secondary (2-3), tertiary (the rest). Anything not in a tier is cut.
- Reduce the number of distinct things competing. Merge, group, or remove. Aim to delete roughly 20% of what the first draft had.
- Replace card-grid-of-equals with a layout that has a dominant element and supporting cast.
- Establish reading order and a grid (12-col for pages, consistent margins for slides).

## Pass 2: Typography

- Limit to one family (two at most: one for display, one for text). A strong variable sans plus a mono for numbers is enough.
- Build a type scale with a clear ratio (1.25 for dense UI, 1.333-1.5 for editorial, larger jumps for slides). Use 4-5 sizes total.
- Contrast comes from size and weight differences large enough to be obvious (at least 1.5x), not 14px vs 16px.
- Set line-height by role: tight for display (1.0-1.15), comfortable for body (1.5-1.65). Constrain measure to 45-75 characters.
- Tighten letter-spacing on large display type (-0.01 to -0.03em); loosen on small uppercase labels (+0.05 to 0.1em).
- Use tabular numerals for any aligned numbers. Right-align numeric columns.
- Fix orphans, widows and ragged awkward breaks (`text-wrap: balance` for headings, `pretty` for body).

## Pass 3: Color

- Start in grayscale. If the hierarchy works without color, color will only help.
- Neutrals do the heavy lifting: build a 9-11 step neutral ramp with a slight temperature (warm or cool), never pure `#000` on pure `#fff`.
- One accent, used sparingly (about 5-10% of the surface) and only for meaning: primary action, key metric, current state.
- Semantic colors (good/bad/warn) are separate from the accent and desaturated to sit with the palette.
- Check contrast. Check dark mode if it applies. Check how it prints or looks in grayscale if it is a report.

## Pass 4: Spacing and rhythm

- Pick a base unit (4 or 8px) and use only multiples. Spacing scale: 4, 8, 12, 16, 24, 32, 48, 64, 96.
- Proximity encodes relationship: tighter inside groups, much looser between groups (at least 2x).
- Increase whitespace until it feels slightly too generous, then back off one step. First drafts are almost always too cramped.
- Align to edges consistently. Optical alignment beats mathematical alignment for icons, round shapes, and large type.
- Consistent margins and padding across equivalent components.

## Pass 5: Detail and surface

- Borders: prefer 1px hairlines in low-contrast neutrals over heavy boxes; replace boxes with whitespace where possible.
- Radius: one or two values, consistent. Nested radius = outer radius minus padding.
- Shadows: layered, low-opacity, color-matched to background, rarely more than one elevation level per view. No default heavy drop shadows.
- Icons: one set, one stroke weight, aligned to the text baseline and x-height.
- Data visuals: remove chart junk (gridlines, legends where direct labels work, 3D, gradients), label directly, annotate the insight.
- Add one or two considered signature details (a precise rule line, a refined number treatment, a subtle texture) rather than many.

## Pass 6: Motion and interaction (if interactive)

- Transitions 120-250ms, ease-out for entrances, ease-in-out for moves; no bounce unless the brand calls for it.
- Hover/focus/active/disabled/empty/loading/error states all designed, not defaults.
- Motion explains change (where something came from), never decorates.
- Respect `prefers-reduced-motion`.

## Pass 7: Critique loop

1. Render it. Squint test: blur your eyes, is the hierarchy still readable?
2. Run `interrogation-checklist.md`. Fix every "no".
3. Swap test: could this be any company's output with the logo swapped? If yes, add one distinctive, content-driven decision.
4. Restraint test: remove one decorative thing. Is it better? Repeat until removal hurts.
5. Stop when changes become matters of taste rather than improvements. Do not over-polish.

## Fast path (small or throwaway outputs)

Do only: single typeface with 3 sizes, spacing from the 8px scale, neutral ramp plus one accent, left-aligned text, numbers tabular and right-aligned, one clear focal element, remove all gratuitous borders.

## Medium notes

- **Slides:** one idea per slide, headline states the conclusion (not a topic label), 40+ pt headlines, at most ~30 words of body, generous margins (at least 6% of width), consistent title position, no bullet walls (use a single big number, a diagram or a short sentence).
- **Dashboards:** answer a question per panel, lead with 3-5 headline KPIs with context (delta, period, target), consistent time ranges, dense but aligned, details on demand, and a clear "what needs attention" area.
- **Reports/PDFs:** typographic hierarchy over decoration, running headers/footers, a strong cover, numbered figures with captions, executive summary first, pagination that avoids splitting figures.
- **HTML pages:** fluid type with `clamp()`, max content width, responsive at 360/768/1280, real focus states, semantic markup, no layout shift.
- **Spreadsheets:** frozen header, consistent number formats, restrained fills (header and totals only), column widths set deliberately, conditional formatting with meaning, a clean summary sheet first.
