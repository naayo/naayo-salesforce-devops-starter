#!/bin/bash

################################################################################
# Script: validate.sh
# Description: Validate a deployment without executing it (check-only)
# Usage: ./validate.sh [FROM_COMMIT] [TARGET_ORG] [TEST_LEVEL]
################################################################################

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# Parameters
FROM_COMMIT=${1:-"HEAD~1"}
TARGET_ORG=${2:-""}
TEST_LEVEL=${3:-"RunLocalTests"}
DEPLOY_DIR="validate_tmp"

# Check if TARGET_ORG is provided
if [ -z "$TARGET_ORG" ]; then
    echo -e "${RED}Error: TARGET_ORG is required${NC}"
    echo -e "${YELLOW}Usage: ./validate.sh [FROM_COMMIT] [TARGET_ORG] [TEST_LEVEL]${NC}"
    echo -e "${YELLOW}Example: ./validate.sh HEAD~1 my-org RunLocalTests${NC}"
    echo ""
    echo -e "${YELLOW}Available orgs:${NC}"
    sf org list
    exit 1
fi

echo -e "${BLUE}================================================${NC}"
echo -e "${BLUE}   Deployment Validation${NC}"
echo -e "${BLUE}================================================${NC}"
echo ""
echo -e "${YELLOW}Configuration:${NC}"
echo -e "  - From commit: ${GREEN}$FROM_COMMIT${NC}"
echo -e "  - Target org: ${GREEN}$TARGET_ORG${NC}"
echo -e "  - Test level: ${GREEN}$TEST_LEVEL${NC}"
echo ""

# Verify org connection
echo -e "${BLUE}[1/4]${NC} Verifying org connection..."
if ! sf org display --target-org "$TARGET_ORG" &> /dev/null; then
    echo -e "${RED}Error: Org '$TARGET_ORG' not found${NC}"
    sf org list
    exit 1
fi
echo -e "${GREEN}Org connected${NC}"
echo ""

# Create temporary directory
echo -e "${BLUE}[2/4]${NC} Preparing metadata..."
rm -rf "$DEPLOY_DIR"
mkdir -p "$DEPLOY_DIR"

# Detect modified files
CHANGED_FILES=$(git diff --name-only --diff-filter=ACMRT $FROM_COMMIT HEAD | grep "^force-app/" || true)

if [ -z "$CHANGED_FILES" ]; then
    echo -e "${YELLOW}No changes to validate${NC}"
    rm -rf "$DEPLOY_DIR"
    exit 0
fi

echo -e "${GREEN}Files to validate:${NC}"
echo "$CHANGED_FILES" | sed 's/^/  - /'
echo ""

# Copy files
echo -e "${BLUE}[3/4]${NC} Copying metadata..."
while IFS= read -r file; do
    if [ -f "$file" ]; then
        TARGET_FILE="$DEPLOY_DIR/$file"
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

sf project generate manifest --source-dir "$DEPLOY_DIR/force-app" --output-dir "$DEPLOY_DIR" --name package > /dev/null 2>&1
echo -e "${GREEN}Metadata prepared${NC}"
echo ""

# Validation
echo -e "${BLUE}[4/4]${NC} Validating deployment..."
echo -e "${YELLOW}Validation in progress (with tests: $TEST_LEVEL)...${NC}"
echo ""

VALIDATE_CMD="sf project deploy validate --manifest $DEPLOY_DIR/package.xml --target-org $TARGET_ORG --wait 30"

if [ "$TEST_LEVEL" != "NoTestRun" ]; then
    VALIDATE_CMD="$VALIDATE_CMD --test-level $TEST_LEVEL"
fi

if $VALIDATE_CMD; then
    echo ""
    echo -e "${GREEN}================================================${NC}"
    echo -e "${GREEN}   Validation successful!${NC}"
    echo -e "${GREEN}================================================${NC}"
    echo ""
    echo -e "${GREEN}Deployment can be safely executed${NC}"

    # Get validation ID for quick deploy
    VALIDATION_ID=$(sf project deploy report --target-org $TARGET_ORG --json | grep -o '"id":"[^"]*"' | head -1 | cut -d'"' -f4)
    if [ -n "$VALIDATION_ID" ]; then
        echo -e "${YELLOW}For quick deploy (without re-testing):${NC}"
        echo -e "   ${BLUE}sf project deploy quick --job-id $VALIDATION_ID --target-org $TARGET_ORG${NC}"
    fi
    rm -rf "$DEPLOY_DIR"
else
    echo ""
    echo -e "${RED}================================================${NC}"
    echo -e "${RED}   Validation failed${NC}"
    echo -e "${RED}================================================${NC}"
    echo ""
    echo -e "${YELLOW}Fix errors before deploying${NC}"
    rm -rf "$DEPLOY_DIR"
    exit 1
fi

echo ""
