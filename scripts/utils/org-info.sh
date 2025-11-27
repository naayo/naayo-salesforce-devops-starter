#!/bin/bash

################################################################################
# Script: org-info.sh
# Description: Display detailed information about an org
# Usage: ./org-info.sh [TARGET_ORG]
################################################################################

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

TARGET_ORG=${1:-""}

# Check if TARGET_ORG is provided
if [ -z "$TARGET_ORG" ]; then
    echo -e "${RED}Error: TARGET_ORG is required${NC}"
    echo -e "${YELLOW}Usage: ./org-info.sh [TARGET_ORG]${NC}"
    echo ""
    echo -e "${YELLOW}Available orgs:${NC}"
    sf org list
    exit 1
fi

echo -e "${BLUE}================================================${NC}"
echo -e "${BLUE}   Salesforce Org Information${NC}"
echo -e "${BLUE}================================================${NC}"
echo ""

# Verify connection
if ! sf org display --target-org "$TARGET_ORG" &> /dev/null; then
    echo -e "${RED}Org not connected: $TARGET_ORG${NC}"
    echo ""
    echo -e "${YELLOW}Available orgs:${NC}"
    sf org list
    exit 1
fi

# Org information
echo -e "${CYAN}Org Details${NC}"
sf org display --target-org "$TARGET_ORG"
echo ""

# Org limits
echo -e "${CYAN}Org Limits${NC}"
sf org display limits --target-org "$TARGET_ORG"
echo ""

# Connected user
echo -e "${CYAN}Connected User${NC}"
sf org display user --target-org "$TARGET_ORG"
echo ""

# Recent deployments status
echo -e "${CYAN}Recent Deployments${NC}"
sf project deploy report --target-org "$TARGET_ORG" 2>/dev/null || echo "No recent deployments"
echo ""

# Open org
read -p "Open org in browser? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    sf org open --target-org "$TARGET_ORG"
fi

echo ""
