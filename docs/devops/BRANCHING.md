# Branching Strategy

GitFlow-based strategy for Salesforce development.

## Branch Structure

```
main (Production)
├── develop (UAT/Staging)
│   ├── feature/TICKET-123-description
│   ├── feature/TICKET-456-other-feature
│   └── bugfix/TICKET-789-fix-issue
└── hotfix/TICKET-999-critical-fix
```

## Branch Types

### main
- **Purpose:** Production-ready code
- **Deploys to:** Production org
- **Protection:** Required PR, required reviews
- **Direct commits:** Never

### develop
- **Purpose:** Integration branch for UAT
- **Deploys to:** UAT org (automatic)
- **Protection:** Required PR
- **Direct commits:** Never

### feature/*
- **Purpose:** New features
- **Naming:** `feature/TICKET-ID-short-description`
- **Created from:** develop
- **Merges to:** develop
- **Lifespan:** Short (days, not weeks)

### bugfix/*
- **Purpose:** Non-critical bug fixes
- **Naming:** `bugfix/TICKET-ID-short-description`
- **Created from:** develop
- **Merges to:** develop

### hotfix/*
- **Purpose:** Critical production fixes
- **Naming:** `hotfix/TICKET-ID-short-description`
- **Created from:** main
- **Merges to:** main AND develop
- **Deploys to:** Production (priority)

## Workflow Examples

### Standard Feature

```bash
# Start
git checkout develop
git pull origin develop
git checkout -b feature/TICKET-123-add-login

# Work...
git add .
git commit -m "feat: Add login functionality"
git push origin feature/TICKET-123-add-login

# Create PR to develop
# After merge, auto-deploys to UAT
```

### Hotfix

```bash
# Start from main
git checkout main
git pull origin main
git checkout -b hotfix/TICKET-999-fix-critical-bug

# Fix...
git add .
git commit -m "fix: Critical bug in payment flow"
git push origin hotfix/TICKET-999-fix-critical-bug

# Create PR to main
# After merge, manually deploy to Production
# Then merge main back to develop
git checkout develop
git merge main
git push origin develop
```

## Branch Protection Rules

### main
- Require pull request
- Require 1+ approvals
- Require status checks to pass
- Include administrators

### develop
- Require pull request
- Require status checks to pass

## Tips

1. **Keep branches short-lived** - Merge frequently
2. **One feature per branch** - Single responsibility
3. **Pull before push** - Stay up to date
4. **Use meaningful names** - Include ticket ID
