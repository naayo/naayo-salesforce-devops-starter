#!/bin/bash

################################################################################
# Script: quick-deploy.sh
# Description: Quick deploy after successful validation (without retesting)
# Usage: ./quick-deploy.sh [VALIDATION_ID] [TARGET_ORG]
################################################################################

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

VALIDATION_ID=$1
TARGET_ORG=$2

echo -e "${BLUE}================================================${NC}"
echo -e "${BLUE}   Quick Deploy (no tests)${NC}"
echo -e "${BLUE}================================================${NC}"
echo ""

if [ -z "$VALIDATION_ID" ] || [ -z "$TARGET_ORG" ]; then
    echo -e "${RED}Error: Validation ID and TARGET_ORG are required${NC}"
    echo ""
    echo -e "${YELLOW}Usage: ./quick-deploy.sh [VALIDATION_ID] [TARGET_ORG]${NC}"
    echo ""
    echo -e "${BLUE}To get the Validation ID:${NC}"
    echo -e "  1. First run a validation: ${GREEN}./validate.sh HEAD~1 my-org${NC}"
    echo -e "  2. If validation succeeds, get the displayed ID"
    echo -e "  3. Or use: ${GREEN}sf project deploy report --target-org my-org${NC}"
    echo ""
    exit 1
fi

echo -e "${YELLOW}Configuration:${NC}"
echo -e "  - Validation ID: ${GREEN}$VALIDATION_ID${NC}"
echo -e "  - Target org: ${GREEN}$TARGET_ORG${NC}"
echo ""

# Verify org connection
echo -e "${BLUE}Verifying connection...${NC}"
if ! sf org display --target-org "$TARGET_ORG" &> /dev/null; then
    echo -e "${RED}Org not connected: $TARGET_ORG${NC}"
    sf org list
    exit 1
fi
echo -e "${GREEN}Org connected${NC}"
echo ""

# Quick deploy
echo -e "${BLUE}Starting quick deploy...${NC}"
echo -e "${YELLOW}Deployment in progress (without re-running tests)...${NC}"
echo ""

if sf project deploy quick \
    --job-id "$VALIDATION_ID" \
    --target-org "$TARGET_ORG" \
    --wait 30; then

    echo ""
    echo -e "${GREEN}================================================${NC}"
    echo -e "${GREEN}   Quick Deploy successful!${NC}"
    echo -e "${GREEN}================================================${NC}"
    echo ""
    echo -e "${GREEN}Deployment completed without re-running tests${NC}"
else
    echo ""
    echo -e "${RED}================================================${NC}"
    echo -e "${RED}   Quick deploy failed${NC}"
    echo -e "${RED}================================================${NC}"
    echo ""
    echo -e "${YELLOW}Possible reasons:${NC}"
    echo -e "  - Validation expired (>4 days)"
    echo -e "  - Org changed since validation"
    echo -e "  - Invalid Validation ID"
    echo ""
    echo -e "${YELLOW}Solution: Run a new validation then quick deploy${NC}"
    exit 1
fi

echo ""
