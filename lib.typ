#import "@preview/marginalia:0.3.1" as marginalia
#import marginalia: note, wideblock
#import "@preview/in-dexter:0.7.2": *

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

#let note(body, ..args) = {
  marginalia.note(..args, numbering: none)[
    #set text(size: 8pt)
    #body
  ]
}

#let chapter-eyebrow = state("chapter-eyebrow", none)
#let current-sans-font = state("current-sans-font", "IBM Plex Sans")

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

#let backmatter(body) = {
  // Semantic wrapper for backmatter content
  // Enforce Arabic page numbering, but suppress default footer
  set page(numbering: "1", footer: none)
  // Reset heading counter so Appendices start at 1
  counter(heading).update(0)
  body
}

#let appendix-part(title) = {
  // Unnumbered part page for Appendices (no "PART n" prefix)
  [#heading(level: 1, numbering: none, supplement: "Part")[#title] <appendix-part>]
}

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
    header: context {
      set text(font: fonts.sans)
      let page-num = counter(page).display()
      let headings = query(selector(heading.where(level: 1)))
      let is-chapter-page = headings.any(h => h.location().page() == here().page())

      if here().page() > 1 and not is-chapter-page {
         // We query for the nearest preceding chapter and section headings.
         // This allows us to display dynamic headers like "Chapter 2: Variables" or "2.3 Scope".
         let current-chapter = query(selector(heading.where(level: 1)).before(here()))
         let current-section = query(selector(heading.where(level: 2)).before(here()))
         
         if current-chapter.len() > 0 {
             let ch = current-chapter.last()
             if (ch.has("label") and ch.label == <part>) or (ch.numbering == none and not (ch.has("label") and ch.label == <special-appendix>)) { return none }
         }

         if calc.odd(here().page()) {
           // Recto (Odd): "NN.M SECTION TITLE"
           let content = if current-section.len() > 0 {
             let sec = current-section.last()
             let result = counter(heading).at(sec.location())
             let num = numbering(heading.numbering, ..result)
             [#num #upper(sec.body)]
           } else {
             "" 
           }
           
           marginalia.header(
             align(right, content), 
             align(right, page-num)
           ) 
         } else {
           // Verso (Even): "CHAPTER NN: CHAPTER TITLE" or "TITLE"
           let content = if current-chapter.len() > 0 {
             let ch = current-chapter.last()
             if ch.numbering != none {
                let result = counter(heading).at(ch.location())
                let num = numbering(heading.numbering, ..result)
                [#upper(ch.supplement) #num: #upper(ch.body)]
             } else {
                upper(ch.body)
             }
           } else {
             ""
           }

           marginalia.header(
             content, 
             page-num
           )
         }
      }
    },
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
  show outline.entry: it => {
    set text(font: fonts.sans)
    let el = it.element
    let body = if el.func() == heading { el.body } else if el.func() == figure { el.caption } else { it.body }
    
    // 0. Part entries: "PART n. TITLE" (No dots)
    if el.func() == heading and el.has("label") and el.label == <part> {
       let num = counter("part").at(el.location()).first()
       body = [PART #num. #upper(el.body)]
       body = strong(body)
    }

    // 0.1 Appendix Part entries: "TITLE" (No prefix, Uppercase, Bold)
    if el.func() == heading and el.has("label") and el.label == <appendix-part> {
       body = upper(el.body)
       body = strong(body)
    }

    // 1. Level 1 entries: Format as "Chapter X: " OR "Appendix X: "
    if el.func() == heading and el.level == 1 and not (el.has("label") and (el.label == <part> or el.label == <appendix-part>)) {
       if el.numbering != none {
         let num = counter(heading).at(el.location()).first()
         let sup = if el.has("supplement") { el.supplement } else { "Chapter" }
         
         // User requested "NOT prefixed with Chapter" for appendices.
         // If generic chapter, use "Chapter". If Appendix, use "Appendix".
         body = [#sup #num: #body]
       }
       body = strong(body)
    }

    // 2. Level 2+ entries: Add numbering if present
    if el.func() == heading and el.level > 1 and el.numbering != none {
       let counts = counter(heading).at(el.location())
       let num = numbering(el.numbering, ..counts)
       body = [#num #body]
    }

    // 3. Challenges and Design Notes (unnumbered L2) should be capitalized
    // Check headings (Main TOC)
    if el.func() == heading and el.level == 2 and el.numbering == none {
      body = upper(body)
    }
    
    // Standard TOC entry layout:
    // Use grid to strictly force side-by-side layout
    let separator-before = none
    let separator-after = none

    // Add space before ALL Level 1 entries (Chapters and Parts)
    // For Parts AND Appendix Parts, we force a column break to start fresh.
    if el.func() == heading and el.level == 1 {
       if el.has("label") and (el.label == <part> or el.label == <appendix-part>) {
         separator-before = colbreak(weak: true)
       } else {
         separator-before = v(1.5em, weak: true)
       }
    }

    separator-before
    
    block(link(el.location(), 
      grid(
        columns: (auto, 1fr, auto),
        gutter: 0.5em,
        body,
        // No dots for Parts
        if el.func() == heading and el.has("label") and el.label == <part> {
           none
        } else {
           align(bottom, box(width: 1fr, repeat[ . ]))
        },
        {
           let page-num = context counter(page).at(el.location()).first()
           if el.func() == heading and el.level == 1 {
             strong(page-num)
           } else {
             page-num
           }
        }
      )
    ))
    
    separator-after
  }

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

// Define the snippet function
#let snippet(filename: "", info: "", body) = {
  block(breakable: false, width: 100%, {
    // Use marginalia note for the side content
    note(
      dy: 1.9em, // Vertical adjustment to align baseline
      context {
        let page-num = here().page()
        // Recto (Odd) -> Margin Right -> Align Left
        // Verso (Even) -> Margin Left -> Align Right
        let alignment = if calc.odd(page-num) { left } else { right }
        
        align(alignment)[
          #block(below: 0.3em)[#strong(filename)]
          #if info != "" {
            text(style: "italic", size: 0.8em, fill: luma(100))[#info]
          }
        ]
      }
    )
    
    // Render the body with left AND right borders
    block(
      stroke: (left: 1pt + luma(200), right: 1pt + luma(200)),
      inset: (left: 1em, right: 1em, y: 0.5em),
      width: 100%,
      body
    )
  })
}

// Helper for hidden tracking figures
#let tracking-figure(kind, caption, numbering: "1", supplement:auto) = {
  // We place it in a zero-height block to hide it visually but keep it in the DOM for outlines
  block(height: 0pt, width: 0pt,
    hide(figure(
      kind: kind,
      caption: caption,
      supplement: supplement,
      numbering: numbering,
      outlined: true,
    )[])
  )
}

#let design-note(title) = {
  // Unnumbered heading visually
  heading(level: 2, numbering: none)[Design Note: #title]
  // Hidden figure for list generation
  tracking-figure("design-note", title, supplement: none, numbering: none)
}

#let challenges() = {
  // Unnumbered heading visually
  heading(level: 2, numbering: none)[Challenges]
  
  // Hidden figure for list generation
  // Use context to grab the actual Chapter number (Heading Level 1 counter)
  context {
    let ch-num = counter(heading).at(here()).first()
    // Force the numbering to return the specific chapter number string
    tracking-figure("challenge", "Challenges", supplement: "Chapter", numbering: _ => str(ch-num))
  }
}

#let list-of-design-notes = {
  heading(level: 1, numbering: none, outlined: false)[List of Design Notes]
  columns(2, outline(title: none, target: figure.where(kind: "design-note")))
}

#let list-of-challenges = {
  heading(level: 1, numbering: none, outlined: false)[List of Challenges]
  columns(2, outline(title: none, target: figure.where(kind: "challenge")))
}

// Wrapper for the main Table of Contents
#let toc(depth: 2) = {
  heading(level: 1, numbering: none, outlined: false)[Contents]
  columns(2, outline(title: none, depth: depth))
}

// Helper for Front Matter (TOC, Lists, etc.)
// Sets margins for maximum space, but lets lists handle their own column layout
// Also configures "i" (Roman) numbering and simple headers
#let frontmatter(body) = {
  set page(
    numbering: "i",
    margin: (x: 1in, y: 1in), // Narrower, symmetric margins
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
#let dedication(body) = {
  page(header: none, footer: none, margin: (x: 1in, y: 1in))[
    #v(1fr)
    #align(center + horizon)[
      #text(style: "italic", size: 12pt, body)
    ]
    #v(2fr)
  ]
}

// Custom Quote/Epigraph Environment
#let blockquote(attribution: none, body) = {
  pad(y: 1.5em)[
    #block[
      #set text(style: "italic")
      // Hanging opening quote placed to the left of the content
      #place(dx: -0.5em)[“]#body”
    ]
    #if attribution != none {
      align(right)[
        #set text(style: "normal")
        --- #attribution
      ]
    }
  ]
}
