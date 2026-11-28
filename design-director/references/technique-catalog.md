# Technique Catalog

Specific visual moves, organized by the effect you want. Pick the few that fit the chosen direction; do not apply them all. Values are starting points to tune by eye.

## Create hierarchy
- **Scale contrast:** make the hero element 3-6x the body size. Timid 1.2x steps read as generic.
- **Weight + color pairing:** primary = large, heavy, high-contrast; secondary = regular, mid-gray; tertiary = small, low-contrast but still passing AA.
- **Single hero number:** one oversized figure (64-120px, tight tracking, tabular) with a small label above and a delta below.
- **Isolation:** surround the key element with extra whitespace rather than a box.
- **Inverted block:** one dark (or accent) panel in an otherwise light layout to anchor the eye.

## Create sophistication and calm
- **Tinted neutrals:** warm off-white backgrounds (`#FAF9F7`, `#F7F5F2`) with near-black text tinted to match (`#1A1814`); cool equivalent (`#F6F8FA` / `#0F1419`).
- **Hairlines:** 1px borders at 6-10% black opacity; dividers instead of boxes.
- **Generous margins:** 8-12% side margins on slides/pages; 96-160px vertical section padding on web.
- **Single accent:** one hue, used for 5-10% of the surface; derive tints/shades from it rather than adding hues.
- **Restrained radius:** 6-8px for UI, 0 for editorial/Swiss, never pill-everything.

## Create density and precision (dashboards, data)
- **Tabular numerals** and right alignment, monospace or `font-variant-numeric: tabular-nums`.
- **Small-caps labels:** 11-12px, uppercase, +0.06em tracking, muted color, above values.
- **Sparklines** inline with KPIs; no axes, end-point dot, and last value labeled.
- **Direct labeling** instead of legends; label the line at its end.
- **Muted context, vivid focus:** all series gray except the one that carries the story.
- **Delta chips:** small text with arrow glyph and semantic color at low saturation, not filled pills.
- **Table craft:** no vertical lines, subtle row hover, sticky header, zebra only if rows are very wide, 40-44px rows (36px dense).
- **Annotation:** a short callout on the chart stating the insight ("Churn doubled after the March price change").

## Create warmth and humanity
- **Serif display + sans body** (e.g. a transitional or old-style serif for headlines).
- **Warm neutrals** with a muted earthy accent (terracotta, ochre, forest).
- **Soft, large radii** (16-24px) on illustrations/photos only, not on every element.
- **Slight asymmetry:** offset images, hanging captions, uneven but intentional column spans.
- **Real imagery or hand-drawn marks** over stock icons; crop tightly and boldly.

## Create energy and confidence
- **Oversized type** bleeding toward edges; clipped or cropped letterforms.
- **Hard contrast:** black/white plus one saturated accent; flat color blocks.
- **Diagonal or off-grid element** used once, to break an otherwise strict grid.
- **Heavy rules** (4-8px) as structural elements.
- **Condensed or extended display faces** for headlines with a neutral text face.

## Create depth without kitsch
- **Layered shadows:** `0 1px 2px rgba(16,24,40,.06), 0 8px 24px -8px rgba(16,24,40,.12)`; match the shadow tint to the background hue.
- **Inner highlight:** `inset 0 1px 0 rgba(255,255,255,.6)` on raised surfaces in light mode; `rgba(255,255,255,.04)` in dark.
- **Surface steps in dark mode:** raise elevation by lightening the surface (e.g. 7%, 10%, 14% lightness), not by adding shadows.
- **Border + subtle gradient** (2-4% lightness change) instead of strong gradients.
- **Glass/blur** only for overlays that sit over content; never as default card style.
- **Noise/grain** at 2-4% opacity to remove banding on large gradients.

## Create rhythm and flow
- **Vary section density:** alternate dense and airy sections; do not repeat the same layout block more than twice in a row.
- **Baseline grid:** align text to a 4/8px baseline so columns line up across the page.
- **Modular scale spacing** that mirrors the type scale.
- **Repetition with a break:** establish a pattern, then break it once to emphasize the key item.
- **Staggered reveal** in motion: 40-80ms offsets, max ~6 items.

## Create trust and professionalism
- **Consistency over cleverness:** the same component always looks the same.
- **Real data formatting:** `$1.24M`, `12.4%`, thin spaces between digits and units, en dashes for ranges, proper minus sign (−).
- **Metadata footers:** source, date, owner, and page numbers in 9-10pt muted type.
- **Quiet branding:** small logo, consistent placement, no watermark-scale logos.
- **Typographic details:** curly quotes, true ellipses, non-breaking spaces before units, hanging punctuation.

## Slides specifically
- **Action titles:** full-sentence conclusions, max 2 lines.
- **Big-number slide, quote slide, single-image slide** as pacing devices between denser slides.
- **Section divider** with only a numeral and title, on a contrasting background.
- **Consistent anchor points:** title baseline, footer, and slide number never move.
- **Build the picture:** replace bullets with a diagram, a 2x2, a timeline, or a comparison with one highlighted option.
- **Image treatment:** full-bleed with a gradient scrim for text legibility, or generous framed image with caption.

## Reports and PDFs specifically
- **Cover with confidence:** large title, small metadata block, a single graphic device.
- **Two-column grid with wide margin** for notes and captions (Tufte-style sidenotes).
- **Pull stats** in oversized type at section openers.
- **Figure captions** numbered, with takeaway-first wording.
- **Running header** with section name; page numbers in the outer margin.

## HTML pages and artifacts specifically
- **Fluid type:** `font-size: clamp(2.5rem, 1.5rem + 4vw, 5rem)`.
- **Container rhythm:** `max-width: 1120px` with `padding-inline: clamp(1rem, 4vw, 3rem)`.
- **CSS variables** for color, space and type tokens at the top, used everywhere.
- **`text-wrap: balance`** on headings; `font-feature-settings` for ligatures/tabular figures.
- **View transitions or small entrance fades** (opacity + 8px translate, 200ms) gated by `prefers-reduced-motion`.
- **Focus rings** that are designed (2px offset, accent color), not removed.
- **Details on scroll:** sticky section nav, subtle progress indicator, restrained parallax or none.

## Spreadsheets specifically
- **Header row:** dark or bold with white text, frozen; units in a secondary line.
- **Number formats:** consistent decimals, negatives in parentheses or red-muted, thousands separators.
- **Fills only for structure:** header, totals, inputs (light yellow or blue-tint convention), nothing else.
- **Column width and alignment set deliberately;** text left, numbers right, dates centered or consistent.
- **Summary sheet first** with KPIs and a chart; detail sheets behind it.
- **Conditional formatting** with data bars or a three-step muted scale; never rainbow.

## Common upgrades from "generic" to "designed"
| Generic | Elevated |
| --- | --- |
| Equal cards in a grid | One large feature plus supporting items, or a list with hairline dividers |
| Blue primary + gray everything | Tinted neutrals + one considered accent |
| Centered hero with gradient | Left-aligned oversized type, one image or none |
| Icon-above-title feature blocks | Numbered or typographic list, or short statement lines |
| Drop-shadow cards | Flat surfaces with hairline borders and whitespace |
| Pie chart | Sorted horizontal bars with direct labels |
| Bullet-list slide | Single claim + one supporting visual |
| Full-width rainbow chart | Gray context with one highlighted series |
| Default table | Hairline rows, tabular numerals, aligned units, sticky header |
