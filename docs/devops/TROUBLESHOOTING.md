# Troubleshooting Guide

Common issues and solutions.

## Connection Issues

### "Org not found or not connected"

```bash
# List connected orgs
sf org list

# Reconnect
sf org login web --alias my-org

# Set default org
sf config set target-org my-org
```

### Auth URL expired

```bash
# Remove old connection
sf org logout --target-org my-org

# Reconnect
sf org login web --alias my-org
```

## Deployment Issues

### "No changes detected"

```bash
# Check git status
git status

# View changes since commit
git diff --name-only HEAD~5

# Check if files are in force-app/
git diff --name-only HEAD~5 | grep "^force-app/"
```

### "Validation failed"

```bash
# Check deployment status
sf project deploy report --target-org my-org

# Validate with verbose output
sf project deploy validate \
  --source-dir force-app \
  --target-org my-org \
  --test-level RunLocalTests \
  --verbose
```

### Component errors

Common issues:
- **Missing dependencies**: Deploy parent objects first
- **Field type mismatch**: Check field definitions
- **Permission issues**: Verify user permissions

## CI/CD Issues

### GitHub Actions failing

1. Check workflow logs in GitHub Actions tab
2. Verify secrets are set correctly
3. Check `SFDX_AUTH_URL` format

### Auth URL format

Correct format:
```
force://PlatformCLI::...@instance.salesforce.com
```

To get auth URL:
```bash
sf org display --target-org my-org --verbose
```

## Script Issues

### "Permission denied"

```bash
# Make scripts executable
chmod +x scripts/**/*.sh
```

### "Command not found: sf"

```bash
# Install Salesforce CLI
npm install -g @salesforce/cli

# Verify installation
sf version
```

## Delta Deployment Issues

### Files not detected

```bash
# Check file filter
git diff --name-only HEAD~1 HEAD | grep "^force-app/"

# Use different reference
./scripts/deploy/deploy-delta.sh develop my-org NoTestRun
```

### sfdx-git-delta errors

```bash
# Install/update plugin
sf plugins install sfdx-git-delta

# Or with prompt bypass
echo "y" | sf plugins install sfdx-git-delta
```

## Quick Fixes

### Reset local changes

```bash
# Discard all local changes
git checkout -- .

# Reset to remote
git fetch origin
git reset --hard origin/develop
```

### Clear Salesforce cache

```bash
# Remove local tracking files
rm -rf .sf/ .sfdx/
```

### Force retrieve from org

```bash
sf project retrieve start \
  --target-org my-org \
  --ignore-conflicts
```

## Getting Help

1. Check logs with `--verbose` flag
2. Review GitHub Actions logs
3. Check Salesforce deployment status in Setup
4. Contact the DevOps team
