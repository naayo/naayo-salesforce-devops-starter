# Development Workflow

Complete guide for the Salesforce development process.

## Branch Strategy

```
main (Production)
  ↑ PR + Manual approval
develop (UAT)
  ↑ PR + Auto validation
feature/* (Development)
```

## Daily Workflow

### 1. Start a New Feature

```bash
# Always start from develop
git checkout develop
git pull origin develop

# Create feature branch
git checkout -b feature/TICKET-123-description
```

### 2. Develop

- Make changes in your development org
- Retrieve changes: `sf project retrieve start --target-org dev-org`
- Test locally

### 3. Deploy Locally (Optional)

```bash
# Quick deploy without tests
./scripts/deploy/deploy-delta.sh HEAD~1 dev-org NoTestRun

# Or validate first
./scripts/deploy/validate.sh HEAD~1 dev-org RunLocalTests
```

### 4. Commit and Push

```bash
git add .
git commit -m "feat: Add new feature for TICKET-123"
git push origin feature/TICKET-123-description
```

### 5. Create Pull Request

1. Go to GitHub
2. Create PR: `feature/*` → `develop`
3. CI/CD validates automatically
4. Review and merge

### 6. UAT Deployment

- Automatic after merge to `develop`
- Or manual via GitHub Actions

### 7. Production Deployment

1. Create PR: `develop` → `main`
2. Review and approve
3. Merge
4. Go to GitHub Actions
5. Run "Deploy to Production"
6. Confirm with `DEPLOY-TO-PROD`

## Commit Message Convention

```
<type>: <description>

Types:
- feat: New feature
- fix: Bug fix
- refactor: Code refactoring
- docs: Documentation
- test: Tests
- chore: Maintenance
```

## Test Levels

| Level | Description | When to Use |
|-------|-------------|-------------|
| NoTestRun | No tests | Local dev only |
| RunSpecifiedTests | Specific tests | Targeted changes |
| RunLocalTests | All local tests | UAT, PRs |
| RunAllTestsInOrg | All tests | Production |
