# setup-env.ps1 - Generate environment variables for local development (Windows)

$envFile = ".env.local"

Write-Host "🚀 Business Suite Environment Setup" -ForegroundColor Green
Write-Host "====================================" -ForegroundColor Green
Write-Host ""
Write-Host "This script will help you create a $envFile file for development."
Write-Host ""

# Check if .env.local already exists
if (Test-Path $envFile) {
    Write-Host "⚠️  $envFile already exists." -ForegroundColor Yellow
    $response = Read-Host "Do you want to overwrite it? (y/n)"
    if ($response -ne "y" -and $response -ne "Y") {
        Write-Host "Aborting..."
        exit 1
    }
}

# Generate timestamp for SESSION_SECRET
$timestamp = Get-Date -UFormat %s

# Create .env.local content
$envContent = @"
# Database Configuration (update if needed)
DATABASE_URL=postgresql://postgres:postgres@localhost:5432/business_suite

# Server Configuration
NODE_ENV=development
PORT=3000

# Session Configuration
SESSION_SECRET=dev-secret-change-in-production-$timestamp

# Application URLs
APP_URL=http://localhost:3000

# Authentication (optional for development - add after creating OAuth apps)
# GOOGLE_CLIENT_ID=
# GOOGLE_CLIENT_SECRET=
# GITHUB_CLIENT_ID=
# GITHUB_CLIENT_SECRET=
"@

# Write to file
$envContent | Out-File -FilePath $envFile -Encoding UTF8

Write-Host "✅ Created $envFile" -ForegroundColor Green
Write-Host ""
Write-Host "📝 Next steps:" -ForegroundColor Cyan
Write-Host "1. Update DATABASE_URL if your PostgreSQL is not on localhost"
Write-Host "2. Optional: Add OAuth credentials for Google/GitHub login"
Write-Host "3. Run: npm run dev"
Write-Host ""
Write-Host "⚠️  Remember:" -ForegroundColor Yellow
Write-Host "   - .env.local is in .gitignore - it won't be committed"
Write-Host "   - Never share your .env.local file"
Write-Host "   - For production, use GitHub Secrets or Railway environment"
