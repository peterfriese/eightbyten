# EightByTen Book Template

Welcome to the **EightByTen** book template! This template is designed to help you write beautiful Tufte-style books using Typst. It features wide margins for sidenotes, distinct typography, and a semantic structure perfect for technical books or long-form content.

## Getting Started

### Prerequisites

1.  **Typst**: Make sure you have Typst installed. [Get Typst](https://typst.app).
  // ...
  fonts: (
    serif: "IBM Plex Serif",
    sans: "IBM Plex Sans",
    mono: "Source Code Pro" 
    // Or for Apple style:
    // serif: "New York", sans: "SF Pro", mono: "SF Mono"
  ),
  // ...

### Installation

If you are using this template from a local clone of the package repository, ensure the package is installed:

```sh
# From the root of the repo
just install
```

To install the required fonts locally (into a `fonts/` folder):

```sh
just install-fonts                  # Install default fonts (IBM Plex + Source Code Pro)
just install-fonts "SF Pro"         # Get instructions for Apple Fonts
```

Only official sources are used:
*   **IBM Plex**: Official GitHub Release (Static TTF).
*   **Source Code Pro**: Official Adobe GitHub Release (Static TTF).
*   **Google Fonts**: Official GitHub Repository.
*   **Apple Fonts**: Automated installation on macOS (from Apple Developer CDN); manual instructions otherwise.

### Compilation

You can use `just` to build and watch your project (recommended), or run raw Typst commands.

**Using Just** (Recommended):

```sh
just build      # Compile the book
just watch      # Watch for changes
just open       # Open the PDF
just clean      # Remove generated PDF
```

**Using Typst directly**:

To compile your book:

```sh
typst compile main.typ --font-path fonts
```

To watch for changes and automatically recompile:

```sh
typst watch main.typ --font-path fonts
```

## Project Structure

*   **`main.typ`**: The entry point. This is where you configure the book's metadata (title, author) and include the main sections.
*   **`frontmatter.typ`**: Contains the title page (handled automatically), table of contents, and dedication.
*   **`mainmatter.typ`**: The body of your book. Includes Parts and Chapters.
*   **`backmatter.typ`**: Appendices, Bibliography, and Index.
*   **`chapters/`**: Directory for your chapter content files.
*   **`parts/`**: Directory for part wrapper files (optional, but recommended for parts with intro text).

## Usage Guide

### Defining Structure

One key rule of this template: **Use the wrapper functions.**

Instead of standard heading syntax (like `= Chapter 1`), use the semantic functions provided by the package. This ensures that counters, headers, and page breaks behave correctly.

*   **Parts**: Use `#part("Title")`.
*   **Chapters**: Use `#chapter("Title")`. You can also add an eyebrow line: `#chapter("Layout", eyebrow: "Fundamentals")`.
*   **Sections**: Use `#section("Title")`, `#subsection("Title")`, etc.

### Writing in the Margins

This template excels at marginalia (notes in the wide margin).

*   **Sidenotes**: Use `#note[Your text here.]`.
    *   *Tip*: You can adjust the vertical position using `dy`, e.g., `#note(dy: -2em)[...]`.
*   **Margin Figures**: Use `#notefigure(image("file.png"), caption: [Description])`.

### Special Blocks

*   **Wide Blocks**: For content that needs more space (like a large code block or table), use `#wideblock[...]`. It spans the main column AND the margin.
*   **Code Snippets**: Use `#snippet(filename: "main.rs", info: "Entry Point", [code...])` to show a file listing with a label in the margin. Or reference an external file: `#snippet(source: path("../code/main.rs"))` (Typst 0.15+ with auto-detected language and filename).
*   **Code Screenshots**: Use `#codeshot(source: path("file.swift"), image: path("shot.png"), caption: [Figure 1])` to display a code block alongside a screenshot in the margin.
*   **Blockquotes**: Use `#blockquote(attribution: "Author")[Quote text]` for improved aesthetics.

### Indices and Lists

The template supports tracking distinct elements:

*   **Design Notes**: Mark a design decision with `#design-note("Decision Title")`.
*   **Challenges**: Mark an exercise with `#challenges()`.

You can generate lists of these items in your frontmatter using `#list-of-design-notes` or `#list-of-challenges`.

## Configuration

Open `main.typ` to customize your book:

```typ
#show: eightbyten.with(
  title: "My Great Book",
  authors: ("Your Name",),
  paper: "8in x 10in", // or "a4", "us-letter"
  debug: false,      // Set to true to see layout boxes
  // ...
)
```

## For AI Assistants

This template includes an `AGENTS.md` file. If you are using an AI coding assistant (like Gemini, Cursor, or Windsurf), this file tells them exactly how to structure your book and use the package's features.
