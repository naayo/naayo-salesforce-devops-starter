# Scripts Documentation

Complete reference for all deployment and utility scripts.

## Deployment Scripts

### deploy-delta.sh

Deploy only modified files since a specific commit.

```bash
./scripts/deploy/deploy-delta.sh [FROM_COMMIT] [TARGET_ORG] [TEST_LEVEL]

# Examples
./scripts/deploy/deploy-delta.sh HEAD~1 dev-org NoTestRun
./scripts/deploy/deploy-delta.sh HEAD~5 uat-org RunLocalTests
./scripts/deploy/deploy-delta.sh develop prod-org RunLocalTests
```

**Parameters:**
- `FROM_COMMIT`: Git reference (commit, tag, branch)
- `TARGET_ORG`: Salesforce org alias
- `TEST_LEVEL`: NoTestRun, RunSpecifiedTests, RunLocalTests, RunAllTestsInOrg

### validate.sh

Validate deployment without executing (check-only).

```bash
./scripts/deploy/validate.sh [FROM_COMMIT] [TARGET_ORG] [TEST_LEVEL]

# Example
./scripts/deploy/validate.sh HEAD~1 uat-org RunLocalTests
```

### generate-package.sh

Generate package.xml from git changes.

```bash
./scripts/deploy/generate-package.sh [FROM_COMMIT] [OUTPUT_FILE]

# Example
./scripts/deploy/generate-package.sh HEAD~5 manifest/delta-package.xml
```

## Utility Scripts

### backup-org.sh

Create complete org backup.

```bash
./scripts/utils/backup-org.sh [TARGET_ORG]

# Example
./scripts/utils/backup-org.sh prod-org
```

### quick-deploy.sh

Deploy validated changes without retesting.

```bash
./scripts/utils/quick-deploy.sh [VALIDATION_ID] [TARGET_ORG]

# Example
./scripts/utils/quick-deploy.sh 0Af... prod-org
```

### rollback.sh

Rollback to a previous version.

```bash
./scripts/utils/rollback.sh [TAG_OR_COMMIT] [TARGET_ORG]

# Example
./scripts/utils/rollback.sh prod-20250101-120000 prod-org
```

### org-info.sh

Display org information.

```bash
./scripts/utils/org-info.sh [TARGET_ORG]
```

### code-quality.sh

Run code quality checks.

```bash
# Check only
./scripts/utils/code-quality.sh

# With auto-fix
./scripts/utils/code-quality.sh --fix
```

## Making Scripts Executable

```bash
chmod +x scripts/**/*.sh
```
