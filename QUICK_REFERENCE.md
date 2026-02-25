# 🚀 Quick Reference: Deployment Commands

## Local Development

```bash
# Setup environment
npm install
npm run check                    # TypeScript check

# Development server
npm run dev                      # Start dev server on http://localhost:3000

# Building
npm run build                    # Build client and server
npm run start                    # Run production build locally

# Database
npm run db:push                  # Push schema changes to database
```

## Pre-Deployment (Local Testing)

```bash
# Test production build locally
npm run build
npm run start
# Visit http://localhost:3000

# Verify TypeScript has no errors
npm run check

# Check Docker build
docker build -t business-suite .
docker run -p 3000:3000 -e DATABASE_URL="..." business-suite
```

## Environment Setup

### Windows (PowerShell)
```powershell
# Auto-generate .env.local
.\setup-env.ps1

# Manually set environment variables
$env:NODE_ENV = "development"
$env:DATABASE_URL = "postgresql://..."
$env:PORT = "3000"
$env:SESSION_SECRET = "dev-secret"
```

### Linux/Mac (Bash)
```bash
# Auto-generate .env.local
bash setup-env.sh

# Or manually
export NODE_ENV=development
export DATABASE_URL="postgresql://..."
export PORT=3000
export SESSION_SECRET="dev-secret"
```

## Railway.app Deployment

```bash
# 1. Install Railway CLI
npm install -g @railway/cli

# 2. Login to Railway
railway login

# 3. Create and link project
railway init

# 4. Set environment variables
railway variables set DATABASE_URL="postgresql://..."
railway variables set SESSION_SECRET="your-secret"
railway variables set NODE_ENV=production

# 5. Deploy
railway up

# 6. View logs
railway logs

# 7. Get deployment URL
railway open
```

## Render.com Deployment

```bash
# 1. Push to GitHub (connect in Render dashboard)
git push origin main

# 2. In Render dashboard:
#    - New Web Service → Connect GitHub repo
#    - Select repository
#    - Build: npm run build
#    - Start: npm run start
#    - Set environment variables
#    - Deploy

# 3. View logs in Render dashboard
```

## Fly.io Deployment

```bash
# 1. Install Fly CLI
curl -L https://fly.io/install.sh | sh

# 2. Authenticate
flyctl auth login

# 3. Create app
flyctl launch

# 4. Set secrets (environment variables)
flyctl secrets set NODE_ENV=production
flyctl secrets set SESSION_SECRET="your-secret"
flyctl secrets set DATABASE_URL="postgresql://..."

# 5. Deploy
flyctl deploy

# 6. View logs
flyctl logs

# 7. Check status
flyctl status
```

## Docker Deployment (General)

```bash
# Build image
docker build -t business-suite:latest .

# Tag for registry (e.g., Docker Hub)
docker tag business-suite:latest your-username/business-suite:latest

# Push to registry
docker push your-username/business-suite:latest

# Run locally
docker run -d \
  -p 3000:3000 \
  -e DATABASE_URL="postgresql://..." \
  -e SESSION_SECRET="your-secret" \
  -e NODE_ENV=production \
  your-username/business-suite:latest

# View logs
docker logs <container-id>

# Stop container
docker stop <container-id>
```

## Git & GitHub

```bash
# Commit changes
git add .
git commit -m "Prepare for multi-host deployment"

# Push to GitHub (triggers auto-deploy on Railway/Render)
git push origin main

# View deployment status
# - Railway: Dashboard → Deployments
# - Render: Dashboard → Events
# - Fly.io: flyctl status
```

## Database Commands

```bash
# Test connection
psql $DATABASE_URL -c "SELECT 1"

# Backup database
pg_dump $DATABASE_URL > backup.sql

# Restore database
psql $NEW_DATABASE_URL < backup.sql

# List tables
psql $DATABASE_URL -c "\dt"

# View specific table
psql $DATABASE_URL -c "SELECT * FROM users LIMIT 10;"
```

## Environment Variables Quick Reference

```bash
# Required
NODE_ENV=production              # Set to "production" on deploy
PORT=3000                        # Don't change on Railway/Render
DATABASE_URL=postgresql://...    # From your database provider
SESSION_SECRET=long-random-key   # Generate with: openssl rand -base64 32

# Optional (for authentication)
GOOGLE_CLIENT_ID=xxx
GOOGLE_CLIENT_SECRET=xxx
APP_URL=https://yourdomain.com
```

## Monitoring & Logs

### Railway
```bash
# View logs in dashboard
# https://railway.app/project/[project-id]

# Real-time logs
railway logs -f
```

### Render
```bash
# View logs in dashboard
# https://dashboard.render.com/

# Tail logs
# Available in Logs section
```

### Fly.io
```bash
# Real-time logs
flyctl logs -f

# Detailed logs
flyctl logs --lines 100

# Search logs
flyctl logs | grep "error"
```

## Troubleshooting Commands

```bash
# Check if port is available
lsof -i :3000              # Linux/Mac
netstat -ano | find 3000   # Windows

# Check Node version
node --version             # Should be 20+

# Check npm dependencies
npm list                   # List all packages
npm audit                  # Find vulnerabilities
npm update                 # Update to latest compatible versions

# Clean install
rm -rf node_modules package-lock.json
npm install

# Rebuild after changes
npm run build
npm run start

# TypeScript check
npm run check
```

## Performance Checks

```bash
# Build size
npm run build
du -sh dist/               # Check built size

# Lighthouse audit (local)
npm start
# Open in Chrome DevTools → Lighthouse

# Response time
curl -w "@curl-format.txt" -o /dev/null -s https://yourdomain.com

# Database performance
psql $DATABASE_URL -c "SELECT * FROM pg_stat_statements LIMIT 10;"
```

## Security Checks

```bash
# Scan for vulnerabilities
npm audit
npm audit fix              # Auto-fix if possible

# Check for exposed secrets
git log -p | grep -i "password\|secret\|key"

# Verify .env files not committed
git ls-files | grep "\.env"
```

## Rollback Commands

```bash
# Railway
railway rollback [deployment-id]

# Fly.io
flyctl deploy --image-label [version]

# Git (undo recent)
git revert HEAD
git push origin main
```

---

## 📚 File Locations

| Task | Location |
|------|----------|
| Deployment guides | [DEPLOYMENT.md](./DEPLOYMENT.md) |
| Auth setup | [AUTH_MIGRATION.md](./AUTH_MIGRATION.md) |
| Hosting comparison | [HOSTING_GUIDE.md](./HOSTING_GUIDE.md) |
| Migration details | [MIGRATION_SUMMARY.md](./MIGRATION_SUMMARY.md) |
| Docker config | [Dockerfile](./Dockerfile) |
| Railway config | [railway.toml](./railway.toml) |
| Render config | [render.yaml](./render.yaml) |

---

## 🆘 Common Issues

| Issue | Solution |
|-------|----------|
| Port already in use | Change PORT env var |
| Database connection fails | Verify DATABASE_URL |
| Build fails | Run `npm run build` locally first |
| Module not found | Run `npm install` |
| Environment vars not set | Add to platform dashboard or `.env` |
| Authentication fails | Check OAuth credentials |
| Timeout on deploy | Increase deploy timeout in platform settings |

---

**Stuck?** See full guides:
- Local issues → [DEPLOYMENT.md](./DEPLOYMENT.md#troubleshooting)
- Auth issues → [AUTH_MIGRATION.md](./AUTH_MIGRATION.md)
- General help → [HOSTING_GUIDE.md](./HOSTING_GUIDE.md#need-help)
