#!/bin/bash

################################################################################
# Script: generate-package.sh
# Description: Generate a package.xml based on git changes
# Usage: ./generate-package.sh [FROM_COMMIT] [OUTPUT_FILE]
################################################################################

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

FROM_COMMIT=${1:-"HEAD~1"}
OUTPUT_FILE=${2:-"manifest/package-delta.xml"}
TEMP_DIR="package_tmp"

echo -e "${BLUE}================================================${NC}"
echo -e "${BLUE}   Package.xml Generation${NC}"
echo -e "${BLUE}================================================${NC}"
echo ""

# Detect changes
echo -e "${YELLOW}Analyzing changes since: $FROM_COMMIT${NC}"
CHANGED_FILES=$(git diff --name-only --diff-filter=ACMRT $FROM_COMMIT HEAD | grep "^force-app/" || true)

if [ -z "$CHANGED_FILES" ]; then
    echo -e "${YELLOW}No changes detected${NC}"
    exit 0
fi

# Create temporary structure
rm -rf "$TEMP_DIR"
mkdir -p "$TEMP_DIR"

# Copy files
while IFS= read -r file; do
    if [ -f "$file" ]; then
        TARGET_FILE="$TEMP_DIR/$file"
        mkdir -p "$(dirname "$TARGET_FILE")"
        cp "$file" "$TARGET_FILE"

        if [[ ! "$file" =~ -meta\.xml$ ]]; then
            META_FILE="${file}-meta.xml"
            if [ -f "$META_FILE" ]; then
                cp "$META_FILE" "${TARGET_FILE}-meta.xml"
            fi
        fi
    fi
done <<< "$CHANGED_FILES"

# Generate package.xml
mkdir -p "$(dirname "$OUTPUT_FILE")"
sf project generate manifest --source-dir "$TEMP_DIR/force-app" --name "$(basename $OUTPUT_FILE .xml)" --output-dir "$(dirname "$OUTPUT_FILE")" > /dev/null 2>&1

# Cleanup
rm -rf "$TEMP_DIR"

if [ -f "$OUTPUT_FILE" ]; then
    echo -e "${GREEN}Package.xml generated: $OUTPUT_FILE${NC}"
    echo ""
    echo -e "${BLUE}Content:${NC}"
    cat "$OUTPUT_FILE"
else
    echo -e "${RED}Error during generation${NC}"
    exit 1
fi

echo ""
