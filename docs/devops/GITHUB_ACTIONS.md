# GitHub Actions CI/CD

Configuration guide for automated deployments.

## Workflows

### PR Validation (`pr-validation.yml`)

**Trigger:** Pull requests to `main` or `develop`

**Actions:**
1. Generate delta package
2. Validate deployment (check-only)
3. Run tests (RunLocalTests)
4. Check code quality (ESLint + SF Scanner)
5. Comment PR with results

### UAT Deployment (`deploy-uat.yml`)

**Trigger:** Push to `develop` or manual

**Modes:**
- `validate-delta`: Validate changes only
- `validate-full`: Validate all metadata
- `deploy-delta`: Deploy changes
- `deploy-full`: Deploy all metadata

**Auto-tagging:** Creates `uat-deploy-YYYYMMDD-HHMMSS` on success

### Production Deployment (`deploy-production.yml`)

**Trigger:** Manual only (security)

**Features:**
- Confirmation required (`DEPLOY-TO-PROD`)
- Optional backup before deploy
- Delta or full mode
- Auto-tagging: `prod-YYYYMMDD-HHMMSS`

## GitHub Secrets Setup

Navigate to: Repository → Settings → Secrets → Actions

### Required Secrets

| Secret | Description |
|--------|-------------|
| `SFDX_AUTH_URL_UAT` | UAT org auth URL |
| `SFDX_AUTH_URL_PROD` | Production org auth URL |

### Generate Auth URL

```bash
# Connect to org
sf org login web --alias my-org

# Get auth URL
sf org display --target-org my-org --verbose
# Copy the "Sfdx Auth Url" value
```

## Environments Setup

Navigate to: Repository → Settings → Environments

### UAT Environment
- Name: `UAT`
- No protection rules (auto-deploy)

### Production Environment
- Name: `Production`
- Required reviewers: Add team members
- Deployment branches: `main` only

## Customization

### Change Test Level

Edit workflow files and modify:
```yaml
--test-level RunLocalTests
```

Options: `NoTestRun`, `RunSpecifiedTests`, `RunLocalTests`, `RunAllTestsInOrg`

### Add Slack Notifications

Add to workflow:
```yaml
- name: Notify Slack
  uses: 8398a7/action-slack@v3
  with:
    status: ${{ job.status }}
    webhook_url: ${{ secrets.SLACK_WEBHOOK }}
```
