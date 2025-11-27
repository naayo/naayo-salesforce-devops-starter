#!/bin/bash

################################################################################
# Script: rollback.sh
# Description: Rollback to a previous version (git tag or backup)
# Usage: ./rollback.sh [TAG_OR_COMMIT] [TARGET_ORG]
################################################################################

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

TAG_OR_COMMIT=$1
TARGET_ORG=$2

echo -e "${BLUE}================================================${NC}"
echo -e "${BLUE}   Salesforce Rollback${NC}"
echo -e "${BLUE}================================================${NC}"
echo ""

if [ -z "$TAG_OR_COMMIT" ] || [ -z "$TARGET_ORG" ]; then
    echo -e "${RED}Error: Tag/commit and TARGET_ORG are required${NC}"
    echo ""
    echo -e "${YELLOW}Usage: ./rollback.sh [TAG_OR_COMMIT] [TARGET_ORG]${NC}"
    echo ""
    echo -e "${BLUE}Available tags:${NC}"
    git tag -l | tail -10
    echo ""
    exit 1
fi

echo -e "${YELLOW}WARNING: Rollback in progress${NC}"
echo -e "${YELLOW}This will deploy metadata state from commit: $TAG_OR_COMMIT${NC}"
echo ""
read -p "Are you sure? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}Rollback cancelled${NC}"
    exit 0
fi
echo ""

# Verify org connection
echo -e "${BLUE}[1/5]${NC} Verifying connection..."
if ! sf org display --target-org "$TARGET_ORG" &> /dev/null; then
    echo -e "${RED}Org not connected: $TARGET_ORG${NC}"
    sf org list
    exit 1
fi
echo -e "${GREEN}Org connected${NC}"
echo ""

# Safety backup
echo -e "${BLUE}[2/5]${NC} Creating safety backup..."
read -p "Create backup before rollback? (recommended) (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    ./scripts/utils/backup-org.sh "$TARGET_ORG" || echo -e "${YELLOW}Backup failed, continuing rollback...${NC}"
fi
echo ""

# Save current branch
echo -e "${BLUE}[3/5]${NC} Preparing rollback..."
CURRENT_BRANCH=$(git branch --show-current)
TEMP_BRANCH="rollback-temp-$(date +%s)"

echo -e "${YELLOW}Creating temporary branch: $TEMP_BRANCH${NC}"
git checkout -b "$TEMP_BRANCH"
git checkout "$TAG_OR_COMMIT" -- force-app/
echo -e "${GREEN}Metadata retrieved from commit $TAG_OR_COMMIT${NC}"
echo ""

# Generate package.xml
echo -e "${BLUE}[4/5]${NC} Generating package.xml..."
mkdir -p manifest
sf project generate manifest \
    --source-dir force-app \
    --output-dir manifest \
    --name rollback-package > /dev/null 2>&1
echo -e "${GREEN}Package generated${NC}"
echo ""

# Deploy
echo -e "${BLUE}[5/5]${NC} Deploying rollback..."
echo -e "${YELLOW}Deployment in progress...${NC}"
echo ""

if sf project deploy start \
    --manifest manifest/rollback-package.xml \
    --target-org "$TARGET_ORG" \
    --test-level NoTestRun \
    --wait 30; then

    echo ""
    echo -e "${GREEN}================================================${NC}"
    echo -e "${GREEN}   Rollback successful!${NC}"
    echo -e "${GREEN}================================================${NC}"
    echo ""
    echo -e "${GREEN}Org restored to commit state: $TAG_OR_COMMIT${NC}"

    # Cleanup
    git checkout "$CURRENT_BRANCH"
    git branch -D "$TEMP_BRANCH"
    rm -f manifest/rollback-package.xml

else
    echo ""
    echo -e "${RED}================================================${NC}"
    echo -e "${RED}   Rollback failed${NC}"
    echo -e "${RED}================================================${NC}"

    # Return to original branch
    git checkout "$CURRENT_BRANCH"
    git branch -D "$TEMP_BRANCH"
    rm -f manifest/rollback-package.xml

    exit 1
fi

echo ""
