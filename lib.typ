#import "@preview/marginalia:0.3.1" as marginalia
#import marginalia: note, wideblock

#let notefigure = marginalia.notefigure.with(
  show-caption: (_, caption) => {
    if type(caption) == content and caption.has("body") {
      caption.body
    } else {
      caption
    }
  }
)

#let note = marginalia.note.with(
  numbering: none
)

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
         if calc.odd(here().page()) {
           // Recto (Odd): Title and Page Number on Right
           // Marginalia handles margin placement (Right on Odd book)
           // We just need to align the body content to the right.
           marginalia.header(
             align(right, title), 
             align(right, page-num)
           ) 
         } else {
           // Verso (Even): Default (Title Left, Page Num Left/Margin Left?)
           // User said Verso is good.
           marginalia.header(
             title, 
             page-num
           )
         }
      }
    },
  )

  // Set the document title and author.
  set document(author: authors, title: title)
  
  // Initialize marginalia
  show: marginalia.setup.with(
    inner: ( far: 25mm, width: 0mm, sep: 0mm ),
    outer: ( far: 15mm, width: 45mm, sep: 5mm ),
    // top: 2.5cm,
    // bottom: 2.5cm,
    book: book,
    // clearance: 12pt,
  )

  show: marginalia.show-frame

  
  // Set basic text properties
  set text(font: "IBM Plex Serif", lang: "en")
  show heading: set text(font: "IBM Plex Sans")
  show raw: set text(font: "IBM Plex Mono")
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
