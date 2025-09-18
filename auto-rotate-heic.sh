#!/bin/bash

# Auto-Rotate HEIC Images Script
# Converts HEIC files to JPG with proper orientation based on EXIF data
# Usage: ./auto-rotate-heic.sh [directory]
# If no directory specified, processes current directory

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Default to current directory if no argument provided
TARGET_DIR="${1:-.}"

# Check if exiftool is installed
if ! command -v exiftool &> /dev/null; then
    echo -e "${RED}Error: exiftool is not installed${NC}"
    echo "Install with: brew install exiftool"
    exit 1
fi

# Check if sips is available (macOS only)
if ! command -v sips &> /dev/null; then
    echo -e "${RED}Error: sips is not available (macOS required)${NC}"
    exit 1
fi

# Check if target directory exists
if [ ! -d "$TARGET_DIR" ]; then
    echo -e "${RED}Error: Directory '$TARGET_DIR' does not exist${NC}"
    exit 1
fi

echo -e "${BLUE}Auto-rotating HEIC images in: $TARGET_DIR${NC}"
echo "----------------------------------------"

# Counter for processed files
count=0

# Process all HEIC files in the directory
for heic_file in "$TARGET_DIR"/*.HEIC "$TARGET_DIR"/*.heic; do
    # Skip if no files match the pattern
    [ -f "$heic_file" ] || continue
    
    # Get just the filename without extension
    filename=$(basename "$heic_file")
    base_name="${filename%.*}"
    jpg_file="$TARGET_DIR/$base_name.jpg"
    
    echo -e "${YELLOW}Processing: $filename${NC}"
    
    # Get the orientation from EXIF data
    orientation=$(exiftool -Orientation -s -s -s "$heic_file" 2>/dev/null || echo "1")
    
    # Convert HEIC to JPG first
    if sips -s format jpeg "$heic_file" --out "$jpg_file" >/dev/null 2>&1; then
        echo "  ✓ Converted to JPG"
    else
        echo -e "  ${RED}✗ Failed to convert to JPG${NC}"
        continue
    fi
    
    # Apply rotation based on EXIF orientation
    case "$orientation" in
        "Rotate 90 CW" | "6")
            echo "  ↻ Rotating 90° clockwise"
            sips -r 90 "$jpg_file" >/dev/null 2>&1
            ;;
        "Rotate 180" | "3")
            echo "  ↻ Rotating 180°"
            sips -r 180 "$jpg_file" >/dev/null 2>&1
            ;;
        "Rotate 270 CW" | "8")
            echo "  ↻ Rotating 270° clockwise"
            sips -r 270 "$jpg_file" >/dev/null 2>&1
            ;;
        "Horizontal (normal)" | "1")
            echo "  → No rotation needed"
            ;;
        *)
            echo -e "  ${YELLOW}? Unknown orientation: $orientation, no rotation applied${NC}"
            ;;
    esac
    
    echo -e "  ${GREEN}✓ Completed: $base_name.jpg${NC}"
    ((count++))
    echo
done

if [ $count -eq 0 ]; then
    echo -e "${YELLOW}No HEIC files found in $TARGET_DIR${NC}"
else
    echo "----------------------------------------"
    echo -e "${GREEN}Auto-rotation complete! Processed $count files.${NC}"
fi