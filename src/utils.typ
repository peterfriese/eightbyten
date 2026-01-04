#import "@preview/marginalia:0.3.1" as marginalia
#import marginalia: note

// Helper for hidden tracking figures
/// Creates a hidden figure used for tracking/listing elements (like Design Notes).
///
/// This places a zero-size block containing a figure in the document.
/// It allows `outline` to find these elements without rendering them visually in place.
///
/// - kind (string): The figure kind (target for outline).
/// - caption (content | string): The content to track.
/// - numbering (string | none): Numbering pattern.
/// - supplement (string | auto): Supplement text.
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

// Helper to determine text alignment based on page side (Recto/Verso)
// Recto (Odd) -> Right text (Outer) / Left alignment in margin?
// The usage varies:
// In margins: content usually aligns towards the text block.
// In snippets: content in margin aligns towards the text block.
/// Determines the alignment for margin content based on the page side.
///
/// Returns `left` for odd pages (Recto) and `right` for even pages (Verso)
/// to ensure margin content aligns *towards* the text block.
///
/// - loc (location): The location context (usually `here()`).
#let get-margin-align(loc) = {
  if calc.odd(loc.page()) { left } else { right }
}
