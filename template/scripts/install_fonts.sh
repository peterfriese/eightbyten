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

install_apple_font() {
  local font_name=$1
  
  if [[ "$OSTYPE" != "darwin"* ]]; then
     echo "  Warning: Automated Apple font installation is only supported on macOS."
     echo "  Please download manually from https://developer.apple.com/fonts/"
     return 0
  fi

  echo "Processing $font_name (Source: Apple Developer)..."
  
  local dmg_url=""
  if [[ "$font_name" == *"SF Pro"* ]] || [[ "$font_name" == *"San Francisco"* ]]; then
      dmg_url="https://devimages-cdn.apple.com/design/resources/download/SF-Pro.dmg"
  elif [[ "$font_name" == *"New York"* ]]; then
      dmg_url="https://devimages-cdn.apple.com/design/resources/download/NY.dmg"
  elif [[ "$font_name" == *"SF Mono"* ]]; then
      dmg_url="https://devimages-cdn.apple.com/design/resources/download/SF-Mono.dmg"
  else
      echo "  Warning: Unknown Apple font $font_name."
      return 1
  fi
  
  local tmp_dir=$(mktemp -d)
  local dmg_file="$tmp_dir/font.dmg"
  
  echo "  Downloading from $dmg_url..."
  if ! curl -sL -o "$dmg_file" "$dmg_url"; then
      echo "  Error: Download failed."
      rm -rf "$tmp_dir"
      return 1
  fi
  
  echo "  Mounting DMG..."
  # Mount and capture the mount point (tail -1 handles potentially noisy output, but usually mount point is last)
  # -nobrowse: don't show in Finder
  # -noverify: skip verification for speed
  # -noautoopen: don't open window
  local mount_info=$(hdiutil attach -nobrowse -noverify -noautoopen "$dmg_file")
  local mount_point=$(echo "$mount_info" | grep "/Volumes/" | awk -F'\t' '{print $3}')
  
  if [ -z "$mount_point" ]; then
      echo "  Error: Failed to mount DMG."
      rm -rf "$tmp_dir"
      return 1
  fi
  
  # Find pkg file
  local pkg_file=$(find "$mount_point" -name "*.pkg" -maxdepth 1 | head -n 1)
  
  if [ -n "$pkg_file" ]; then
      echo "  Extracting package $(basename "$pkg_file")..."
      # Expand the package, including payload
      if pkgutil --expand-full "$pkg_file" "$tmp_dir/expanded_pkg"; then
           # Copy fonts
           # Usually in Payload/Library/Fonts
           echo "  Copying fonts..."
           local count=0
           find "$tmp_dir/expanded_pkg" -name "*.otf" -o -name "*.ttf" | while read -r file; do
               cp "$file" "$FONT_DIR/"
           done
           echo "  Installed Apple fonts."
      else
          echo "  Error: Failed to expand package."
      fi
  else
      echo "  Error: No .pkg file found in DMG."
  fi
  
  # Cleanup
  hdiutil detach "$mount_point" -quiet -force
  rm -rf "$tmp_dir"
}

install_adobe_font() {
  local font_name=$1
  echo "Processing $font_name (Source: Adobe GitHub Release)..."
  
  # specific URL for Source Code Pro static TTFs
  local zip_url="https://github.com/adobe-fonts/source-code-pro/releases/download/2.042R-u/1.062R-i/1.026R-vf/TTF-source-code-pro-2.042R-u_1.062R-i.zip"
  
  local tmp_dir=$(mktemp -d)
  local zip_file="$tmp_dir/adobe_font.zip"
  
  echo "  Downloading from Adobe GitHub..."
  if curl -sL -o "$zip_file" "$zip_url"; then
      echo "  Extracting..."
      unzip -q -o "$zip_file" -d "$tmp_dir"
      
      echo "  Copying fonts..."
      find "$tmp_dir" -name "*.ttf" | while read -r file; do
          cp "$file" "$FONT_DIR/"
      done
      
      echo "  Installed Adobe fonts."
  else
      echo "  Error: Failed to download Adobe font zip."
      rm -rf "$tmp_dir"
      return 1
  fi
  
  rm -rf "$tmp_dir"
}

for font_name in "$@"; do
    # Replace + with space for consistent handling if passed from CLI
    clean_name="${font_name//+/ }"
    
    if [[ "$clean_name" == "IBM Plex"* ]]; then
        install_ibm_font "$clean_name"
    elif [[ "$clean_name" == "SF Pro"* ]] || [[ "$clean_name" == "San Francisco"* ]] || [[ "$clean_name" == "SF Mono"* ]] || [[ "$clean_name" == "New York"* ]]; then
        install_apple_font "$clean_name"
    elif [[ "$clean_name" == "Source Code Pro"* ]]; then
        install_adobe_font "$clean_name"
    else
        install_google_font "$clean_name"
    fi
done

# Cleanup IBM tmp if used
if [ -n "$IBM_TMP_DIR" ]; then
    rm -rf "$IBM_TMP_DIR"
fi

echo "Done."
