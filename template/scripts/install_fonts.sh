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
  
  # Common weights/styles to try (Static fonts)
  VARIANTS=("Regular" "Bold" "Italic" "BoldItalic" "Medium" "Light")
  
  INSTALLED_COUNT=0
  
  for variant in "${VARIANTS[@]}"; do
      URL="$GITHUB_BASE/$FONT_FILE_PREFIX-$variant.ttf"
      TARGET_FILE="$FONT_DIR/$FONT_FILE_PREFIX-$variant.ttf"
      
      if curl -sfL -o "$TARGET_FILE" "$URL"; then
          echo "  Downloaded $variant"
          ((INSTALLED_COUNT++))
      fi
  done
  
  # Fallback: Check for Variable Fonts (VF) if no static fonts found or generally try them
  # Common VF patterns: Name[wght].ttf, Name[wdth,wght].ttf
  if [ $INSTALLED_COUNT -eq 0 ]; then
      # echo "  Checking for variable fonts..."
      VF_PATTERNS=(
          "${FONT_FILE_PREFIX}[wght].ttf"
          "${FONT_FILE_PREFIX}[wdth,wght].ttf"
          "${FONT_FILE_PREFIX}-Italic[wght].ttf"
          "${FONT_FILE_PREFIX}-Italic[wdth,wght].ttf"
          "${FONT_FILE_PREFIX}-Roman[wght].ttf"
          "${FONT_FILE_PREFIX}-Roman[wdth,wght].ttf"
      )
      
      for vf_file in "${VF_PATTERNS[@]}"; do
          # Create URL with encoded brackets for curl compatibility if needed, 
          # but curl -g (globoff) is safer.
          URL="$GITHUB_BASE/$vf_file"
          TARGET_FILE="$FONT_DIR/$vf_file"
          
          if curl -sfL -g -o "$TARGET_FILE" "$URL"; then
              echo "  Downloaded Variable Font: $vf_file"
              ((INSTALLED_COUNT++))
          fi
      done
  fi
  
  if [ $INSTALLED_COUNT -eq 0 ]; then
      echo "  Warning: No fonts found for $font_name at $GITHUB_BASE. (Check naming or license folder)"
  else
      echo "  Successfully installed $INSTALLED_COUNT variants/files of $font_name"
  fi
done

echo "Done."
