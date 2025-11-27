# Quick Start Guide

Get started with the Salesforce DevOps workflow in 5 minutes.

## Prerequisites

- Salesforce CLI installed (`npm install -g @salesforce/cli`)
- Git installed
- GitHub account with repository access

## Step 1: Clone and Setup

```bash
# Clone the repository
git clone <your-repo-url>
cd <your-project>

# Make scripts executable
chmod +x scripts/**/*.sh
```

## Step 2: Connect to Salesforce Orgs

```bash
# List current connections
sf org list

# Connect to an org
sf org login web --alias dev-org
sf org login web --alias uat-org
sf org login web --alias prod-org
```

## Step 3: Your First Deployment

```bash
# Create a feature branch
git checkout -b feature/my-feature

# Make changes in your Salesforce org
# ... develop ...

# Deploy delta changes locally
./scripts/deploy/deploy-delta.sh HEAD~1 dev-org NoTestRun

# Commit and push
git add .
git commit -m "feat: My feature description"
git push origin feature/my-feature
```

## Step 4: Create a Pull Request

1. Go to GitHub
2. Create a Pull Request to `develop`
3. CI/CD will automatically validate

## Common Commands

```bash
# Deploy delta (only changes)
./scripts/deploy/deploy-delta.sh HEAD~1 my-org NoTestRun

# Validate before deploying
./scripts/deploy/validate.sh HEAD~1 my-org RunLocalTests

# Check code quality
./scripts/utils/code-quality.sh

# Backup an org
./scripts/utils/backup-org.sh my-org

# Get org info
./scripts/utils/org-info.sh my-org
```

## Workflow Overview

```
feature/* → develop (UAT) → main (Production)
     ↑          ↑              ↑
   PR+CI    Auto deploy    Manual deploy
```

## Next Steps

- Read [WORKFLOW.md](WORKFLOW.md) for the complete process
- Review [SCRIPTS.md](SCRIPTS.md) for all available commands
- Check [GITHUB_SETUP.md](GITHUB_SETUP.md) for initial configuration
