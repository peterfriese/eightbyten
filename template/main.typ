// Use this import when developing the package locally or using the template from the repo:
// #import "../lib.typ": *
// Use this import when using the package from the registry:
#import "@local/eightbyten:0.1.0": *

#show: eightbyten.with(
  title: "Book Template",
  authors: ("Your Name",),
  publisher: "Your Publisher",
  book: true,
  debug: false,
  isbn: "978-0-000-00000-0",
  printer-info: "Printed in the Void.",
  fonts: (
    serif: "IBM Plex Serif",
    sans: "IBM Plex Sans",
    mono: "IBM Plex Mono"
  )
)

#frontmatter[
  #dedication[
    To the user, who will fill these pages with great ideas.
  ]
  
  #toc()
  #pagebreak()
  #list-of-design-notes
  #pagebreak()
  #list-of-challenges
]

#pagebreak()
#counter(page).update(1)

// Codly is now initialized by the template.
// function `codly` must be imported if you want to override settings:
#import "@preview/codly:1.3.0": codly
// You can override settings here if needed:
#codly(
  zebra-fill: none,
  display-name: false,
  display-icon: false,
  stroke: none,
  breakable: false,
)

#part("The Beginning")

#include "chapters/01-introduction.typ"

#part("The Features")

#include "chapters/02-features.typ"
#include "chapters/03-figures.typ"

#appendix-part("Appendices")
#include "chapters/99-appendix.typ"

#include "backmatter.typ"
