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

#let eightbyten(
  title: "Eight by Ten",
  authors: (),
  book: true,
  body
) = {
  set page(width: 8in, height: 10in)

  set page(
    header: context {
      let page-num = counter(page).display()
      if here().page() > 1 {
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
    inner: ( far: 20mm, width: 0mm, sep: 0mm ),
    outer: ( far: 5mm, width: 45mm, sep: 5mm ),
    // top: 2.5cm,
    // bottom: 2.5cm,
    book: book,
    // clearance: 12pt,
  )

  show: marginalia.show-frame

  
  // Set basic text properties
  set text(font: "IBM Plex Sans", lang: "en")
  
  // Just show the body
  body
}
