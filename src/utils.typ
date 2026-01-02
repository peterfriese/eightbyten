#import "@preview/marginalia:0.3.1" as marginalia
#import marginalia: note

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
