#!/bin/bash

################################################################################
# Salesforce DevOps Starter - Setup Script
# This script initializes your project with custom settings
################################################################################

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

echo -e "${BLUE}================================================${NC}"
echo -e "${BLUE}   Salesforce DevOps Starter - Setup${NC}"
echo -e "${BLUE}================================================${NC}"
echo ""

# Project name
echo -e "${CYAN}Project Configuration${NC}"
echo ""
read -p "Project name (e.g., my-salesforce-project): " PROJECT_NAME
if [ -z "$PROJECT_NAME" ]; then
    PROJECT_NAME="salesforce-project"
fi

# API Version
read -p "Salesforce API version (default: 60.0): " API_VERSION
if [ -z "$API_VERSION" ]; then
    API_VERSION="60.0"
fi

# Default branch
read -p "Default development branch (default: develop): " DEV_BRANCH
if [ -z "$DEV_BRANCH" ]; then
    DEV_BRANCH="develop"
fi

echo ""
echo -e "${YELLOW}Configuration Summary:${NC}"
echo -e "  - Project name: ${GREEN}$PROJECT_NAME${NC}"
echo -e "  - API version: ${GREEN}$API_VERSION${NC}"
echo -e "  - Dev branch: ${GREEN}$DEV_BRANCH${NC}"
echo ""

read -p "Continue with this configuration? (y/n) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}Setup cancelled${NC}"
    exit 0
fi

echo ""
echo -e "${BLUE}Applying configuration...${NC}"
echo ""

# Update sfdx-project.json
echo -e "${YELLOW}Updating sfdx-project.json...${NC}"
cat > sfdx-project.json << EOF
{
  "packageDirectories": [
    {
      "path": "force-app",
      "default": true
    }
  ],
  "name": "$PROJECT_NAME",
  "namespace": "",
  "sfdcLoginUrl": "https://login.salesforce.com",
  "sourceApiVersion": "$API_VERSION"
}
EOF
echo -e "${GREEN}Done${NC}"

# Update package.xml version
echo -e "${YELLOW}Updating manifest/package.xml...${NC}"
sed -i.bak "s/<version>.*<\/version>/<version>$API_VERSION<\/version>/" manifest/package.xml
rm -f manifest/package.xml.bak
echo -e "${GREEN}Done${NC}"

# Update workflow branch references if needed
if [ "$DEV_BRANCH" != "develop" ]; then
    echo -e "${YELLOW}Updating workflow branch references...${NC}"
    for file in .github/workflows/*.yml; do
        sed -i.bak "s/develop/$DEV_BRANCH/g" "$file"
        rm -f "$file.bak"
    done
    echo -e "${GREEN}Done${NC}"
fi

# Make scripts executable
echo -e "${YELLOW}Making scripts executable...${NC}"
chmod +x scripts/**/*.sh 2>/dev/null || true
echo -e "${GREEN}Done${NC}"

# Initialize git if not already
if [ ! -d ".git" ]; then
    echo -e "${YELLOW}Initializing git repository...${NC}"
    git init
    echo -e "${GREEN}Done${NC}"
fi

echo ""
echo -e "${GREEN}================================================${NC}"
echo -e "${GREEN}   Setup Complete!${NC}"
echo -e "${GREEN}================================================${NC}"
echo ""
echo -e "${CYAN}Next Steps:${NC}"
echo ""
echo -e "1. ${YELLOW}Connect to your Salesforce orgs:${NC}"
echo -e "   sf org login web --alias dev-org"
echo -e "   sf org login web --alias uat-org"
echo -e "   sf org login web --alias prod-org"
echo ""
echo -e "2. ${YELLOW}Create GitHub repository and push:${NC}"
echo -e "   git add ."
echo -e "   git commit -m \"Initial commit: Salesforce DevOps setup\""
echo -e "   git branch -M main"
echo -e "   git remote add origin <your-repo-url>"
echo -e "   git push -u origin main"
echo ""
echo -e "3. ${YELLOW}Create develop branch:${NC}"
echo -e "   git checkout -b $DEV_BRANCH"
echo -e "   git push -u origin $DEV_BRANCH"
echo ""
echo -e "4. ${YELLOW}Configure GitHub secrets (see docs/devops/GITHUB_SETUP.md):${NC}"
echo -e "   - SFDX_AUTH_URL_UAT"
echo -e "   - SFDX_AUTH_URL_PROD"
echo ""
echo -e "5. ${YELLOW}Read the documentation:${NC}"
echo -e "   - docs/devops/QUICK_START.md"
echo -e "   - docs/devops/WORKFLOW.md"
echo ""
echo -e "${GREEN}Happy coding!${NC}"
echo ""
