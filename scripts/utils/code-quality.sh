#!/bin/bash

################################################################################
# Script: code-quality.sh
# Description: Run code quality checks
# Usage: ./code-quality.sh [--fix]
################################################################################

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

FIX_MODE=false

if [ "$1" == "--fix" ]; then
    FIX_MODE=true
fi

echo -e "${BLUE}================================================${NC}"
echo -e "${BLUE}   Code Quality Check${NC}"
echo -e "${BLUE}================================================${NC}"
echo ""

# ESLint for LWC
if [ -d "force-app/main/default/lwc" ]; then
    echo -e "${BLUE}[1/2] ESLint analysis of LWC components...${NC}"

    if [ "$FIX_MODE" = true ]; then
        echo -e "${YELLOW}Auto-fix mode enabled${NC}"
        npx eslint force-app/main/default/lwc/**/*.js --fix || true
    else
        npx eslint force-app/main/default/lwc/**/*.js || true
    fi

    echo ""
else
    echo -e "${YELLOW}[1/2] No LWC components found${NC}"
    echo ""
fi

# SF Scanner for Apex
if [ -d "force-app/main/default/classes" ]; then
    echo -e "${BLUE}[2/2] SF Scanner analysis of Apex classes...${NC}"

    # Install plugin if needed
    if ! sf plugins | grep -q "@salesforce/sfdx-scanner"; then
        echo -e "${YELLOW}Installing SF Scanner plugin...${NC}"
        sf plugins install @salesforce/sfdx-scanner
    fi

    # Analysis with custom rules if available
    if [ -f "config/pmd/ruleset.xml" ]; then
        sf scanner run \
            --target "force-app/main/default/classes/**/*.cls,force-app/main/default/triggers/**/*.trigger" \
            --pmdconfig "config/pmd/ruleset.xml" \
            --format table \
            --severity-threshold=3 \
            || echo -e "${YELLOW}Issues detected${NC}"
    else
        sf scanner run \
            --target "force-app/main/default/classes/**/*.cls,force-app/main/default/triggers/**/*.trigger" \
            --format table \
            --severity-threshold=3 \
            || echo -e "${YELLOW}Issues detected${NC}"
    fi

    echo ""
else
    echo -e "${YELLOW}[2/2] No Apex classes found${NC}"
    echo ""
fi

echo -e "${GREEN}================================================${NC}"
echo -e "${GREEN}   Quality analysis complete${NC}"
echo -e "${GREEN}================================================${NC}"
echo ""
