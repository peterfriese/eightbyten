#let chapter-eyebrow = state("chapter-eyebrow", none)

#let chapter(title, eyebrow: none, numbering: "1.", outlined: true) = {
  chapter-eyebrow.update(eyebrow)
  heading(level: 1, numbering: numbering, outlined: outlined)[#title]
}

#let part(title) = {
  // Reset chapter counter when starting a new part? 
  // Customarily parts might reset chapters, but user didn't ask. 
  // We'll just step the part counter.
  counter("part").step()
  [#heading(level: 1, supplement: "Part", numbering: none)[#title] <part>]
}

#let appendix(title) = {
  // Appendices use Roman numbering (I, II...) per user request
  heading(level: 1, numbering: "I", supplement: "Appendix")[#title]
}

#let special-appendix(title) = {
  // Special unnumbered appendices (Glossary, Index, Bibliography)
  // These should appear in TOC and have headers, but no numbering.
  [#heading(level: 1, numbering: none, supplement: "Appendix")[#title] <special-appendix>]
}

#let appendix-part(title) = {
  // Unnumbered part page for Appendices (no "PART n" prefix)
  [#heading(level: 1, numbering: none, supplement: "Part")[#title] <appendix-part>]
}
