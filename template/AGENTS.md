# EightByTen Template Agent Guide

## Overview

This template uses the **EightByTen** package to create beautiful Tufte-style books in Typst. It features wide margins for sidenotes (`#note`), semantic book structure (Parts, Chapters), and automated table of contents and headers.

## Package API

Since the package source code is not directly accessible when using the template, use this reference for available functions and parameters.

### Configuration (`eightbyten`)
The main show rule that configures the document.

*   `title` (string): The book title.
*   `authors` (array<string>): List of author names.
*   `publisher` (string): Publisher name.
*   `isbn` (string): ISBN identifier.
*   `book` (boolean): `true` enables mirrored margins (recto/verso) for printing.
*   `paper` (string): Paper size, e.g., "8in x 10in", "us-letter". Defaults to 8x10.
*   `fonts` (dictionary): Font families. Defaults to IBM Plex suite.
    *   `serif`: Body text.
    *   `sans`: Headings and UI.
    *   `mono`: Code blocks.
*   `sizes` (dictionary): Type scale sizes. Keys: `body` (9.5pt), `h1` (28pt), `h1-lg` (64pt), `eyebrow` (10pt), `small` (8pt).
*   `debug` (boolean): Draws layout frames for debugging margins.
*   `codly-support` (boolean): Enables beautiful code block styling.

### Structure

*   `#frontmatter[body]`, `#mainmatter[body]`, `#backmatter[body]`: **Required** semantic wrappers for the document sections. They handle page numbering (Roman/Arabic) and headers.

> [!IMPORTANT]
> **Avoid Standard Headings for Structure**
> Do **not** use standard Typst heading syntax (e.g., `= Part`, `== Chapter`) for top-level structural elements.
> You **MUST** use the provided wrapper functions (`#part`, `#chapter`, `#appendix`) because they manage essential internal state such as:
> *   Resetting counters and page logic.
> *   Managing "eyebrow" text.
> *   Setting specific labels that drive the Tufte layout headers and footers.
>
> You *may* use standard headings (`=== Section`, `==== Subsection`) for content *within* a chapter if you prefer, as `#section` and `#subsection` are simple wrappers.

*   `#dedication(content)`: Creates a vertically and horizontally centered dedication page (use inside `#frontmatter`).
*   `#part(title)`: Starts a new Part (Level 1). Resets the page logic.
*   `#chapter(title, eyebrow: none, numbering: auto, outlined: true)`: Starts a new Chapter (Level 2).
    *   `eyebrow`: Optional superscript-like text above the title.
    *   `numbering`: Custom numbering logic (or `none`).
    *   `outlined`: Set to `false` to hide from TOC.
*   `#section(title)`: Level 3 heading.
*   `#subsection(title)`: Level 4 heading.
*   `#appendix(title)`: Starts a numbered Appendix (A, B, C...).
*   `#special-appendix(title)`: Starts an unnumbered section in the backmatter (e.g., Bibliography, Index).
*   `#appendix-part(title)`: A Part divider specifically for the Appendices section.

### Content Blocks

*   `#note(content, dy: 0pt)`: Places content in the wide margin (sidenote).
    *   `dy`: adjust vertical position (e.g., `dy: -2em`).
*   `#notefigure(content, caption: ...)`: Places a figure in the wide margin.
*   `#wideblock(content)`: A block that spans the full width (main column + margin).
*   `#snippet(filename: "name", info: "desc", body)` / `#snippet(source: path("file.swift"))`: A code block with a filename label in the margin. Can either show inline code via a trailing content block, or read an external file via a `path()` (Typst 0.15+). When `source` is provided, the filename is auto-derived and the language is detected from the extension.
*   `#codeshot(filename: "name", info: "desc", image: none, caption: none, [body])` / `#codeshot(source: path("file.swift"), image: path("shot.png"), caption: "Caption")`: Like `#snippet`, but also displays an optional screenshot and caption beneath the filename in the margin, so the code block and screenshot render side-by-side. When `image` is `none`, this is identical to `#snippet`.
*   `#design-note(title)`: A tracked note about design decisions.
*   `#challenges()`: A specific block listing challenges for the current chapter.
*   `#blockquote(attribution: "Author", body)`: A styled blockquote with optional attribution.

### Indices

*   `#make-index(title: "Index")`: Generates the index from `#index()` markers.
*   `#list-of-design-notes`: Generates a list of all design notes.
*   `#list-of-challenges`: Generates a list of all challenges.

## Directory Structure

*   `main.typ`: The root document. Configures the package and includes content sections.
*   `frontmatter.typ`: Introduction, TOC, and other preliminary content.
*   `mainmatter.typ`: Core content, usually divided into Parts and Chapters.
*   `backmatter.typ`: Appendices, Bibliography, and Index.
*   `chapters/`: Individual chapter content files.
*   `parts/`: Part files (optional, for parts with intro text).

## Configuration

In `main.typ`, the `#show: eightbyten.with(...)` rule controls the document settings.
Default values for fonts, colors, and sizes are defined in `src/config.typ`. You can inspect this file to see the standard presets.

```typ
#show: eightbyten.with(
  title: "My Awesome Book",
  authors: ("Jane Doe",),
  publisher: "Tech Press",
  isbn: "978-0-000-00000-0",
  book: true,
  
  // Design settings
  paper: "8in x 10in", // or "us-letter", "a4"
  fonts: (
    serif: "IBM Plex Serif",
    sans: "IBM Plex Sans",
    mono: "Source Code Pro"
  ),
  debug: false, // Set to true to see layout frames
  codly-support: true, // Enable/Disable code block styling

  // Metadata
  repository: "https://github.com/your-username/your-repo",
  printer-info: "Printed in the Void."
)
```

## Document Structure

Wrap your content in `frontmatter`, `mainmatter`, and `backmatter`.

```typ
#frontmatter[
  #dedication[To the reader.]
  #toc()
]

#mainmatter[
#mainmatter[
  #include "parts/01-beginning.typ"
]
```

### Parts with Text
Parts can now be defined in their own files (e.g., `parts/01-beginning.typ`) to include introductory text before the chapters:

```typ
#part("Foundations")

This part introduces the core concepts...

#include "../chapters/01-basics.typ"
```
]

#backmatter[
  #appendix-part("Appendices")
  #include "chapters/99-appendix.typ"
]
```

## Writing Content

### Chapters and Sections
Use standard Typst headings.

```typ
#chapter("Introduction")

#section("Section Header")
#subsection("Subsection")
```

**Chapter with Eyebrow:**
You can add an "eyebrow" (superscript-like title) above the main chapter title:

```typ
#chapter("Typography", eyebrow: "Design Principles")
```

### Appendices
In the backmatter, use:

```typ
#appendix("My Appendix")
// Regular numbered appendix (e.g., Appendix A)

#special-appendix("Glossary")
// Unnumbered appendix (e.g., Glossary, Index)
```

### Marginalia
Tufte layouts rely heavily on the margin.

**Sidenotes:**
```typ
This is some text.#note[This is a sidenote that appears in the wide margin.]
```

**Margin Figures:**
```typ
#notefigure(
  image("figures/example.png"),
  caption: [This figure sits in the margin.]
)
```

### Layout Elements

**Wide Content:**
Use `#wideblock` to span the main column and the margin (e.g., for large tables or code).

```typ
#wideblock[
  #table(columns: 4, ...)
]
```

**Code Blocks:**
Standard markdown-like syntax, automatically styled with `codly`.

````typ
```rust
fn main() {
    println!("Hello World!");
}
```
````


**Custom Blocks:**

- **Snippet**: A file-like block with a filename and optional info.
  ```typ
  // Inline code (traditional pattern)
  #snippet(filename: "main.rs", info: "The entry point")[
    ... code ...
  ]

  // From external file (Typst 0.15+ path type)
  #snippet(source: path("../code/main.rs"), info: "The entry point")
  // filename auto-derived, language auto-detected
  ```

- **Codeshot**: A code block with an optional screenshot in the margin.
  ```typ
  // With inline code and screenshot
  #codeshot(filename: "ContentView.swift", info: "Main view", image: path("screenshot.png"), caption: [Figure 1: Result])[
    struct ContentView: View { ... }
  ]

  // From external file with screenshot
  #codeshot(source: path("../code/main.rs"), info: "Example", image: path("out.png"))
  // filename and language auto-detected
  ```

- **Blockquote**: A styled quote with optional attribution.
  ```typ
  #blockquote(attribution: "Author")[
    This is a profound quote.
  ]
  ```

- **Design Note**: A tracked note for design decisions (generates a list).
  ```typ
  #design-note("Color Palette")
  We chose blue because...
  ```

- **Challenges**: A tracked challenge block (generates a list).
  ```typ
  #challenges()
  1. First challenge...
  ```

### Lists and Indices
You can generate lists of the custom blocks:

```typ
#list-of-design-notes
#list-of-challenges
```

### Indices
To create an index:
1.  Mark items in your text using `#index("Term")` (from `in-dexter`).
2.  Generate the index in the backmatter using `#make-index()`.

```typ
#make-index(title: "Index")
```

See `src/structs.typ` for full documentation on `make-index` parameters.

## Compilation

To compile the book, use the provided `justfile` (recommended):
*   `just build`: Compiles `main.typ` to `main.pdf`.
*   `just watch`: Watches for changes and continuously recompiles.
*   `just install-fonts`: Downloads configured fonts to the local `fonts/` directory. Supports Google Fonts, IBM Plex (from Release), and Apple Fonts (automated on macOS).

Alternatively, use the raw CLI:
`typst compile main.typ`
