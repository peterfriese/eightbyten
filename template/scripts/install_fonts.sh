#!/bin/bash
set -e

# Font Installation Script
# Downloads specified font families from Google Fonts and installs them.

# Determine Font Directory based on OS
if [[ "$OSTYPE" == "darwin"* ]]; then
  FONT_DIR="$HOME/Library/Fonts"
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
  FONT_DIR="$HOME/.local/share/fonts"
  mkdir -p "$FONT_DIR"
else
  echo "Unsupported OS: $OSTYPE"
  exit 1
fi

echo "Installing fonts to $FONT_DIR..."

  for font_name in "$@"; do
  echo "Processing $font_name..."
  
  # Convert font name to ID: lowercase, replace spaces/plus with hyphens
  FONT_ID=$(echo "$font_name" | tr '[:upper:]' '[:lower:]' | tr '+' '-' | tr ' ' '-')
  
  # Use google-webfonts-helper API which provides reliable zip downloads
  DOWNLOAD_URL="https://gwfh.mranftl.com/api/fonts/$FONT_ID?download=zip&subsets=latin,latin-ext"
  
  TMP_DIR=$(mktemp -d)
  ZIP_FILE="$TMP_DIR/font.zip"
  
  echo "  Downloading from $DOWNLOAD_URL..."
  if curl -sL -o "$ZIP_FILE" "$DOWNLOAD_URL"; then
      if unzip -t "$ZIP_FILE" &>/dev/null; then
          echo "  Extracting..."
          unzip -q -o "$ZIP_FILE" -d "$TMP_DIR"
          
          # Install true type and open type fonts
          find "$TMP_DIR" -name "*.ttf" -o -name "*.otf" -o -name "*.woff2" | while read -r file; do
             cp "$file" "$FONT_DIR/"
          done
          echo "  Successfully installed $font_name"
      else
          echo "  Error: Could not download $font_name (ID: $FONT_ID). Check if the font ID is correct."
      fi
  else
      echo "  Error: Download failed."
  fi
  
  rm -rf "$TMP_DIR"
done

# Refresh font cache on Linux
if [[ "$OSTYPE" == "linux-gnu"* ]]; then
  echo "Refreshing font cache..."
  fc-cache -f
fi

echo "Done."
