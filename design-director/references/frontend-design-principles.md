# Frontend design principles (from Anthropic's `frontend-design` skill)

Source: https://github.com/anthropics/skills/blob/main/skills/frontend-design/SKILL.md. Condensed digest below; the exact upstream text is in `frontend-design-upstream.md` (read it for flagship UI work; license terms in upstream LICENSE.txt). Use for web/UI deliverables. Project design systems and brand still override.

## Ground choices in the subject

- Derive palette, type, imagery and layout from the subject's industry, audience, materials and vocabulary, not from a generic template.
- If the brief does not name the subject, propose one and confirm it before building.

## Plan before building

1. Write a compact design plan: 4-6 color palette, type roles, layout concepts (rough wireframes), guiding principles.
2. Review the plan for generic defaults and revise it.
3. Build. Watch CSS specificity conflicts, especially section spacing overrides.
4. Critique against the quality floor: responsive, visible keyboard focus, reduced-motion support, accessible contrast, harmonious color.

## Rules of thumb

- **Hero/first view:** lead with the most characteristic element of the subject. Avoid the default big-number + small-label + supporting-stats + gradient accent unless it is clearly the best fit.
- **Type:** one or two clearly distinct typefaces, chosen deliberately, with a clear scale. Avoid tells: accenting one headline word, ALL-CAPS labels, decorative eyebrow labels above headings.
- **Measure:** keep lines under about 80 characters. Serif body can run a little longer and needs more line height than sans.
- **Structure carries meaning:** borders, dividers, numbering and labels must mean something. Number only real sequences.
- **Motion:** sparing. One orchestrated moment beats scattered effects. Motion responds to user actions.
- **Copy:** user's perspective, plain, active, sentence case. Errors say what happened and how to fix it. Empty states invite action.

## Generic clusters to avoid

- Cream background with terracotta accent.
- Near-black with neon accent.
- Broadsheet/newspaper layout without a reason.
- Rows of identical SaaS feature cards.
- ALL-CAPS eyebrows; middle-dot meta strings (`a · b · c`); arrow glyphs on links.
