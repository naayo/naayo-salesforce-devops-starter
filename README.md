# Salesforce DevOps Starter

A complete DevOps framework for Salesforce projects with CI/CD, delta deployments, and best practices.

## Features

- **GitHub Actions CI/CD** - Automated validation, UAT deployment, and production deployment
- **Delta Deployments** - Deploy only what changed (80% faster)
- **Multi-Environment** - Separate configs for Dev, UAT, and Production
- **Code Quality** - ESLint for LWC, SF Scanner for Apex
- **Rollback Support** - Easy rollback to previous versions
- **Complete Documentation** - Everything you need to get started

## Quick Start

### 1. Use this template

Click "Use this template" on GitHub or clone manually:

```bash
git clone https://github.com/YOUR_USERNAME/salesforce-devops-starter.git my-project
cd my-project
```

### 2. Run setup

```bash
chmod +x setup.sh
./setup.sh
```

### 3. Connect to Salesforce

```bash
sf org login web --alias dev-org
sf org login web --alias uat-org
sf org login web --alias prod-org
```

### 4. Start developing

```bash
# Create feature branch
git checkout -b feature/my-feature

# Make changes...

# Deploy delta
./scripts/deploy/deploy-delta.sh HEAD~1 dev-org NoTestRun

# Commit and push
git add .
git commit -m "feat: Add my feature"
git push origin feature/my-feature
```

## Project Structure

```
.
├── .github/workflows/      # CI/CD pipelines
│   ├── pr-validation.yml   # PR validation
│   ├── deploy-uat.yml      # UAT deployment
│   └── deploy-production.yml # Production deployment
├── scripts/
│   ├── deploy/             # Deployment scripts
│   │   ├── deploy-delta.sh
│   │   ├── validate.sh
│   │   └── generate-package.sh
│   └── utils/              # Utility scripts
│       ├── backup-org.sh
│       ├── code-quality.sh
│       ├── org-info.sh
│       ├── quick-deploy.sh
│       └── rollback.sh
├── docs/devops/            # Documentation
├── force-app/              # Salesforce metadata
├── .forceignore            # Base ignore file
├── .forceignore.uat        # UAT-specific
├── .forceignore.production # Production-specific
└── setup.sh                # Initial setup script
```

## Workflow

```
feature/* ──PR──> develop ──PR──> main
                     │              │
                     ▼              ▼
                   UAT           Production
                (auto-deploy)   (manual deploy)
```

## Documentation

| Document | Description |
|----------|-------------|
| [Quick Start](docs/devops/QUICK_START.md) | Get started in 5 minutes |
| [Workflow](docs/devops/WORKFLOW.md) | Development process |
| [Scripts](docs/devops/SCRIPTS.md) | Script reference |
| [GitHub Actions](docs/devops/GITHUB_ACTIONS.md) | CI/CD setup |
| [Branching](docs/devops/BRANCHING.md) | Branch strategy |
| [GitHub Setup](docs/devops/GITHUB_SETUP.md) | Repository configuration |
| [Troubleshooting](docs/devops/TROUBLESHOOTING.md) | Common issues |

## GitHub Secrets Required

| Secret | Description |
|--------|-------------|
| `SFDX_AUTH_URL_UAT` | UAT org auth URL |
| `SFDX_AUTH_URL_PROD` | Production org auth URL |

See [GitHub Setup](docs/devops/GITHUB_SETUP.md) for details.

## Commands Reference

```bash
# Deploy delta (only changes)
./scripts/deploy/deploy-delta.sh HEAD~1 my-org NoTestRun

# Validate before deploying
./scripts/deploy/validate.sh HEAD~1 my-org RunLocalTests

# Check code quality
./scripts/utils/code-quality.sh

# Backup an org
./scripts/utils/backup-org.sh my-org

# Quick deploy (after validation)
./scripts/utils/quick-deploy.sh VALIDATION_ID my-org

# Rollback
./scripts/utils/rollback.sh prod-20250101-120000 my-org
```

## Performance Gains

| Before | After |
|--------|-------|
| Full deployment: 15-30 min | Delta deployment: 2-5 min |
| Manual process | Automated CI/CD |
| Error-prone | Validated deployments |
| No rollback | Easy rollback |

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## License

MIT License - feel free to use this template for your projects.

---

**Questions?** Check the [documentation](docs/devops/README.md) or open an issue.
