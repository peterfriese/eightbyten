#import "@local/eightbyten:0.3.0": *

#chapter("Features", eyebrow: "Showcase")

This chapter demonstrates the key features of the `eightbyten` package, including marginalia, code snippets, and special blocks.

#section("Marginalia")

You can add side notes using the `#note`#index("Marginalia") command. #note[This is a margin note. It's great for adding context without breaking the flow of the main text.] These notes appear in the wide margins, characteristic of the Tufte#index("Tufte") style.

#lorem(50)

#section("Code Snippets")

Use the `#snippet` function to display code with a filename label in the margin. It supports two modes: inline content blocks (the traditional pattern) and reading from external files via `source: path(...)` (Typst 0.15+). In file mode, the filename is auto-derived from the path and the language is detected from the extension.

#subsection("Inline Body")

The simplest usage: a content block with a filename and optional info.

#snippet(filename: "hello.rs", info: "Rust Example")[
```rust
fn main() {
    println!("Hello, World!");
}
```
]

You can skip the filename or info — they're both optional:

#snippet(info: "Just info, no filename")[
  This is a bare snippet with only an info string.
]

#snippet()[
  A snippet with no filename and no info at all — just the code.
]

#subsection("From File (path)")

Pass a `path()` and the package reads the file for you. The language is auto-detected from the extension and the filename label is derived from the path:

#snippet(source:   path("../code/hello.swift"))

Add an info string to annotate what you're showing:

#snippet(source:   path("../code/hello.swift"), info: "The canonical example")

Override the auto-derived filename if you want a different label in the margin:

#snippet(source:   path("../code/fib.py"), filename: "fibonacci.py", info: "Renamed in margin")

#section("Wide Blocks")

Sometimes content needs more space. The `#wideblock` function allows content to span the full width of the text block plus the margin.

#wideblock(
  rect(width: 100%, height: 60pt, fill: luma(240), stroke: 1pt + luma(200))[
    #align(center+horizon)[This content spans the full available width.]
  ]
)

#section("Blockquotes")

You can use the `#blockquote` function to feature a quote.

#blockquote(attribution: "The Author")[
  Simplicity is the ultimate sophistication.
]

#section("Admonitions")

You can also use special "Design Notes" and "Challenges" blocks, which are automatically collected into lists in the frontmatter.

#design-note("Consistency")
Consistency is key in design. Use the same spacing and typography throughout your book to create a cohesive experience.

#lorem(40)

#challenges()

1.  Try adding a new chapter to this template.
2.  Experiment with different fonts in `main.typ`.
3.  Add a new "Design Note" and check the frontmatter.
