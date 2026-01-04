#import "@preview/marginalia:0.3.1" as marginalia
#import marginalia: wideblock
#import "@preview/in-dexter:0.7.2" as in-dexter
#import in-dexter: index

#let make-index(title: none, ..args) = {
  // 1. Reset margins to symmetric 1in
  set page(margin: (inside: 1in, outside: 1in, y: 1in))
  
  // 2. Local overriding rules
  // Fix A: Index Title (L2) - Simple big block, no Tufte layout
  show heading.where(level: 2): it => {
      v(4em)
      text(size: 36pt, weight: "bold", it.body)
      v(2em)
  }
  // Fix B: Index Letters (L1) - Compact block, no page breaks
  show heading.where(level: 2): it => {
      block(below: 0.5em, above: 1em)[#text(size: 14pt, weight: "bold", it.body)]
  }

  // 3. Render Title (if any)
  if title != none {
      heading(level: 1, numbering: none)[#title]
  }

  // 4. Content Columns
  columns(3)[     
     #in-dexter.make-index(
      use-bang-grouping: true,
      use-page-counter: true,
      sort-order: upper,
      range-delimiter: [--],
    )
]  
}

#import "src/utils.typ": tracking-figure
#import "src/structs.typ": chapter, part, appendix, special-appendix, appendix-part, chapter-eyebrow, snippet, design-note, challenges, list-of-design-notes, list-of-challenges, blockquote, notefigure, note, section, subsection, subsubsection
#import "src/layout.typ": frontmatter, dedication, backmatter, mainmatter, current-sans-font
#import "src/headers.typ": book-header
#import "src/toc.typ": toc-entry, toc
#import "src/template.typ": eightbyten
