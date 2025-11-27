# GitHub Repository Setup

Initial configuration guide for the repository.

## 1. Create GitHub Secrets

Navigate to: **Repository → Settings → Secrets and variables → Actions**

### Required Secrets

| Secret Name | Value |
|-------------|-------|
| `SFDX_AUTH_URL_UAT` | UAT org authentication URL |
| `SFDX_AUTH_URL_PROD` | Production org authentication URL |

### How to get Auth URL

```bash
# 1. Connect to your org
sf org login web --alias my-org

# 2. Display org info with auth URL
sf org display --target-org my-org --verbose

# 3. Copy the "Sfdx Auth Url" value
# Format: force://PlatformCLI::...@instance.salesforce.com
```

## 2. Configure Environments

Navigate to: **Repository → Settings → Environments**

### Create UAT Environment

1. Click "New environment"
2. Name: `UAT`
3. No protection rules needed (auto-deploy)

### Create Production Environment

1. Click "New environment"
2. Name: `Production`
3. Configure protection rules:
   - Check "Required reviewers"
   - Add team members who can approve deployments
   - Optionally set "Deployment branches" to `main` only

## 3. Branch Protection Rules

Navigate to: **Repository → Settings → Branches**

### Protect `main` branch

1. Click "Add rule"
2. Branch name pattern: `main`
3. Enable:
   - Require a pull request before merging
   - Require approvals (1 or more)
   - Require status checks to pass
   - Include administrators

### Protect `develop` branch

1. Click "Add rule"
2. Branch name pattern: `develop`
3. Enable:
   - Require a pull request before merging
   - Require status checks to pass

## 4. Create Initial Branches

```bash
# Create develop branch
git checkout -b develop
git push -u origin develop

# Set develop as default branch in GitHub settings
```

## 5. Verify Setup

### Test PR Validation

1. Create a test branch
   ```bash
   git checkout -b test/setup-verification
   echo "// test" >> force-app/main/default/classes/TestClass.cls
   git add .
   git commit -m "test: Verify CI/CD setup"
   git push origin test/setup-verification
   ```

2. Create PR to `develop`
3. Verify GitHub Actions runs
4. Delete test branch after verification

### Test UAT Deployment

1. Merge a PR to `develop`
2. Check GitHub Actions for UAT deployment
3. Verify tag creation

## 6. Team Onboarding

Share with your team:

1. Repository access
2. [QUICK_START.md](QUICK_START.md) link
3. Org connection instructions
4. Branching conventions

## Checklist

- [ ] GitHub Secrets configured
- [ ] Environments created (UAT, Production)
- [ ] Branch protection rules set
- [ ] `develop` branch created
- [ ] CI/CD workflows tested
- [ ] Team notified and onboarded
