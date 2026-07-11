// Use this import when using the package from the registry:
#import "@local/eightbyten:0.2.1": *

// Or use this import when developing the package locally:
// #import "../lib.typ": *

#frontmatter[
  #dedication[
    To the user, who will fill these pages with great ideas.
  ]
  
  #include "chapters/00-preface.typ"
  #pagebreak()

  #toc()
  #pagebreak()
  #list-of-design-notes
  #pagebreak()
  #list-of-challenges
]
