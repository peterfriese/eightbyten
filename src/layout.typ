#import "@preview/marginalia:0.3.1" as marginalia
#import "structs.typ": chapter-eyebrow
#import "config.typ": default-sizes, default-margins

#let current-sans-font = state("current-sans-font", "IBM Plex Sans")

/// Configures the page layout for Chapters, Parts, and Appendices.
///
/// This function is intended to be used within a `show heading` rule to applying
/// specific page breaks, header logic, and vertical spacing for top-level structural elements.
///
/// - fonts (dictionary): Font configuration.
/// - sizes (dictionary): Type size configuration.
/// - it (content): The heading element being processed.
#let chapter-page-layout(fonts, sizes, it) = {
    // Check if this is a Part or Appendix Part
    let is-part = (it.has("label") and (it.label == <part> or it.label == <appendix-part>))

    pagebreak(to: "odd")
    
    // Apply page settings BEFORE any content to avoid forcing an extra page break
    if is-part {
      set page(header: none, footer: none)
    }
    
    v(20%)
    
    set text(font: fonts.sans)
    
    if is-part {
      // Part / Appendix Part Layout
      marginalia.header(
        align(bottom + left)[
          #context { none }
          #text(size: sizes.h1, weight: "semibold")[#it.body]
        ],
        align(bottom + left)[
           // "PART" shouldn't affect the height/alignment of the block relative to the Title.
           // We place it, or ensure the Number determines the baseline.
           // Only show "PART" label and number if it is a Part (not Appendix Part)
           // We rely on the label <part> being generic for numbered parts.
           #if it.label == <part> {
             v(0pt) // Anchor
             place(top + left, dy: -20pt)[#text(size: 14pt, weight: "regular")[PART]]
             text(size: sizes.h1-lg, weight: "extralight", fill: text.fill.lighten(30%))[
               #counter("part").display("I")
             ]
           } else {
             none
           }
        ]
      )
    } else if (it.has("supplement") and (it.supplement == "Appendix" or it.supplement == [Appendix] or it.supplement == [Chapter])) or (it.has("label") and it.label == <special-appendix>) {
      // Appendix Layout (Regular & Special)
      // Goal: Title on Left. Optional "Appendix I" eyebrow on Left. NO Right Margin Number.
      marginalia.header(
        align(bottom + left)[
          #text(size: sizes.h1, weight: "semibold")[#it.body]
        ],
        align(bottom + left)[
           #context {
             // For Regular Numbered Appendices (not Reference/Special), render "I" in right margin
             // Identify by EXCLUSION: It's an Appendix, but NOT special.
             if not (it.has("label") and it.label == <special-appendix>) {
                let counts = counter(heading).at(here())
                let num = numbering((..nums) => numbering("I", nums.pos().last()), ..counts)
                
                text(size: sizes.h1-lg, weight: "extralight", fill: text.fill.lighten(30%))[
                   #num
                ]
             }
           }
        ]
      )
    } else {
      // Standard Chapter Layout
      marginalia.header(
        align(bottom + left)[
          #context {
            let eyebrow = chapter-eyebrow.get()
            if eyebrow != none {
              text(size: sizes.eyebrow, weight: "regular", tracking: 1pt, fill: black.lighten(20%))[#upper(eyebrow)]
              v(-20pt)
            }
          }
          #text(size: sizes.h1, weight: "semibold")[#it.body]
        ],
        align(bottom + left)[
           #if it.numbering != none {
              text(size: sizes.h1-lg, weight: "extralight", fill: text.fill.lighten(30%))[
                 #counter(heading).display()
              ]
           }
        ]
      )
    }

    v(20%)
  }

/// Sets up the main matter of the book (Chapters, etc.).
///
/// Use this wrapper to enclose the main content of your book.
/// It resets page numbering to Arabic "1" and starts on a new odd page.
#let mainmatter(body) = {
  pagebreak(to: "odd")
  set page(numbering: "1", footer: none)
  counter(page).update(1)
  body
}

/// Sets up the back matter of the book (Appendices, Index).
///
/// Use this wrapper to enclose appendices and indices.
/// It ensures correct page numbering logic and resets heading counters.
#let backmatter(body) = {
  // Semantic wrapper for backmatter content
  // Enforce Arabic page numbering, but suppress default footer
  set page(numbering: "1", footer: none)
  // Reset heading counter so Appendices start at 1
  counter(heading).update(0)
  body
}

// Helper for Front Matter (TOC, Lists, etc.)
// Sets margins for maximum space, but lets lists handle their own column layout
// Also configures "i" (Roman) numbering and simple headers
/// Sets up the front matter of the book (TOC, Preface, etc.).
///
/// Configures Roman page numbering ("i", "ii"), simpler headers,
/// and narrower, symmetric margins suitable for frontmatter content.
#let frontmatter(body) = {
  set page(
    numbering: "i",
    margin: default-margins.frontmatter, // Narrower, symmetric margins.
    footer: none, // No footer (page number is in header)
    header: context {
      set text(font: current-sans-font.get(), size: 9pt)
      let page-num = counter(page).display()
      
      // Outer side only:
      // Recto (Odd) -> Right
      // Verso (Even) -> Left
      let align-side = if calc.odd(here().page()) { right } else { left }
      
      align(align-side, page-num)
    }
  )
  body
}

// Dedication Page Helper
/// Creates a Dedication page.
///
/// Centers content vertically and horizontally on a clean page.
#let dedication(body) = {
  page(header: none, footer: none, margin: default-margins.frontmatter)[
    #v(1fr)
    #align(center + horizon)[
      #text(style: "italic", size: 12pt, body)
    ]
    #v(2fr)
  ]
}
