# 🚀 Deployment Guide

## Overview
This guide covers deploying your Business Suite app to multiple hosting platforms. The code is now **Replit-independent** and ready for any host.

---

## 📋 Pre-Deployment Checklist

- [ ] Set up a PostgreSQL database
- [ ] Choose authentication method (Google OAuth recommended)
- [ ] Generate SESSION_SECRET
- [ ] Test locally with production build: `npm run build && npm run start`
- [ ] Set up custom domain (optional but recommended)

---

## 🚢 Recommended: Railway.app (Best for Your Stack)

**Why Railway?** - Cheapest ($5/month), easiest setup, best for full-stack apps

### Steps:

1. **Create Railway Account**
   - Go to [railway.app](https://railway.app)
   - Sign in with GitHub
   - Create new project

2. **Add PostgreSQL Database**
   - In Railway dashboard: `+ New` → `Database` → `PostgreSQL`
   - Copy the `DATABASE_URL` (automatically added to env)

3. **Connect Your Repository**
   - Click `+ New` → `Service` → Connect your GitHub repository
   - Railway auto-detects the `railway.toml`

4. **Set Environment Variables**
   - In Railway dashboard, go to project settings
   - Add variables from `.env.example`:
     ```
     NODE_ENV=production
     PORT=3000
     SESSION_SECRET=generate-random-string-32-chars-min
     GOOGLE_CLIENT_ID=your-id
     GOOGLE_CLIENT_SECRET=your-secret
     APP_URL=https://your-railway-domain.up.railway.app
     ```

5. **Deploy**
   - Push to GitHub - Railway auto-deploys
   - Check deployment status in Railway dashboard

6. **Assign Custom Domain (Optional)**
   - In Railway: Settings → Domains → Add custom domain
   - Point your DNS to Railway's nameservers

**Estimated Cost:** $5-15/month

---

## 🎨 Alternative: Render.com (Good Free Option)

**Why Render?** - Free tier available, GitHub auto-deploy, PostgreSQL included

### Steps:

1. **Create Render Account**
   - Go to [render.com](https://render.com)
   - Sign in with GitHub

2. **Create PostgreSQL Database**
   - Dashboard: `New+` → `PostgreSQL`
   - Copy the internal connection string as `DATABASE_URL`

3. **Deploy Web Service**
   - Dashboard: `New+` → `Web Service`
   - Connect your GitHub repository
   - Configure:
     ```
     Build Command: npm run build
     Start Command: npm run start
     ```
   - Add environment variables from `.env.example`
   - Select **Free** plan (with limitations)

4. **Add Database Connection**
   - Link the PostgreSQL instance to your web service

**Estimated Cost:** Free tier (with 15-min sleep) or $7+/month for paid

---

## 🪶 Advanced: Fly.io (Docker-Based, Global)

**Why Fly.io?** - Docker support, global deployment, free tier with credits

### Steps:

1. **Install Fly CLI**
   ```bash
   curl -L https://fly.io/install.sh | sh
   ```

2. **Create Fly App**
   ```bash
   flyctl auth login
   flyctl launch
   # Follow prompts, include PostgreSQL
   ```

3. **Set Environment Variables**
   ```bash
   flyctl secrets set NODE_ENV=production SESSION_SECRET=xxx ...
   ```

4. **Deploy**
   ```bash
   flyctl deploy
   ```

**Estimated Cost:** Free tier (with limitations) + $1.94/month per GB RAM

---

## 🐳 Docker Deployment (Any Host)

The included `Dockerfile` builds a production-ready Docker image.

```bash
# Build image
docker build -t business-suite .

# Run locally
docker run -p 3000:3000 \
  -e DATABASE_URL="postgresql://..." \
  -e NODE_ENV=production \
  -e SESSION_SECRET=your-secret \
  business-suite
```

Use this for:
- AWS ECS/Fargate
- Google Cloud Run
- Azure Container Instances
- DigitalOcean App Platform
- Any Docker-based host

---

## 🔐 Post-Deployment: Set Up Authentication

### Option 1: Google OAuth (Recommended)
1. Create OAuth credentials at [Google Cloud Console](https://console.cloud.google.com)
2. Add authorized redirect URIs:
   ```
   https://yourdomain.com/auth/callback
   https://yourdomain.com/api/auth/callback
   ```
3. Set `GOOGLE_CLIENT_ID` and `GOOGLE_CLIENT_SECRET` in environment

### Option 2: GitHub OAuth
Similar steps at [GitHub Settings](https://github.com/settings/developers)

### Option 3: Magic Link (Email)
Requires SMTP setup. See `AUTH_MIGRATION.md` for implementation.

---

## 🔧 Environment Variables Reference

| Variable | Required | Example | Notes |
|----------|----------|---------|-------|
| `DATABASE_URL` | ✅ | `postgresql://user:pass@host/db` | Connection string for PostgreSQL |
| `NODE_ENV` | ✅ | `production` | Set to production in deployment |
| `PORT` | ✅ | `3000` | Server port (must be 3000 for Railway) |
| `SESSION_SECRET` | ✅ | 32+ random chars | Session encryption key |
| `GOOGLE_CLIENT_ID` | ❌ | `xxx.apps.googleusercontent.com` | For Google OAuth |
| `GOOGLE_CLIENT_SECRET` | ❌ | `xxx` | For Google OAuth |
| `APP_URL` | ❌ | `https://app.example.com` | Your app's public URL |

---

## ✅ Verification After Deployment

1. **Test the app**: Visit your deployed URL
2. **Check logs**: 
   - Railway: Dashboard → Logs
   - Render: Logs section
   - Fly: `flyctl logs`
3. **Database connection**: Try creating/viewing data
4. **Authentication**: Test login flow
5. **Health check**: Visit `/api/health` (if endpoint exists)

---

## 🆘 Troubleshooting

### Port binding error
- Ensure `PORT` env variable is set
- Don't hardcode ports in code

### Database connection fails
- Verify `DATABASE_URL` is set correctly
- Check if database is running
- Test connection: `psql $DATABASE_URL`

### Build fails
- Ensure all dependencies in `package.json`
- Check Node version compatibility (Node 20+)
- Run `npm run build` locally first

### App crashes after deploy
- Check logs: `flyctl logs` / Railway dashbord
- Verify all required env variables are set
- Ensure database migrations ran: `npm run db:push`

---

## 📚 Resources

- [Railway Documentation](https://docs.railway.app)
- [Render Documentation](https://render.com/docs)
- [Fly.io Documentation](https://fly.io/docs)
- [Express.js Deployment](https://expressjs.com/en/advanced/best-practice-deployment.html)
- [PostgreSQL Connection Strings](https://www.postgresql.org/docs/current/libpq-connect.html)

---

## 🎯 Next Steps

1. Choose your host (Railway recommended)
2. Follow the platform-specific setup above
3. Read `AUTH_MIGRATION.md` for authentication setup
4. Deploy and test
5. Set up monitoring/backups (optional)
