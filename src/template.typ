#import "@preview/marginalia:0.3.1" as marginalia
#import "structs.typ": chapter, part, appendix, special-appendix, appendix-part, chapter-eyebrow
#import "layout.typ": frontmatter, dedication, backmatter, current-sans-font, chapter-page-layout
#import "headers.typ": book-header
#import "toc.typ": toc-entry

#let eightbyten(
  title: "Eight by Ten",
  authors: (),
  publisher: "Published by One by One",
  isbn: "978-X-XXXX-XXXX-X",
  printer-info: "Printed in the Cloud.",
  fonts: (
    serif: "IBM Plex Serif",
    sans: "IBM Plex Sans",
    mono: "IBM Plex Mono"
  ),
  book: true,
  debug: false,
  body
) = {
  current-sans-font.update(fonts.sans)
  set page(width: 8in, height: 10in)
  
  // 1. Generate Title Page (Recto)
  if book {
     page(header: none, footer: none, margin: (x: 1.5in, y: 2in))[
       #v(1fr)
       #align(center)[
         #text(font: fonts.sans, weight: "bold", size: 36pt, title)
         
         #v(2em)
         
         #text(weight: "regular", size: 18pt, authors.join(", "))
       ]
       #v(2fr)
       #align(center)[
         #text(style: "italic", publisher)
       ]
     ]
     
     // 2. Copyright Page (Verso)
     // Use margin: 0pt as requested for full control
     page(header: none, footer: none, margin: 0pt)[
        #v(1fr)
        #pad(left: 1.5in, bottom: 1in)[
          #set text(size: 8pt, fill: luma(100))
          *#title* \
          Copyright © 2025 #authors.join(", ") \
          All rights reserved.
          
          \
          *Fonts:* #fonts.serif, #fonts.sans, #fonts.mono \
          *Source Code:* https://github.com/peterfriese/eightbyten \
          *ISBN:* #isbn \
          
          \
          #printer-info
        ]
     ]
  }

  set page(
    header: book-header(fonts)
  )

  // Set the document title and author.
  set document(author: authors, title: title)
  
  // Initialize marginalia for Tufte-style layout
  // Book mode enables mirrored margins (recto/verso).
  show: marginalia.setup.with(
    inner: ( far: 25mm, width: 0mm, sep: 0mm ),
    outer: ( far: 15mm, width: 45mm, sep: 5mm ),
    book: book,
  )

  if debug {
    show: marginalia.show-frame
  }

  
  // Set basic text properties
  // Typography: IBM Plex Family
  set text(font: fonts.serif, lang: "en", size: 9.5pt)
  show heading: set text(font: fonts.sans)
  show raw: set text(font: fonts.mono)

  // Code Block Spacing Fix:
  // We use `codly` for code blocks, which renders as a grid.
  // By default, the spacing is too loose. We tighten it by:
  // 1. Reducing paragraph leading within the block.
  // 2. Applying a negative row gutter to the grid layout.
  // RESTRICTION: We scope this to `block: true` to avoid breaking inline code line wrapping.
  show raw.where(block: true): set par(leading: 0.35em)
  show raw.where(block: true): set grid(row-gutter: -2pt)
  
  set par(justify: true)
  set heading(numbering: "1.1")

  // TOC customization
  show outline.entry: it => toc-entry(fonts, it)

  show heading.where(level: 1): it => chapter-page-layout(fonts, it)
  
  // Just show the body
  body
}
