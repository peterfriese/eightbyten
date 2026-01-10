#!/bin/bash
set -e

# Font Installation Script
# Downloads specified font families from Google Fonts and installs them.# Font Installation Script
# Downloads specified font families into a local 'fonts' directory.
# Supports:
# - IBM Plex fonts (from official GitHub release)
# - Google Fonts (from official GitHub repository)

FONT_DIR="./fonts"
mkdir -p "$FONT_DIR"

echo "Installing fonts to $FONT_DIR..."

IBM_ZIP_URL="https://github.com/IBM/plex/releases/download/v6.4.0/TrueType.zip"
IBM_TMP_DIR=""

install_ibm_font() {
  local font_name=$1
  echo "Processing $font_name (Source: IBM GitHub Release)..."
  
  # Lazy download of the IBM Plex zip
  if [ -z "$IBM_TMP_DIR" ]; then
      IBM_TMP_DIR=$(mktemp -d)
      echo "  Downloading IBM Plex suite (v6.4.0)... help, this might take a moment."
      local zip_file="$IBM_TMP_DIR/ibm_plex.zip"
      if curl -sL -o "$zip_file" "$IBM_ZIP_URL"; then
          echo "  Extracting..."
          unzip -q -o "$zip_file" -d "$IBM_TMP_DIR"
      else
          echo "  Error: Failed to download IBM Plex zip."
          return 1
      fi
  fi
  
  # Map "IBM Plex Sans" -> "IBM-Plex-Sans"
  local folder_name=$(echo "$font_name" | tr ' ' '-')
  local search_dir="$IBM_TMP_DIR/TrueType/$folder_name"
  
  # Check if directory exists (inside TrueType folder from zip)
  if [ ! -d "$search_dir" ]; then
      echo "  Warning: Could not find folder '$folder_name' in IBM zip."
      return 1
  fi
  
  # Install files
  local count=0
  find "$search_dir" -name "*.ttf" | while read -r file; do
      cp "$file" "$FONT_DIR/"
      # Just counting in subshell won't update local var, but copying is the goal.
  done
  
  # Verify installation
  local installed=$(find "$FONT_DIR" -name "${folder_name/-/}*.ttf" | wc -l) 
  # Note: Filenames are like IBMPlexSans-Regular.ttf, so folder name needs space removal
  
  echo "  Installed files for $font_name."
}

install_google_font() {
  local font_name=$1
  echo "Processing $font_name (Source: Google Fonts GitHub)..."
  
  # Normalize names for GitHub structure
  # Directory: lowercase, no spaces (e.g., "ibmplexmono")
  local font_dir_name=$(echo "$font_name" | tr '[:upper:]' '[:lower:]' | tr -d ' ' | tr -d '+')
  # File Prefix: Title Case, no spaces (e.g., "IBMPlexMono")
  local font_file_prefix=$(echo "$font_name" | tr -d ' ' | tr -d '+')
  
  local github_base="https://raw.githubusercontent.com/google/fonts/main/ofl/$font_dir_name"
  
  # Common weights/styles to try (Static fonts)
  local variants=("Regular" "Bold" "Italic" "BoldItalic" "Medium" "Light")
  local installed_count=0
  
  for variant in "${variants[@]}"; do
      local url="$github_base/$font_file_prefix-$variant.ttf"
      local target_file="$FONT_DIR/$font_file_prefix-$variant.ttf"
      
      if curl -sfL -o "$target_file" "$url"; then
          echo "  Downloaded $variant"
          ((installed_count++))
      fi
  done
  
  # Fallback: Check for Variable Fonts (VF)
  if [ $installed_count -eq 0 ]; then
      local vf_patterns=(
          "${font_file_prefix}[wght].ttf"
          "${font_file_prefix}[wdth,wght].ttf"
          "${font_file_prefix}-Italic[wght].ttf"
          "${font_file_prefix}-Italic[wdth,wght].ttf"
          "${font_file_prefix}-Roman[wght].ttf"
          "${font_file_prefix}-Roman[wdth,wght].ttf"
      )
      
      for vf_file in "${vf_patterns[@]}"; do
          local url="$github_base/$vf_file"
          local target_file="$FONT_DIR/$vf_file"
          
          if curl -sfL -g -o "$target_file" "$url"; then
              echo "  Downloaded Variable Font: $vf_file"
              ((installed_count++))
          fi
      done
  fi
  
  if [ $installed_count -eq 0 ]; then
      echo "  Warning: No fonts found for $font_name at $github_base."
  else
      echo "  Successfully installed $installed_count variants/files of $font_name"
  fi
}


for font_name in "$@"; do
    # Replace + with space for consistent handling if passed from CLI
    clean_name="${font_name//+/ }"
    
    if [[ "$clean_name" == "IBM Plex"* ]]; then
        install_ibm_font "$clean_name"
    elif [[ "$clean_name" == "SF Pro"* ]] || [[ "$clean_name" == "San Francisco"* ]] || [[ "$clean_name" == "SF Mono"* ]] || [[ "$clean_name" == "New York"* ]]; then
        echo "Processing $clean_name..."
        echo "  [Manual Action Required]"
        echo "  Apple fonts ($clean_name) cannot be automatically downloaded due to license restrictions."
        echo "  1. Download them from: https://developer.apple.com/fonts/"
        echo "  2. Install them manually (double-click .dmg and install)."
        echo "  3. Typst will detect them if they are in your system Fonts."
    else
        install_google_font "$clean_name"
    fi
done

# Cleanup IBM tmp if used
if [ -n "$IBM_TMP_DIR" ]; then
    rm -rf "$IBM_TMP_DIR"
fi

echo "Done."
