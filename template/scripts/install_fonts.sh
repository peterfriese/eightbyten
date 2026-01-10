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
  
  # Format font name for URL (replace spaces with +)
  URL_NAME="${font_name// /+}"
  DOWNLOAD_URL="https://fonts.google.com/download?family=$URL_NAME"
  
  TMP_DIR=$(mktemp -d)
  ZIP_FILE="$TMP_DIR/font.zip"
  
  echo "  Downloading from $DOWNLOAD_URL..."
  if curl -sL -o "$ZIP_FILE" "$DOWNLOAD_URL"; then
      # Check if file is a valid zip (Google Fonts returns HTML error page if not found)
      if unzip -t "$ZIP_FILE" &>/dev/null; then
          echo "  Extracting..."
          unzip -q -o "$ZIP_FILE" -d "$TMP_DIR"
          
          # Install TTF and OTF files
          find "$TMP_DIR" -name "*.ttf" -o -name "*.otf" | while read -r file; do
             cp "$file" "$FONT_DIR/"
          done
          echo "  Successfully installed $font_name"
      else
          echo "  Error: Could not download $font_name. Check spelling or availability on Google Fonts."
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
