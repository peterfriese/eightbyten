// Default configuration values for eightbyten

/// Default font families used throughout the template.
///
/// - serif: Main body text font.
/// - sans: Heading and UI font.
/// - mono: Code block font.
#let default-fonts = (
  serif: "IBM Plex Serif",
  sans: "IBM Plex Sans",
  mono: "IBM Plex Mono",
)

/// Default color palette.
///
/// - text: Main text color.
/// - muted: Secondary/muted text color.
#let default-colors = (
  text: black,
  muted: luma(60%),
)

/// Default type scale sizes.
///
/// - body: Body text size.
/// - h1: Chapter title size.
/// - h1-lg: Large number size (e.g. for Part numbers).
/// - eyebrow: Eyebrow/super-heading size.
/// - small: Sidenote/caption size.
#let default-sizes = (
  body: 9.5pt,
  h1: 28pt,
  h1-lg: 64pt,
  eyebrow: 10pt,
  small: 8pt,
)

/// Default page margins.
///
/// - inner: Tufte-style inner margin configuration (far connection).
/// - outer: Tufte-style outer margin configuration (wide margin).
/// - frontmatter: Symmetric margins for frontmatter pages.
#let default-margins = (
  inner: (far: 25mm, width: 0mm, sep: 0mm),
  outer: (far: 15mm, width: 45mm, sep: 5mm),
  frontmatter: (x: 1in, y: 1in),
)
