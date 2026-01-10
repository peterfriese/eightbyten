#!/bin/bash
set -e

# Extracts font names from main.typ
# Looks for patterns like: serif: "Name", sans: "Name", mono: "Name"

# Path to main.typ (relative to script location or current dir?)
# Assumption: script is run from template root or we pass the file.
MAIN_FILE="${1:-main.typ}"

if [[ ! -f "$MAIN_FILE" ]]; then
  echo "Error: $MAIN_FILE not found." >&2
  exit 1
fi

# grep for keys, then sed to extract string inside quotes
grep -E '\b(serif|sans|mono)[[:space:]]*:[[:space:]]*".*"' "$MAIN_FILE" | \
sed -E 's/.*"([^"]+)".*/\1/' | \
sort -u | \
sed 's/ /+/g' | \
tr '\n' ' '
