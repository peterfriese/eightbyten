#import "@preview/marginalia:0.3.1" as marginalia
/// Places a sidenote in the wide margin.
///
/// - body (content): The content of the note.
/// - ..args: Additional arguments passed to `marginalia.note` (e.g. `dy` for vertical adjustment).
#let note(body, ..args) = {
  marginalia.note(..args, numbering: none)[
    #set text(size: 8pt)
    #body
  ]
}
#import "utils.typ" as utils: tracking-figure, get-margin-align

#let chapter-eyebrow = state("chapter-eyebrow", none)
#let chapter-numbering = state("chapter-numbering", auto)

/// Creates a Chapter heading (Level 2) with optional eyebrow text.
///
/// - title (content | string): The chapter title.
/// - eyebrow (string | none): Optional text displayed above the title (e.g., "Chapter 1").
/// - numbering (auto | none | function): Custom numbering logic.
/// - outlined (boolean): Whether to include this chapter in the table of contents.
#let chapter(title, eyebrow: none, numbering: auto, outlined: true) = {
  chapter-eyebrow.update(eyebrow)
  chapter-numbering.update(numbering)
  let heading-args = (level: 2, outlined: outlined)
  if numbering != auto {
    heading-args.insert("numbering", numbering)
  }
  [#heading(..heading-args)[#title] <chapter>]
}

/// Creates a Part heading (Level 1).
///
/// Moves to a new page (weakly) and increments the part counter.
///
/// - title (content | string): The part title.
#let part(title) = {
  pagebreak(weak: true)
  // Reset chapter counter when starting a new part? 
  // Customarily parts might reset chapters, but user didn't ask. 
  // We'll just step the part counter.
  chapter-eyebrow.update(none)
  chapter-numbering.update(auto)
  counter("part").step()
  [#heading(level: 1, supplement: "Part", numbering: none)[#title] <part>]
}

/// Creates a Section heading (Level 3).
///
/// - title (content | string): The section title.
#let section(title) = {
  context {
    let numbering = chapter-numbering.get()
    if numbering == none {
      heading(level: 3, numbering: none)[#title]
    } else {
      heading(level: 3)[#title]
    }
  }
}

/// Creates a Subsection heading (Level 4).
///
/// - title (content | string): The subsection title.
#let subsection(title) = {
  context {
    let numbering = chapter-numbering.get()
    if numbering == none {
      heading(level: 4, numbering: none)[#title]
    } else {
      heading(level: 4)[#title]
    }
  }
}

/// Creates a Sub-subsection heading (Level 5).
///
/// - title (content | string): The sub-subsection title.
#let subsubsection(title) = {
  context {
    let numbering = chapter-numbering.get()
    if numbering == none {
      heading(level: 5, numbering: none)[#title]
    } else {
      heading(level: 5)[#title]
    }
  }
}

/// Creates an Appendix heading (Level 2).
///
/// Uses Roman numbering (I, II, III) by default.
///
/// - title (content | string): The appendix title.
#let appendix(title) = {
  // Appendices use Roman numbering (I, II...) per user request
  chapter-eyebrow.update(none)
  chapter-numbering.update(auto)
  heading(level: 2, numbering: (..nums) => numbering("I", nums.pos().last()), supplement: "Appendix")[#title]
}

/// Creates a Special Appendix heading (Level 2).
///
/// Used for unnumbered sections like Glossary, Bibliography, Index.
///
/// - title (content | string): The appendix title.
#let special-appendix(title) = {
  // Special unnumbered appendices (Glossary, Index, Bibliography)
  // These should appear in TOC and have headers, but no numbering.
  chapter-eyebrow.update(none)
  chapter-numbering.update(none)
  [#heading(level: 2, numbering: none, supplement: "Appendix")[#title] <special-appendix>]
}

/// Creates an unnumbered Part page for the Appendices section.
///
/// - title (content | string): The part title (e.g. "Appendices").
#let appendix-part(title) = {
  // Unnumbered part page for Appendices (no "PART n" prefix)
  chapter-eyebrow.update(none)
  [#heading(level: 1, numbering: none, supplement: "Part")[#title] <appendix-part>]
}

// Define the snippet function
/// Renders a code snippet block with filename info in the margin.
///
/// - filename (string): The filename to display in the margin. When `source`
///   is provided and `filename` is empty, it is auto-derived from the path.
/// - info (string): Additional info displayed below the filename.
/// - source (path, none): A `path()` to a source file. Use `path("file.swift")`
///   at the call site — the path resolves relative to the calling file. The
///   package reads the file and auto-detects the language from the extension.
///   Requires Typst 0.15+.
/// - body (content, none): Inline content block (used when source is none).
///   Captured via `..args` to avoid Typst content-block parsing issues
///   with optional body parameters.
#let snippet(filename: "", info: "", source: none, ..args) = {
  // Extract the optional body content block from positional arguments.
  let pos = args.pos()
  let body = if pos.len() > 0 { pos.first() } else { none }

  let (rendered, display-filename) = if source != none {
    let auto-filename = if filename == "" {
      let path-str = repr(source)
      let inner = path-str.slice(5, path-str.len() - 1)
      let parts = inner.split("/")
      parts.last()
    } else { filename }

    let ext = {
      let parts = auto-filename.split(".")
      if parts.len() > 1 { parts.last() } else { "txt" }
    }
    let lang = if ext == "swift" { "swift" }
               else if ext == "py" { "python" }
               else if ext in ("sh", "bash") { "bash" }
               else if ext in ("rs", "rust") { "rust" }
               else if ext == "js" { "javascript" }
               else if ext == "ts" { "typescript" }
               else if ext in ("json", "jsonc") { "json" }
               else { ext }

    (raw(read(source), lang: lang), auto-filename)
  } else {
    (body, filename)
  }

  block(breakable: false, width: 100%, {
    note(
      dy: 1.9em,
      context {
        let alignment = utils.get-margin-align(here())
        align(alignment)[
          #block(below: 0.3em)[#strong(display-filename)]
          #if info != "" {
            text(style: "italic", size: 0.8em, fill: luma(100))[#info]
          }
        ]
      }
    )
    
    block(
      stroke: (left: 1pt + luma(200), right: 1pt + luma(200)),
      inset: (left: 1em, right: 1em, y: 0.5em),
      width: 100%,
      rendered
    )
  })
}

// The `image` parameter on `codeshot` shadows the built-in `image()` function,
// so we capture the built-in here to render the screenshot path.
#let image-fn = image

/// Renders a code snippet block with optional screenshot and caption in the margin.
///
/// Behaves exactly like `snippet`, but can additionally show a screenshot
/// (and caption) stacked beneath the filename/info in the margin, so the code
/// block (main column) and its screenshot (margin column) render side-by-side
/// as one aligned unit. When `image` is `none`, this is identical to `snippet`.
///
/// - filename (string): The filename to display in the margin. When `source`
///   is provided and `filename` is empty, it is auto-derived from the path.
/// - info (string): Additional info displayed below the filename.
/// - source (path, none): A `path()` to a source file. Use `path("file.swift")`
///   at the call site — the path resolves relative to the calling file. The
///   package reads the file and auto-detects the language from the extension.
///   Requires Typst 0.15+.
/// - image (str, path, none): Optional screenshot. Sized to fill the margin
///   column. Pass `path("shot.png")` to resolve relative to the calling file.
/// - caption (content, none): Optional caption shown as italic small text
///   beneath the screenshot. Ignored when `image` is `none`.
/// - body (content, none): Inline content block (used when source is none).
///   Captured via `..args` to avoid Typst content-block parsing issues
///   with optional body parameters.
#let codeshot(filename: "", info: "", source: none, image: none, caption: none, ..args) = {
  // Extract the optional body content block from positional arguments.
  let pos = args.pos()
  let body = if pos.len() > 0 { pos.first() } else { none }

  let (rendered, display-filename) = if source != none {
    let auto-filename = if filename == "" {
      let path-str = repr(source)
      let inner = path-str.slice(5, path-str.len() - 1)
      let parts = inner.split("/")
      parts.last()
    } else { filename }

    let ext = {
      let parts = auto-filename.split(".")
      if parts.len() > 1 { parts.last() } else { "txt" }
    }
    let lang = if ext == "swift" { "swift" }
               else if ext == "py" { "python" }
               else if ext in ("sh", "bash") { "bash" }
               else if ext in ("rs", "rust") { "rust" }
               else if ext == "js" { "javascript" }
               else if ext == "ts" { "typescript" }
               else if ext in ("json", "jsonc") { "json" }
               else { ext }

    (raw(read(source), lang: lang), auto-filename)
  } else {
    (body, filename)
  }

  block(breakable: false, width: 100%, {
    note(
      alignment: "top",
      dy: 1.9em,
      context {
        let alignment = utils.get-margin-align(here())
        align(alignment)[
          #block(below: 0.3em)[#strong(display-filename)]
          #if info != "" {
            text(style: "italic", size: 0.8em, fill: luma(100))[#info]
          }
          #if image != none {
            block(above: 0.3em)[
              #image-fn(image, width: 100%)
            ]
            if caption != none {
              text(style: "italic", size: 0.8em, fill: luma(100))[#caption]
            }
          }
        ]
      }
    )

    block(
      stroke: (left: 1pt + luma(200), right: 1pt + luma(200)),
      inset: (left: 1em, right: 1em, y: 0.5em),
      width: 100%,
      rendered
    )
  })
}

/// Places a figure in the wide margin.
///
/// Wraps `marginalia.notefigure`.
///
/// - ..args: Arguments passed to `notefigure` (e.g. caption, scope).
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

/// Creates a "Design Note" block.
///
/// This is a tracked element that can be listed using `list-of-design-notes`.
///
/// - title (content | string): The title of the note.
#let design-note(title) = {
  // Unnumbered heading visually
  heading(level: 3, numbering: none)[Design Note: #title]
  // Hidden figure for list generation
  tracking-figure("design-note", title, supplement: none, numbering: none)
}

/// Creates a "Challenges" block.
///
/// This is a tracked element that can be listed using `list-of-challenges`.
/// Automatically references the current chapter number.
#let challenges() = {
  // Unnumbered heading visually
  heading(level: 3, numbering: none)[Challenges]
  
  // Hidden figure for list generation
  // Use context to grab the actual Chapter number (Heading Level 2 counter)
  context {
    let counts = counter(heading).at(here())
    let ch-num = if counts.len() >= 2 { counts.at(1) } else { counts.last() }
    // Force the numbering to return the specific chapter number string
    tracking-figure("challenge", "Challenges", supplement: "Chapter", numbering: _ => str(ch-num))
  }
}

/// Generates a list of all "Design Note" blocks in the document.
#let list-of-design-notes = {
  heading(level: 1, numbering: none, outlined: false)[List of Design Notes]
  columns(2, outline(title: none, target: figure.where(kind: "design-note")))
}

/// Generates a list of all "Challenges" blocks in the document.
#let list-of-challenges = {
  heading(level: 1, numbering: none, outlined: false)[List of Challenges]
  columns(2, outline(title: none, target: figure.where(kind: "challenge")))
}

// Custom Quote/Epigraph Environment
/// Renders a blockquote with optional attribution.
///
/// - attribution (content | string | none): The author or source of the quote.
/// - body (content): The quote content.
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

// Index Generation
#import "@preview/in-dexter:0.7.2" as in-dexter

/// Generates a 3-column index with custom formatting.
///
/// Use this in the backmatter of your document. It automatically handles
/// setting symmetric page margins and configuring the heading styles for
/// the index title and letter groups.
///
/// - title (content | string): The title of the index section (e.g., "Index"). 
///   If set to `none`, no title heading is generated.
/// - ..args: Additional arguments passed to `in-dexter.make-index`.
#let make-index(title: none, ..args) = {
  // Use symmetric margins for the index pages to maximize available width.
  set page(margin: (inside: 1in, outside: 1in, y: 1in))
  
  // Custom styling for the Index main title (Level 1).
  // Overrides the default Tufte styling to center/bold it appropriately.
  show heading.where(level: 1): it => {
      v(4em)
      text(size: 36pt, weight: "bold", it.body)
      v(2em)
  }

  // Compact styling for Letter groups (Level 2) generated by existing index tools.
  // Ensures they don't trigger page breaks or excessive spacing.
  show heading.where(level: 2): it => {
      block(below: 0.5em, above: 1em)[#text(size: 14pt, weight: "bold", it.body)]
  }

  // Render the main Index title.
  if title != none {
      heading(level: 1, numbering: none)[#title]
  }

  // Generate the index content in three columns.
  columns(3)[     
     #in-dexter.make-index(
      use-bang-grouping: true,
      use-page-counter: true,
      sort-order: upper,
      range-delimiter: [--],
    )
]  
}

