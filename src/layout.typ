#let current-sans-font = state("current-sans-font", "IBM Plex Sans")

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
