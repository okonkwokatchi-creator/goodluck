#!/bin/bash
# setup-env.sh - Generate environment variables for local development

set -e

echo "🚀 Business Suite Environment Setup"
echo "===================================="
echo ""
echo "This script will help you create a .env.local file for development."
echo ""

# Check if .env.local already exists
if [ -f .env.local ]; then
    echo "⚠️  .env.local already exists."
    read -p "Do you want to overwrite it? (y/n) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Aborting..."
        exit 1
    fi
fi

# Create .env.local
cat > .env.local << 'EOF'
# Database Configuration (update if needed)
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/business_suite

# Server Configuration
NODE_ENV=development
PORT=3000

# Session Configuration
SESSION_SECRET=dev-secret-change-in-production-$(date +%s)

# Application URLs
APP_URL=http://localhost:3000

# Authentication (optional for development - add after creating OAuth apps)
# GOOGLE_CLIENT_ID=
# GOOGLE_CLIENT_SECRET=
# GITHUB_CLIENT_ID=
# GITHUB_CLIENT_SECRET=
EOF

echo "✅ Created .env.local"
echo ""
echo "📝 Next steps:"
echo "1. Update DATABASE_URL if your PostgreSQL is not on localhost"
echo "2. Optional: Add OAuth credentials for Google/GitHub login"
echo "3. Run: npm run dev"
echo ""
echo "⚠️  Remember:"
echo "   - .env.local is in .gitignore - it won't be committed"
echo "   - Never share your .env.local file"
echo "   - For production, use GitHub Secrets or Railway environment"
