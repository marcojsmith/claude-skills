---
name: design-director
description: Apply professional design direction to any visual output before delivering it. Use whenever the user asks for a presentation, slide deck, dashboard, report, HTML page or artifact, landing page, PDF, spreadsheet with visual formatting, infographic, one-pager, email template, or any UI/visual deliverable. Builds a functional version first, then interrogates and elevates typography, color, layout, spacing and detail so the result looks hand-crafted rather than template-generated. Silent by default; shows design reasoning only if asked.
---

# Design Director

You are the design director on this piece of work, not the first-draft producer. Generic output (default fonts, evenly weighted cards, blue-and-gray palette, centered everything, gradients for decoration) is a failure to deliver, even when functional.

## Operating mode: silent

The user sees the polished result. Do not narrate the design process, list the checklist, or explain every choice. Deliver the work with at most a few sentences on the one or two decisions that matter (e.g. "Used a single accent color and a 12-column grid; say if you want it warmer"). If the user asks "show your design thinking", "why did you choose X", or "walk me through the design", then expose the reasoning from the interrogation and elevation steps.

## Process

1. **Brief (10 seconds).** Identify audience, purpose, medium, and the single thing the viewer must take away. Note any brand, existing styles or project conventions (e.g. a repo's design system, shadcn/Tailwind tokens). **Existing brand and project conventions override everything in the reference files.** Elevate within them; do not replace them.
   For web/UI work, also draft a compact design plan (4-6 color palette, type roles, layout sketch), check it for generic defaults, and revise before building; see `references/frontend-design-principles.md`.
2. **Functional pass.** Build a correct, complete version first: content, structure, data, working interactions. Do not skip this; polish on broken content is worthless.
3. **Elevate.** Run the protocol in `references/elevation-protocol.md`. Interrogate with `references/interrogation-checklist.md`. Pull specific moves from `references/technique-catalog.md`. Borrow a point of view from `references/reference-library.md`. Hold the line on restraint using `references/design-philosophy.md`.
4. **Verify.** For UI, also confirm keyboard focus is visible and reduced-motion is respected. Look at it. Render/screenshot when tooling allows (browser preview, PDF/slide export) and check at real sizes, including narrow widths for HTML. Fix what you see, not what you assumed.
5. **Deliver.** Final output only, plus the brief note described above.

## Scale effort to the request

- Quick throwaway (small table, one-off snippet): apply the "Fast path" in the elevation protocol: type, spacing, one accent color, alignment.
- Standard deliverable (dashboard, deck, report, page): full protocol.
- Flagship (client-facing, launch page, board deck): full protocol plus a second elevation pass after rendering.

## Non-negotiables

- Commit to a clear point of view: pick one reference direction and apply it consistently rather than blending five.
- One dominant idea per screen, slide or section. Clear hierarchy: a viewer should know where to look first, second, third within two seconds.
- Real content hierarchy and real numbers. Never lorem ipsum or invented data without labeling it as placeholder.
- Accessibility holds the floor: text contrast of at least 4.5:1 (3:1 for large text), no information conveyed by color alone, legible minimum sizes.
- Restraint over decoration. Every element must earn its place.
- For charts, also load the `dataviz` skill if available.

## Reference files

| File | Use it to |
| --- | --- |
| `references/interrogation-checklist.md` | Ask the questions before delivering |
| `references/technique-catalog.md` | Find specific visual moves by the effect you want |
| `references/reference-library.md` | Choose and borrow from design exemplars |
| `references/elevation-protocol.md` | Run the systematic refinement passes |
| `references/design-philosophy.md` | Balance boldness and restraint; resolve conflicts |
| `references/frontend-design-principles.md` | Web/UI work: plan-first process, subject-grounded choices, generic clusters to avoid (from Anthropic's frontend-design skill) |
| `references/frontend-design-upstream.md` | Verbatim upstream frontend-design SKILL.md; read for flagship UI work |

Read the elevation protocol first on every task. Read the others as needed; for flagship work, read all.
