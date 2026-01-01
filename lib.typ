#import "@preview/marginalia:0.3.1" as marginalia
#import marginalia: note, wideblock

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

#let chapter(title, eyebrow: none) = {
  chapter-eyebrow.update(eyebrow)
  [= #title]
}

#let eightbyten(
  title: "Eight by Ten",
  authors: (),
  book: true,
  body
) = {
  set page(width: 8in, height: 10in)

  set page(
    header: context {
      set text(font: "IBM Plex Sans")
      let page-num = counter(page).display()
      let headings = query(selector(heading.where(level: 1)))
      let is-chapter-page = headings.any(h => h.location().page() == here().page())

      if here().page() > 1 and not is-chapter-page {
         // We query for the nearest preceding chapter and section headings.
         // This allows us to display dynamic headers like "Chapter 2: Variables" or "2.3 Scope".
         let current-chapter = query(selector(heading.where(level: 1)).before(here()))
         let current-section = query(selector(heading.where(level: 2)).before(here()))
         
         if calc.odd(here().page()) {
           // Recto (Odd): "NN.M SECTION TITLE"
           let content = if current-section.len() > 0 {
             let sec = current-section.last()
             let result = counter(heading).at(sec.location())
             let num = numbering(heading.numbering, ..result)
             [#num #upper(sec.body)]
           } else {
             // Fallback if no section yet (or allow empty?)
             "" 
           }
           
           marginalia.header(
             align(right, content), 
             align(right, page-num)
           ) 
         } else {
           // Verso (Even): "CHAPTER NN: CHAPTER TITLE"
           let content = if current-chapter.len() > 0 {
             let ch = current-chapter.last()
             let result = counter(heading).at(ch.location())
             let num = numbering(heading.numbering, ..result)
             [CHAPTER #num: #upper(ch.body)]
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

  // show: marginalia.show-frame

  
  // Set basic text properties
  // Typography: IBM Plex Family
  set text(font: "IBM Plex Serif", lang: "en", size: 9.5pt)
  show heading: set text(font: "IBM Plex Sans")
  show raw: set text(font: "IBM Plex Mono")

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

  show heading.where(level: 1): it => {
    pagebreak(weak: true)
    v(20%)
    
    set text(font: "IBM Plex Sans")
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
         #text(size: 64pt, weight: "extralight", fill: text.fill.lighten(30%))[
            #counter(heading).display()
         ]
      ]
    )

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
