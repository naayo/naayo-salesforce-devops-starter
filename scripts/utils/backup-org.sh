#!/bin/bash

################################################################################
# Script: backup-org.sh
# Description: Create a complete backup of a Salesforce org
# Usage: ./backup-org.sh [TARGET_ORG]
################################################################################

set -e

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

TARGET_ORG=${1:-""}
BACKUP_DIR="backups"
TIMESTAMP=$(date +%Y%m%d-%H%M%S)

# Check if TARGET_ORG is provided
if [ -z "$TARGET_ORG" ]; then
    echo -e "${RED}Error: TARGET_ORG is required${NC}"
    echo -e "${YELLOW}Usage: ./backup-org.sh [TARGET_ORG]${NC}"
    echo ""
    echo -e "${YELLOW}Available orgs:${NC}"
    sf org list
    exit 1
fi

BACKUP_PATH="$BACKUP_DIR/$TARGET_ORG-$TIMESTAMP"

echo -e "${BLUE}================================================${NC}"
echo -e "${BLUE}   Backup Salesforce Org${NC}"
echo -e "${BLUE}================================================${NC}"
echo ""
echo -e "${YELLOW}Configuration:${NC}"
echo -e "  - Org: ${GREEN}$TARGET_ORG${NC}"
echo -e "  - Destination: ${GREEN}$BACKUP_PATH${NC}"
echo ""

# Verify org connection
echo -e "${BLUE}[1/3]${NC} Verifying connection..."
if ! sf org display --target-org "$TARGET_ORG" &> /dev/null; then
    echo -e "${RED}Org not connected: $TARGET_ORG${NC}"
    echo -e "${YELLOW}Available orgs:${NC}"
    sf org list
    exit 1
fi
echo -e "${GREEN}Org connected${NC}"
echo ""

# Create backup directory
echo -e "${BLUE}[2/3]${NC} Creating backup directory..."
mkdir -p "$BACKUP_PATH"
echo -e "${GREEN}Directory created: $BACKUP_PATH${NC}"
echo ""

# Retrieve metadata
echo -e "${BLUE}[3/3]${NC} Retrieving metadata..."
echo -e "${YELLOW}This may take several minutes...${NC}"
echo ""

# Generate complete package.xml
if [ -f "manifest/package.xml" ]; then
    PACKAGE_FILE="manifest/package.xml"
else
    echo -e "${YELLOW}Generating complete package.xml...${NC}"
    sf project generate manifest \
        --source-dir force-app \
        --output-dir "$BACKUP_PATH" \
        --name package > /dev/null 2>&1
    PACKAGE_FILE="$BACKUP_PATH/package.xml"
fi

# Retrieve from org
if sf project retrieve start \
    --manifest "$PACKAGE_FILE" \
    --target-org "$TARGET_ORG" \
    --output-dir "$BACKUP_PATH" \
    --wait 20; then

    echo ""
    echo -e "${GREEN}================================================${NC}"
    echo -e "${GREEN}   Backup successful!${NC}"
    echo -e "${GREEN}================================================${NC}"
    echo ""
    echo -e "${GREEN}Backup available in: $BACKUP_PATH${NC}"

    # Create info file
    cat > "$BACKUP_PATH/backup-info.txt" <<EOF
Salesforce Backup
=================
Org: $TARGET_ORG
Date: $(date)
User: $(whoami)
Commit: $(git rev-parse --short HEAD 2>/dev/null || echo "N/A")
Branch: $(git branch --show-current 2>/dev/null || echo "N/A")
EOF

    echo -e "${YELLOW}Backup information saved${NC}"

    # Optional compression
    read -p "Compress the backup? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo -e "${YELLOW}Compressing...${NC}"
        tar -czf "$BACKUP_PATH.tar.gz" -C "$BACKUP_DIR" "$(basename $BACKUP_PATH)"
        echo -e "${GREEN}Archive created: $BACKUP_PATH.tar.gz${NC}"

        read -p "Delete uncompressed folder? (y/n) " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            rm -rf "$BACKUP_PATH"
            echo -e "${GREEN}Folder deleted${NC}"
        fi
    fi

else
    echo ""
    echo -e "${RED}================================================${NC}"
    echo -e "${RED}   Backup failed${NC}"
    echo -e "${RED}================================================${NC}"
    exit 1
fi

echo ""
