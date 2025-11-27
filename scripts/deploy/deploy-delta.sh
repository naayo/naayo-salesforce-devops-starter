#!/bin/bash

################################################################################
# Script: deploy-delta.sh
# Description: Deploy only modified metadata since a specific commit
# Usage: ./deploy-delta.sh [FROM_COMMIT] [TARGET_ORG] [TEST_LEVEL]
################################################################################

set -e

# Colors for logs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Parameters
FROM_COMMIT=${1:-"HEAD~1"}
TARGET_ORG=${2:-""}
TEST_LEVEL=${3:-"NoTestRun"}
DEPLOY_DIR="deploy_tmp"

# Check if TARGET_ORG is provided
if [ -z "$TARGET_ORG" ]; then
    echo -e "${RED}Error: TARGET_ORG is required${NC}"
    echo -e "${YELLOW}Usage: ./deploy-delta.sh [FROM_COMMIT] [TARGET_ORG] [TEST_LEVEL]${NC}"
    echo -e "${YELLOW}Example: ./deploy-delta.sh HEAD~1 my-org NoTestRun${NC}"
    echo ""
    echo -e "${YELLOW}Available orgs:${NC}"
    sf org list
    exit 1
fi

echo -e "${BLUE}================================================${NC}"
echo -e "${BLUE}   Delta Salesforce Deployment${NC}"
echo -e "${BLUE}================================================${NC}"
echo ""
echo -e "${YELLOW}Configuration:${NC}"
echo -e "  - From commit: ${GREEN}$FROM_COMMIT${NC}"
echo -e "  - Target org: ${GREEN}$TARGET_ORG${NC}"
echo -e "  - Test level: ${GREEN}$TEST_LEVEL${NC}"
echo ""

# Verify org connection
echo -e "${BLUE}[1/5]${NC} Verifying org connection..."
if ! sf org display --target-org "$TARGET_ORG" &> /dev/null; then
    echo -e "${RED}Error: Org '$TARGET_ORG' not found or not connected${NC}"
    echo -e "${YELLOW}Available orgs:${NC}"
    sf org list
    exit 1
fi
echo -e "${GREEN}Org connected${NC}"
echo ""

# Create temporary directory
echo -e "${BLUE}[2/5]${NC} Creating temporary directory..."
rm -rf "$DEPLOY_DIR"
mkdir -p "$DEPLOY_DIR"
echo -e "${GREEN}Directory created: $DEPLOY_DIR${NC}"
echo ""

# Detect modified files
echo -e "${BLUE}[3/5]${NC} Detecting changes since $FROM_COMMIT..."
CHANGED_FILES=$(git diff --name-only --diff-filter=ACMRT $FROM_COMMIT HEAD | grep "^force-app/" || true)

if [ -z "$CHANGED_FILES" ]; then
    echo -e "${YELLOW}No changes detected in force-app/${NC}"
    rm -rf "$DEPLOY_DIR"
    exit 0
fi

echo -e "${GREEN}Modified files detected:${NC}"
echo "$CHANGED_FILES" | sed 's/^/  - /'
echo ""

# Copy files to temporary directory
echo -e "${BLUE}[4/5]${NC} Copying modified metadata..."
FILE_COUNT=0
while IFS= read -r file; do
    if [ -f "$file" ]; then
        TARGET_FILE="$DEPLOY_DIR/$file"
        mkdir -p "$(dirname "$TARGET_FILE")"
        cp "$file" "$TARGET_FILE"
        FILE_COUNT=$((FILE_COUNT + 1))

        # Copy associated -meta.xml files
        if [[ ! "$file" =~ -meta\.xml$ ]]; then
            META_FILE="${file}-meta.xml"
            if [ -f "$META_FILE" ]; then
                cp "$META_FILE" "${TARGET_FILE}-meta.xml"
            fi
        fi
    fi
done <<< "$CHANGED_FILES"

echo -e "${GREEN}$FILE_COUNT files copied${NC}"
echo ""

# Generate package.xml
echo -e "${BLUE}Generating package.xml...${NC}"
sf project generate manifest --source-dir "$DEPLOY_DIR/force-app" --output-dir "$DEPLOY_DIR" --name package > /dev/null 2>&1

if [ ! -f "$DEPLOY_DIR/package.xml" ]; then
    echo -e "${RED}Error: Unable to generate package.xml${NC}"
    rm -rf "$DEPLOY_DIR"
    exit 1
fi
echo -e "${GREEN}package.xml generated${NC}"
echo ""

# Deploy
echo -e "${BLUE}[5/5]${NC} Deploying to $TARGET_ORG..."
echo -e "${YELLOW}Deployment in progress (this may take a few minutes)...${NC}"
echo ""

DEPLOY_CMD="sf project deploy start --manifest $DEPLOY_DIR/package.xml --target-org $TARGET_ORG --wait 30"

if [ "$TEST_LEVEL" != "NoTestRun" ]; then
    DEPLOY_CMD="$DEPLOY_CMD --test-level $TEST_LEVEL"
fi

if $DEPLOY_CMD; then
    echo ""
    echo -e "${GREEN}================================================${NC}"
    echo -e "${GREEN}   Deployment successful!${NC}"
    echo -e "${GREEN}================================================${NC}"
    CLEANUP=true
else
    echo ""
    echo -e "${RED}================================================${NC}"
    echo -e "${RED}   Deployment failed${NC}"
    echo -e "${RED}================================================${NC}"
    echo -e "${YELLOW}Files available in: $DEPLOY_DIR${NC}"
    echo -e "${YELLOW}For debug: sf project deploy start --manifest $DEPLOY_DIR/package.xml --target-org $TARGET_ORG${NC}"
    CLEANUP=false
fi

# Cleanup
if [ "$CLEANUP" = true ]; then
    rm -rf "$DEPLOY_DIR"
    echo -e "${GREEN}Temporary directory cleaned${NC}"
fi

echo ""
