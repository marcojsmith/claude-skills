# Design Interrogation Checklist

Ask these before delivering. Any "no" or "I don't know" is a task. Answer honestly; the point is to catch defaults you accepted without choosing them.

## Purpose and hierarchy
- [ ] Can I state the one takeaway in a sentence, and is it the most prominent thing on the page?
- [ ] Is there a clear first, second and third thing the eye lands on?
- [ ] Does the squint test (blur or shrink the view) preserve that hierarchy?
- [ ] Does every element serve the takeaway or the audience's task? What happens if I delete it?
- [ ] Do headlines say something (conclusion, claim) rather than label (topic)?

## Typography
- [ ] Did I choose these fonts, or are they the default? What does this typeface say about the content?
- [ ] Are there no more than 2 families and 4-5 sizes?
- [ ] Are size and weight steps big enough to be unmistakable?
- [ ] Is body text 16px+ on screen (or 10-12pt in print) with 1.5+ line height and a 45-75 character measure?
- [ ] Are display sizes tightened and small caps/labels tracked out?
- [ ] Are numbers tabular and right-aligned where compared?
- [ ] Any orphans, widows, awkward line breaks, or ALL CAPS paragraphs?

## Color
- [ ] Does it work in grayscale?
- [ ] Is there one accent, and is it used only for meaning?
- [ ] Are neutrals tinted and layered rather than pure black on pure white?
- [ ] Do all text/background pairs pass contrast (4.5:1 body, 3:1 large)?
- [ ] Is color ever the only carrier of meaning (colorblind safe)?
- [ ] Are semantic colors muted and harmonized with the palette?
- [ ] Are there any gradients, glows or saturated fills that exist only to "look designed"?

## Layout and space
- [ ] Is there an underlying grid and do elements actually align to it?
- [ ] Do spacing values come from a scale, not eyeballed one-offs?
- [ ] Is space between groups clearly larger than space within groups?
- [ ] Is there enough whitespace that it feels slightly generous? Is anything cramped to the edge?
- [ ] Is the layout asymmetrical or varied where it should be, rather than a grid of identical cards?
- [ ] Does it hold at other sizes: narrow mobile, wide monitor, projector, print?

## Surface and detail
- [ ] Could any box, border or shadow be replaced by whitespace or alignment?
- [ ] Are radii, stroke widths and icon styles consistent?
- [ ] Are shadows subtle and layered (not default `0 2px 4px rgba(0,0,0,.5)`)?
- [ ] Are charts stripped of junk, directly labeled, and annotated with the insight?
- [ ] Is there at least one considered, specific detail that a template wouldn't have?
- [ ] Are empty, loading, error, hover and focus states designed (if interactive)?

## Content integrity
- [ ] Are all numbers real, correctly formatted (units, thousands separators, decimals) and labeled with period/source?
- [ ] Are placeholders clearly marked?
- [ ] Is copy short, concrete and consistent in tone (no filler like "Welcome to our dashboard")?
- [ ] Do dates, currencies and names follow one convention?

## Originality and restraint
- [ ] Swap test: if I replaced the logo/name, would this look like every other AI-generated output? What is specific to this content?
- [ ] Is the direction coherent, borrowing from one point of view rather than a mix?
- [ ] Have I removed at least one decorative element in the last pass?
- [ ] Is the boldest move in the piece deliberate and singular (one hero, not five)?
- [ ] Would a senior designer say "nothing here is accidental"?

## Verification
- [ ] Did I render it and look, at real size?
- [ ] Did I check narrow and wide widths (HTML) or slide/page thumbnails (decks, PDFs)?
- [ ] Any console errors, overflow, clipped text, broken links or off-by-one data?

## Red flags that mean "go back"
Everything centered; every section a rounded card with a shadow; purple-to-blue gradient hero; emoji as icons; three-column feature grid with icon on top; all text the same size; gray-on-gray low contrast text; pie charts with more than 4 slices; slide with 6+ bullets; default Inter/Arial/Calibri with default spacing and no other decisions; borders around everything; dark mode that is just inverted colors.
