#import "@preview/marginalia:0.3.1" as marginalia
#import marginalia: note, wideblock
#import "@preview/in-dexter:0.7.2": *

#import "src/utils.typ": snippet, design-note, challenges, list-of-design-notes, list-of-challenges, toc, blockquote, tracking-figure
#import "src/structs.typ": chapter, part, appendix, special-appendix, appendix-part, chapter-eyebrow
#import "src/layout.typ": frontmatter, dedication, backmatter, current-sans-font
#import "src/headers.typ": book-header
#import "src/toc.typ": toc-entry

#let notefigure = marginalia.notefigure.with(
  show-caption: (_, caption) => {
    set text(size: 8pt)
    if type(caption) == content and caption.has("body") {
      caption.body
    } else {
      caption
    }
  }
)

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

  show: marginalia.show-frame

  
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

  show heading.where(level: 1): it => {
    pagebreak(to: "odd")
    v(20%)
    
    set text(font: fonts.sans)
    
    if (it.has("label") and (it.label == <part> or it.label == <appendix-part>)) {
      // Part / Appendix Part Layout
      marginalia.header(
        align(bottom + left)[
          #context { none }
          #text(size: 28pt, weight: "semibold")[#it.body]
        ],
        align(bottom + left)[
           // "PART" shouldn't affect the height/alignment of the block relative to the Title.
           // We place it, or ensure the Number determines the baseline.
           // Only show "PART" label and number if it is a numbered Part (not Appendix Part)
           #if it.numbering != none and it.label == <part> {
             v(0pt) // Anchor
             place(top + left, dy: -20pt)[#text(size: 14pt, weight: "regular")[PART]]
             text(size: 64pt, weight: "extralight", fill: text.fill.lighten(30%))[
               #counter("part").display()
             ]
           } else {
             // For Appendix Part (Unnumbered), just empty space on the right?
             // Or maybe we want the "Appendices" title to span? 
             // Current logic keeps it in the left marginalia block, which is distinct.
             none
           }
        ]
      )
    } else if (it.has("supplement") and it.supplement == "Appendix") or (it.has("label") and it.label == <special-appendix>) {
      // Appendix Layout (Regular & Special)
      // Goal: Title on Left. Optional "Appendix I" eyebrow on Left. NO Right Margin Number.
      marginalia.header(
        align(bottom + left)[
          #context {
             // For Regular Numbered Appendices, render "Appendix I" as eyebrow
             if it.numbering != none {
                let num = counter(heading).display(it.numbering)
                text(size: 14pt, weight: "regular", fill: black.lighten(20%))[Appendix #num]
                v(0.5em) // Spacing between eyebrow and title
             }
          }
          #text(size: 28pt, weight: "semibold")[#it.body]
        ],
        none // Suppress right margin content completely
      )
    } else {
      // Standard Chapter Layout
      marginalia.header(
        align(bottom + left)[
          #context {
            let eyebrow = chapter-eyebrow.get()
            if eyebrow != none {
              text(size: 10pt, weight: "regular", tracking: 1pt, fill: black.lighten(20%))[#upper(eyebrow)]
              v(-20pt)
            }
          }
          #text(size: 28pt, weight: "semibold")[#it.body]
        ],
        align(bottom + left)[
           #if it.numbering != none {
              text(size: 64pt, weight: "extralight", fill: text.fill.lighten(30%))[
                 #counter(heading).display()
              ]
           }
        ]
      )
    }

    v(20%)
  }
  
  // Just show the body
  body
}
