#!/bin/bash
set -e

# Font Installation Script
# Downloads specified font families from Google Fonts and installs them.

# Font Installation Script
# Downloads specified font families into a local 'fonts' directory.

FONT_DIR="./fonts"
mkdir -p "$FONT_DIR"

echo "Installing fonts to $FONT_DIR..."

  for font_name in "$@"; do
  echo "Processing $font_name..."
  
  # Normalize names for GitHub structure
  # Directory: lowercase, no spaces (e.g., "ibmplexmono")
  FONT_DIR_NAME=$(echo "$font_name" | tr '[:upper:]' '[:lower:]' | tr -d ' ' | tr -d '+')
  # File Prefix: Title Case, no spaces (e.g., "IBMPlexMono")
  # Simple heuristic: remove spaces/plus signs. (User input "IBM Plex Mono" -> "IBMPlexMono")
  FONT_FILE_PREFIX=$(echo "$font_name" | tr -d ' ' | tr -d '+')
  
  GITHUB_BASE="https://raw.githubusercontent.com/google/fonts/main/ofl/$FONT_DIR_NAME"
  
  # Common weights/styles to try
  VARIANTS=("Regular" "Bold" "Italic" "BoldItalic" "Medium" "Light")
  
  INSTALLED_COUNT=0
  
  for variant in "${VARIANTS[@]}"; do
      URL="$GITHUB_BASE/$FONT_FILE_PREFIX-$variant.ttf"
      TARGET_FILE="$FONT_DIR/$FONT_FILE_PREFIX-$variant.ttf"
      
      # echo "  Checking $variant..."
      if curl -sfL -o "$TARGET_FILE" "$URL"; then
          echo "  Downloaded $variant"
          ((INSTALLED_COUNT++))
      fi
  done
  
  if [ $INSTALLED_COUNT -eq 0 ]; then
      echo "  Warning: No fonts found for $font_name at $GITHUB_BASE. (Check naming or license folder)"
  else
      echo "  Successfully installed $INSTALLED_COUNT variants of $font_name"
  fi
done

echo "Done."
