# Reference Library

Design exemplars and traditions to borrow a point of view from. Pick **one primary direction** per piece (optionally one secondary accent influence). Describe what you are borrowing in concrete terms (type, color, space, structure), not by name-dropping. Never copy logos, proprietary assets or distinctive trade dress; absorb the principles.

## How to choose a direction

| Audience / medium | Strong starting directions |
| --- | --- |
| Developer tools, ops dashboards, internal tools | Linear, Vercel/Geist, Swiss data-dense |
| Finance, enterprise, board decks | Stripe-restrained, Swiss, Financial Times editorial |
| Product launch, keynote | Apple, Bauhaus bold |
| Research, reports, long-form | Editorial (NYT/FT/Economist), Tufte |
| Brand-forward marketing pages | Stripe, editorial, Bauhaus, Pentagram-style |
| Consumer, friendly | Airbnb/Notion warmth, soft editorial |
| Analytics for non-technical readers | Economist/FT chart style, Tufte |
| Culture, creative, portfolio | Bauhaus, Brutalist, Memphis (carefully) |

## Exemplars

### Stripe
- **Known for:** polished financial clarity; refined gradients used as brand atmosphere; precise documentation design.
- **Borrow:** deep navy/slate text with soft tinted backgrounds; layered shadows with soft blur; excellent code and data typography; gradient used as a single hero atmosphere, not decoration everywhere; careful micro-interactions; strong alignment on a visible 12-column grid.
- **Avoid:** copying the signature animated gradient mesh verbatim.

### Linear
- **Known for:** dense, calm, dark-first product UI; high craft in details.
- **Borrow:** near-black surfaces with stepped elevation (e.g. #08090A, #0F1011, #16171A), 1px low-contrast borders, desaturated indigo accent, tight tracking on Inter-like faces, small UI text (13px) with strong hierarchy via color not size, keyboard-first affordances, fast 120-150ms transitions, status icons as the only color.
- **Avoid:** purple gradient glow clichés; dark mode as inverted light mode.

### Apple (marketing and keynote)
- **Known for:** one idea per screen, cinematic scale, product as hero.
- **Borrow:** huge headlines (80-160px), short sentences, enormous whitespace, full-bleed imagery, restrained palette with a single highlight, centered compositions *only* when the object is the hero, big numeric statements, subtle scroll-linked reveals.
- **Avoid:** thin gray text on gray for important content; copying product-render looks without real assets.

### Swiss / International Typographic Style
- **Known for:** grids, asymmetry, objective clarity (Müller-Brockmann, Vignelli, Helvetica era).
- **Borrow:** strict modular grid; flush-left ragged-right text; a tight sans family at few sizes; large numerals; hairline rules; red/black/white palettes; photography treated functionally; information-first layouts; generous white margins; asymmetrical balance.
- **Good for:** reports, data-heavy dashboards, timetables, decks that must feel authoritative.

### Bauhaus
- **Known for:** geometry, primary colors, function as form.
- **Borrow:** bold geometric shapes as structural elements, primary palette (red/yellow/blue + black/white) used as flat blocks, strong diagonal or circular compositions, sans display type in all lowercase or heavy weights, rule-based asymmetry.
- **Good for:** creative, educational, event, identity-driven pieces.
- **Avoid:** costume-y pastiche; use in small doses within a modern layout.

### Editorial (NYT, FT, The Economist, Bloomberg Businessweek, Monocle)
- **Known for:** typographic hierarchy, authority, narrative.
- **Borrow:** serif display with sans text (or vice versa), drop caps, pull quotes, kicker labels in small caps, bylines/metadata styling, chart annotation, FT salmon / Economist red as a single brand color, columns with consistent gutters, caption systems.
- **Good for:** reports, long documents, thought-leadership pages.

### Tufte and information design
- **Known for:** high data-ink ratio, small multiples, sparklines.
- **Borrow:** remove chart junk; small multiples instead of one cluttered chart; direct labeling; table-like precision; sidenotes; show comparisons side by side; integrated text, numbers and graphics.

### Dieter Rams / Braun
- **Known for:** "less, but better"; quiet, usable, honest.
- **Borrow:** neutral palette with one small accent (orange), clear grouping by function, no superfluous embellishment, consistent grid of controls, long-lasting rather than trendy.

### Vercel / Geist and modern developer brutalism
- **Borrow:** pure black/white contrast, monospace labels, 1px borders, razor-sharp grids, minimalist iconography, generous letter-spaced labels.

### Notion / Airbnb / Mailchimp (friendly)
- **Borrow:** warmer neutrals, rounded forms, illustrative accents, approachable microcopy, softer shadows, big friendly type.

### Material You / Fluent / Carbon (systems)
- **Borrow:** systematic tokens, accessible states, elevation models, data-viz palettes, density modes. Useful for enterprise consistency; avoid default appearance as an end result.

### Brutalism / neo-brutalism
- **Borrow:** raw type, hard shadows, thick borders, flat saturated color, deliberate roughness.
- **Use:** rarely and only when the brand is playful or rebellious; easily becomes gimmick.

### Print and poster design (Pentagram, Experimental Jetset, Studio Dumbar)
- **Borrow:** a single bold typographic idea, scale as a weapon, systematic color, confident cropping, wit that stems from the content.

## Typeface pairings (starting points)

| Direction | Display | Text | Numbers/Code |
| --- | --- | --- | --- |
| Stripe-like | Söhne-like / Inter Display | Inter / system | Geist Mono / JetBrains Mono |
| Linear-like | Inter Display | Inter | JetBrains Mono |
| Swiss | Neue Haas/Helvetica-like (Inter Tight, Instrument Sans) | same family | same family tabular |
| Editorial | Fraunces / Playfair / Newsreader | Source Serif / Inter | IBM Plex Mono |
| Apple-like | SF Pro Display / Inter Display, heavy | same | same |
| Bauhaus | Futura-like (Jost, League Spartan) | Jost | — |
| Warm/friendly | Recoleta-like (Fraunces) / DM Serif Display | DM Sans / Figtree | DM Mono |

Prefer fonts that are available without licensing issues: Google Fonts (Inter, Inter Tight, Instrument Sans, DM Sans, Figtree, Manrope, Space Grotesk, Fraunces, Newsreader, Source Serif 4, IBM Plex family, JetBrains Mono, Geist). In constrained environments (PDF/PPTX with no font embedding), fall back to system stacks and design for them, e.g. `ui-sans-serif, system-ui, -apple-system, "Segoe UI"` and `ui-serif, Georgia`.

## Palette starting points (tune, do not paste blindly)

| Direction | Background | Text | Accent | Notes |
| --- | --- | --- | --- | --- |
| Stripe-ish | `#F6F9FC` | `#0A2540` | `#635BFF` | cool, soft shadows |
| Linear-ish (dark) | `#08090A` | `#F7F8F8` / `#8A8F98` | `#5E6AD2` | stepped surfaces, 1px borders |
| Swiss | `#FFFFFF` / `#F2F2F0` | `#111111` | `#E30613` | one red, hairline rules |
| Editorial warm | `#FBF8F3` | `#1C1A17` | `#B8452D` | serif display |
| Rams | `#EDEBE6` | `#2A2A28` | `#E8590C` | tiny orange accent |
| Finance calm | `#FAFBFC` | `#16202A` | `#0B6E4F` | green for growth, muted red for risk |
| Bauhaus | `#F3EFE6` | `#111` | `#D62828` + `#F7B500` + `#1D4E89` | flat blocks |

## Principles worth quoting to yourself
- "Less, but better." (Rams)
- "Above all else, show the data." (Tufte)
- "Typography is the voice of the layout." (Müller-Brockmann)
- "Good design is as little design as possible." (Rams)
- "Form follows function." (Sullivan/Bauhaus)
- Every pixel earns its place or leaves.
