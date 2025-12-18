#!/bin/bash

# ============================================================================
# Script: analyze-deploy-actions.sh
# Description: Analyse le delta entre deux branches et liste les actions
#              manuelles requises après déploiement
# Usage: ./scripts/analyze-deploy-actions.sh [source_branch] [target_branch]
#        Par défaut: develop -> main
# ============================================================================

set -e

# Couleurs pour l'affichage
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
BOLD='\033[1m'
NC='\033[0m' # No Color

# Branches par défaut
SOURCE_BRANCH="${1:-HEAD}"
TARGET_BRANCH="${2:-origin/main}"

# Fichier de sortie
OUTPUT_FILE="post-deploy-actions-$(date +%Y%m%d-%H%M%S).md"

echo -e "${BOLD}${BLUE}============================================${NC}"
echo -e "${BOLD}${BLUE}  Analyse des actions post-déploiement${NC}"
echo -e "${BOLD}${BLUE}============================================${NC}"
echo ""
echo -e "Source: ${GREEN}$SOURCE_BRANCH${NC}"
echo -e "Target: ${GREEN}$TARGET_BRANCH${NC}"
echo ""

# Fetch pour s'assurer d'avoir les dernières refs
git fetch origin --quiet 2>/dev/null || true

# Obtenir la liste des fichiers modifiés
echo -e "${CYAN}Analyse du delta...${NC}"
DELTA_FILES=$(git diff "$TARGET_BRANCH"..."$SOURCE_BRANCH" --name-only --diff-filter=A 2>/dev/null || git diff "$TARGET_BRANCH".."$SOURCE_BRANCH" --name-only --diff-filter=A)
MODIFIED_FILES=$(git diff "$TARGET_BRANCH"..."$SOURCE_BRANCH" --name-only --diff-filter=M 2>/dev/null || git diff "$TARGET_BRANCH".."$SOURCE_BRANCH" --name-only --diff-filter=M)

# Arrays pour stocker les résultats
declare -a NEW_FIELDS=()
declare -a NEW_APEX_CLASSES=()
declare -a NEW_LWC=()
declare -a NEW_AURA=()
declare -a NEW_FLOWS=()
declare -a NEW_OBJECTS=()
declare -a NEW_RECORD_TYPES=()
declare -a NEW_TABS=()
declare -a NEW_APPS=()
declare -a NEW_QUICK_ACTIONS=()
declare -a NEW_PERMISSION_SETS=()
declare -a NEW_VALIDATION_RULES=()
declare -a NEW_TRIGGERS=()
declare -a NEW_VF_PAGES=()
declare -a MODIFIED_FIELDS=()
declare -a MODIFIED_APEX=()
declare -a OTHER_NEW=()

# Analyser les nouveaux fichiers
while IFS= read -r file; do
    [[ -z "$file" ]] && continue

    case "$file" in
        */fields/*.field-meta.xml)
            # Extraire le nom de l'objet et du champ
            obj=$(echo "$file" | sed -n 's|.*/objects/\([^/]*\)/fields/.*|\1|p')
            field=$(basename "$file" .field-meta.xml)
            NEW_FIELDS+=("$obj.$field")
            ;;
        */classes/*.cls)
            if [[ "$file" != *Test.cls ]]; then
                class=$(basename "$file" .cls)
                NEW_APEX_CLASSES+=("$class")
            fi
            ;;
        */lwc/*/*)
            lwc=$(echo "$file" | sed -n 's|.*/lwc/\([^/]*\)/.*|\1|p')
            if [[ ! " ${NEW_LWC[*]} " =~ " ${lwc} " ]]; then
                NEW_LWC+=("$lwc")
            fi
            ;;
        */aura/*/*)
            aura=$(echo "$file" | sed -n 's|.*/aura/\([^/]*\)/.*|\1|p')
            if [[ ! " ${NEW_AURA[*]} " =~ " ${aura} " ]]; then
                NEW_AURA+=("$aura")
            fi
            ;;
        */flows/*.flow-meta.xml)
            flow=$(basename "$file" .flow-meta.xml)
            NEW_FLOWS+=("$flow")
            ;;
        */objects/*.object-meta.xml)
            obj=$(basename "$file" .object-meta.xml)
            NEW_OBJECTS+=("$obj")
            ;;
        */recordTypes/*.recordType-meta.xml)
            obj=$(echo "$file" | sed -n 's|.*/objects/\([^/]*\)/recordTypes/.*|\1|p')
            rt=$(basename "$file" .recordType-meta.xml)
            NEW_RECORD_TYPES+=("$obj.$rt")
            ;;
        */tabs/*.tab-meta.xml)
            tab=$(basename "$file" .tab-meta.xml)
            NEW_TABS+=("$tab")
            ;;
        */applications/*.app-meta.xml)
            app=$(basename "$file" .app-meta.xml)
            NEW_APPS+=("$app")
            ;;
        */quickActions/*.quickAction-meta.xml)
            qa=$(basename "$file" .quickAction-meta.xml)
            NEW_QUICK_ACTIONS+=("$qa")
            ;;
        */permissionsets/*.permissionset-meta.xml)
            ps=$(basename "$file" .permissionset-meta.xml)
            NEW_PERMISSION_SETS+=("$ps")
            ;;
        */validationRules/*.validationRule-meta.xml)
            obj=$(echo "$file" | sed -n 's|.*/objects/\([^/]*\)/validationRules/.*|\1|p')
            vr=$(basename "$file" .validationRule-meta.xml)
            NEW_VALIDATION_RULES+=("$obj.$vr")
            ;;
        */triggers/*.trigger)
            trigger=$(basename "$file" .trigger)
            NEW_TRIGGERS+=("$trigger")
            ;;
        */pages/*.page)
            page=$(basename "$file" .page)
            NEW_VF_PAGES+=("$page")
            ;;
        *)
            OTHER_NEW+=("$file")
            ;;
    esac
done <<< "$DELTA_FILES"

# Analyser les fichiers modifiés (pour info)
while IFS= read -r file; do
    [[ -z "$file" ]] && continue

    case "$file" in
        */fields/*.field-meta.xml)
            obj=$(echo "$file" | sed -n 's|.*/objects/\([^/]*\)/fields/.*|\1|p')
            field=$(basename "$file" .field-meta.xml)
            MODIFIED_FIELDS+=("$obj.$field")
            ;;
        */classes/*.cls)
            class=$(basename "$file" .cls)
            MODIFIED_APEX+=("$class")
            ;;
    esac
done <<< "$MODIFIED_FILES"

# ============================================================================
# Génération du rapport
# ============================================================================

echo ""
echo -e "${BOLD}${GREEN}============================================${NC}"
echo -e "${BOLD}${GREEN}  RAPPORT DES ACTIONS POST-DEPLOIEMENT${NC}"
echo -e "${BOLD}${GREEN}============================================${NC}"
echo ""

# Début du fichier markdown
cat > "$OUTPUT_FILE" << EOF
# Rapport des actions post-déploiement

**Date:** $(date '+%Y-%m-%d %H:%M:%S')
**Source:** $SOURCE_BRANCH
**Target:** $TARGET_BRANCH

---

EOF

# Compteur d'actions
ACTION_COUNT=0

# ============================================================================
# 1. NOUVEAUX CHAMPS - FLS (Field Level Security)
# ============================================================================
if [ ${#NEW_FIELDS[@]} -gt 0 ]; then
    echo -e "${BOLD}${RED}🔐 NOUVEAUX CHAMPS - Configuration FLS requise${NC}"
    echo ""
    echo "## 🔐 Nouveaux Champs - Field Level Security (FLS)" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo "**Action requise:** Configurer la visibilité des champs pour les profils/permission sets concernés." >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo "| Objet.Champ | Profils à configurer |" >> "$OUTPUT_FILE"
    echo "|-------------|---------------------|" >> "$OUTPUT_FILE"

    for field in "${NEW_FIELDS[@]}"; do
        echo -e "  ${YELLOW}→${NC} $field"
        echo "| \`$field\` | Admin, Standard User, ... |" >> "$OUTPUT_FILE"
        ((ACTION_COUNT++))
    done
    echo "" >> "$OUTPUT_FILE"
    echo "### Comment configurer:" >> "$OUTPUT_FILE"
    echo "\`\`\`" >> "$OUTPUT_FILE"
    echo "Setup → Object Manager → [Objet] → Fields → [Champ] → Set Field-Level Security" >> "$OUTPUT_FILE"
    echo "Ou: Setup → Profiles → [Profil] → Field-Level Security" >> "$OUTPUT_FILE"
    echo "\`\`\`" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo ""
fi

# ============================================================================
# 2. NOUVELLES CLASSES APEX - Apex Class Security
# ============================================================================
if [ ${#NEW_APEX_CLASSES[@]} -gt 0 ]; then
    echo -e "${BOLD}${RED}⚡ NOUVELLES CLASSES APEX - Configuration accès requise${NC}"
    echo ""
    echo "## ⚡ Nouvelles Classes Apex - Apex Class Access" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo "**Action requise:** Configurer l'accès aux classes Apex pour les profils concernés." >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo "| Classe Apex | Profils à autoriser |" >> "$OUTPUT_FILE"
    echo "|-------------|---------------------|" >> "$OUTPUT_FILE"

    for class in "${NEW_APEX_CLASSES[@]}"; do
        echo -e "  ${YELLOW}→${NC} $class"
        echo "| \`$class\` | Admin, Standard User, ... |" >> "$OUTPUT_FILE"
        ((ACTION_COUNT++))
    done
    echo "" >> "$OUTPUT_FILE"
    echo "### Comment configurer:" >> "$OUTPUT_FILE"
    echo "\`\`\`" >> "$OUTPUT_FILE"
    echo "Setup → Profiles → [Profil] → Apex Class Access → Edit" >> "$OUTPUT_FILE"
    echo "Ou: Setup → Apex Classes → [Classe] → Security" >> "$OUTPUT_FILE"
    echo "\`\`\`" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo ""
fi

# ============================================================================
# 3. NOUVEAUX LWC
# ============================================================================
if [ ${#NEW_LWC[@]} -gt 0 ]; then
    echo -e "${BOLD}${CYAN}🧩 NOUVEAUX LWC${NC}"
    echo ""
    echo "## 🧩 Nouveaux Lightning Web Components" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo "**Action possible:** Vérifier que les LWC sont bien exposés et accessibles." >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"

    for lwc in "${NEW_LWC[@]}"; do
        echo -e "  ${YELLOW}→${NC} $lwc"
        echo "- \`$lwc\`" >> "$OUTPUT_FILE"
    done
    echo "" >> "$OUTPUT_FILE"
    echo ""
fi

# ============================================================================
# 4. NOUVEAUX FLOWS
# ============================================================================
if [ ${#NEW_FLOWS[@]} -gt 0 ]; then
    echo -e "${BOLD}${RED}🔄 NOUVEAUX FLOWS - Activation requise${NC}"
    echo ""
    echo "## 🔄 Nouveaux Flows - Activation" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo "**Action requise:** Activer les flows et configurer les permissions si nécessaire." >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"

    for flow in "${NEW_FLOWS[@]}"; do
        echo -e "  ${YELLOW}→${NC} $flow"
        echo "- [ ] \`$flow\` - Activer et tester" >> "$OUTPUT_FILE"
        ((ACTION_COUNT++))
    done
    echo "" >> "$OUTPUT_FILE"
    echo "### Comment configurer:" >> "$OUTPUT_FILE"
    echo "\`\`\`" >> "$OUTPUT_FILE"
    echo "Setup → Flows → [Flow] → Activate" >> "$OUTPUT_FILE"
    echo "Pour les permissions: Setup → Profiles → [Profil] → Flow Access" >> "$OUTPUT_FILE"
    echo "\`\`\`" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo ""
fi

# ============================================================================
# 5. NOUVEAUX RECORD TYPES
# ============================================================================
if [ ${#NEW_RECORD_TYPES[@]} -gt 0 ]; then
    echo -e "${BOLD}${RED}📋 NOUVEAUX RECORD TYPES - Assignation profils requise${NC}"
    echo ""
    echo "## 📋 Nouveaux Record Types - Assignation Profils" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo "**Action requise:** Assigner les record types aux profils concernés." >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"

    for rt in "${NEW_RECORD_TYPES[@]}"; do
        echo -e "  ${YELLOW}→${NC} $rt"
        echo "- [ ] \`$rt\`" >> "$OUTPUT_FILE"
        ((ACTION_COUNT++))
    done
    echo "" >> "$OUTPUT_FILE"
    echo "### Comment configurer:" >> "$OUTPUT_FILE"
    echo "\`\`\`" >> "$OUTPUT_FILE"
    echo "Setup → Profiles → [Profil] → Object Settings → [Objet] → Record Types" >> "$OUTPUT_FILE"
    echo "\`\`\`" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo ""
fi

# ============================================================================
# 6. NOUVEAUX TABS
# ============================================================================
if [ ${#NEW_TABS[@]} -gt 0 ]; then
    echo -e "${BOLD}${RED}📑 NOUVEAUX TABS - Visibilité profils requise${NC}"
    echo ""
    echo "## 📑 Nouveaux Tabs - Visibilité Profils" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo "**Action requise:** Configurer la visibilité des tabs pour les profils." >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"

    for tab in "${NEW_TABS[@]}"; do
        echo -e "  ${YELLOW}→${NC} $tab"
        echo "- [ ] \`$tab\`" >> "$OUTPUT_FILE"
        ((ACTION_COUNT++))
    done
    echo "" >> "$OUTPUT_FILE"
    echo "### Comment configurer:" >> "$OUTPUT_FILE"
    echo "\`\`\`" >> "$OUTPUT_FILE"
    echo "Setup → Profiles → [Profil] → Tab Settings" >> "$OUTPUT_FILE"
    echo "\`\`\`" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo ""
fi

# ============================================================================
# 7. NOUVELLES APPS
# ============================================================================
if [ ${#NEW_APPS[@]} -gt 0 ]; then
    echo -e "${BOLD}${RED}📱 NOUVELLES APPS - Assignation profils requise${NC}"
    echo ""
    echo "## 📱 Nouvelles Applications - Assignation Profils" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo "**Action requise:** Assigner les applications aux profils." >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"

    for app in "${NEW_APPS[@]}"; do
        echo -e "  ${YELLOW}→${NC} $app"
        echo "- [ ] \`$app\`" >> "$OUTPUT_FILE"
        ((ACTION_COUNT++))
    done
    echo "" >> "$OUTPUT_FILE"
    echo ""
fi

# ============================================================================
# 8. NOUVELLES QUICK ACTIONS
# ============================================================================
if [ ${#NEW_QUICK_ACTIONS[@]} -gt 0 ]; then
    echo -e "${BOLD}${CYAN}⚡ NOUVELLES QUICK ACTIONS${NC}"
    echo ""
    echo "## ⚡ Nouvelles Quick Actions" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo "**Action possible:** Vérifier que les Quick Actions sont bien ajoutées aux Page Layouts." >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"

    for qa in "${NEW_QUICK_ACTIONS[@]}"; do
        echo -e "  ${YELLOW}→${NC} $qa"
        echo "- [ ] \`$qa\` - Vérifier présence dans layouts" >> "$OUTPUT_FILE"
    done
    echo "" >> "$OUTPUT_FILE"
    echo ""
fi

# ============================================================================
# 9. NOUVELLES VALIDATION RULES
# ============================================================================
if [ ${#NEW_VALIDATION_RULES[@]} -gt 0 ]; then
    echo -e "${BOLD}${CYAN}✅ NOUVELLES VALIDATION RULES${NC}"
    echo ""
    echo "## ✅ Nouvelles Validation Rules" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo "**Info:** Vérifier que les règles sont actives et fonctionnent comme attendu." >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"

    for vr in "${NEW_VALIDATION_RULES[@]}"; do
        echo -e "  ${YELLOW}→${NC} $vr"
        echo "- [ ] \`$vr\` - Tester le comportement" >> "$OUTPUT_FILE"
    done
    echo "" >> "$OUTPUT_FILE"
    echo ""
fi

# ============================================================================
# 10. NOUVEAUX TRIGGERS
# ============================================================================
if [ ${#NEW_TRIGGERS[@]} -gt 0 ]; then
    echo -e "${BOLD}${CYAN}🎯 NOUVEAUX TRIGGERS${NC}"
    echo ""
    echo "## 🎯 Nouveaux Triggers" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo "**Info:** Les triggers sont automatiquement actifs. Vérifier le comportement." >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"

    for trigger in "${NEW_TRIGGERS[@]}"; do
        echo -e "  ${YELLOW}→${NC} $trigger"
        echo "- [ ] \`$trigger\` - Vérifier le comportement" >> "$OUTPUT_FILE"
    done
    echo "" >> "$OUTPUT_FILE"
    echo ""
fi

# ============================================================================
# 11. NOUVELLES PAGES VF
# ============================================================================
if [ ${#NEW_VF_PAGES[@]} -gt 0 ]; then
    echo -e "${BOLD}${RED}📄 NOUVELLES PAGES VISUALFORCE - Sécurité requise${NC}"
    echo ""
    echo "## 📄 Nouvelles Pages Visualforce - Sécurité" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo "**Action requise:** Configurer l'accès aux pages VF pour les profils." >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"

    for page in "${NEW_VF_PAGES[@]}"; do
        echo -e "  ${YELLOW}→${NC} $page"
        echo "- [ ] \`$page\`" >> "$OUTPUT_FILE"
        ((ACTION_COUNT++))
    done
    echo "" >> "$OUTPUT_FILE"
    echo "### Comment configurer:" >> "$OUTPUT_FILE"
    echo "\`\`\`" >> "$OUTPUT_FILE"
    echo "Setup → Profiles → [Profil] → Visualforce Page Access" >> "$OUTPUT_FILE"
    echo "\`\`\`" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo ""
fi

# ============================================================================
# RÉSUMÉ DES CHAMPS MODIFIÉS (info)
# ============================================================================
if [ ${#MODIFIED_FIELDS[@]} -gt 0 ]; then
    echo -e "${BOLD}${BLUE}📝 CHAMPS MODIFIÉS (info)${NC}"
    echo ""
    echo "## 📝 Champs Modifiés (information)" >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"
    echo "Ces champs ont été modifiés. Vérifier si les modifications impactent les configurations existantes." >> "$OUTPUT_FILE"
    echo "" >> "$OUTPUT_FILE"

    for field in "${MODIFIED_FIELDS[@]}"; do
        echo -e "  ${BLUE}→${NC} $field"
        echo "- \`$field\`" >> "$OUTPUT_FILE"
    done
    echo "" >> "$OUTPUT_FILE"
    echo ""
fi

# ============================================================================
# RÉSUMÉ FINAL
# ============================================================================
echo "---" >> "$OUTPUT_FILE"
echo "" >> "$OUTPUT_FILE"
echo "## 📊 Résumé" >> "$OUTPUT_FILE"
echo "" >> "$OUTPUT_FILE"
echo "| Catégorie | Nombre |" >> "$OUTPUT_FILE"
echo "|-----------|--------|" >> "$OUTPUT_FILE"
echo "| Nouveaux champs | ${#NEW_FIELDS[@]} |" >> "$OUTPUT_FILE"
echo "| Nouvelles classes Apex | ${#NEW_APEX_CLASSES[@]} |" >> "$OUTPUT_FILE"
echo "| Nouveaux LWC | ${#NEW_LWC[@]} |" >> "$OUTPUT_FILE"
echo "| Nouveaux Flows | ${#NEW_FLOWS[@]} |" >> "$OUTPUT_FILE"
echo "| Nouveaux Record Types | ${#NEW_RECORD_TYPES[@]} |" >> "$OUTPUT_FILE"
echo "| Nouvelles Quick Actions | ${#NEW_QUICK_ACTIONS[@]} |" >> "$OUTPUT_FILE"
echo "| **Actions manuelles requises** | **$ACTION_COUNT** |" >> "$OUTPUT_FILE"
echo "" >> "$OUTPUT_FILE"

echo -e "${BOLD}${GREEN}============================================${NC}"
echo -e "${BOLD}${GREEN}  RÉSUMÉ${NC}"
echo -e "${BOLD}${GREEN}============================================${NC}"
echo ""
echo -e "  Nouveaux champs:        ${BOLD}${#NEW_FIELDS[@]}${NC}"
echo -e "  Nouvelles classes Apex: ${BOLD}${#NEW_APEX_CLASSES[@]}${NC}"
echo -e "  Nouveaux LWC:           ${BOLD}${#NEW_LWC[@]}${NC}"
echo -e "  Nouveaux Flows:         ${BOLD}${#NEW_FLOWS[@]}${NC}"
echo -e "  Nouveaux Record Types:  ${BOLD}${#NEW_RECORD_TYPES[@]}${NC}"
echo -e "  Nouvelles Quick Actions:${BOLD}${#NEW_QUICK_ACTIONS[@]}${NC}"
echo ""
echo -e "${BOLD}${RED}  Actions manuelles requises: $ACTION_COUNT${NC}"
echo ""
echo -e "${GREEN}Rapport généré: ${BOLD}$OUTPUT_FILE${NC}"
echo ""
