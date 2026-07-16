# Recipe Box - Quick Start Script for PowerShell

Write-Host "====================================" -ForegroundColor Cyan
Write-Host "Recipe Box - Initial Setup" -ForegroundColor Cyan
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""

# Check Python
Write-Host "[1/5] Checking Python..." -ForegroundColor Yellow
try {
    $pythonVersion = python --version 2>&1
    Write-Host "✓ Python found: $pythonVersion" -ForegroundColor Green
} catch {
    Write-Host "✗ Python not found! Install from https://www.python.org/downloads/" -ForegroundColor Red
    exit 1
}

# Install dependencies
Write-Host ""
Write-Host "[2/5] Installing dependencies..." -ForegroundColor Yellow
pip install -r requirements.txt
if ($LASTEXITCODE -ne 0) {
    Write-Host "✗ Failed to install dependencies" -ForegroundColor Red
    exit 1
}
Write-Host "✓ Dependencies installed" -ForegroundColor Green

# Check Git
Write-Host ""
Write-Host "[3/5] Checking Git..." -ForegroundColor Yellow
try {
    $gitVersion = git --version 2>&1
    Write-Host "✓ Git found: $gitVersion" -ForegroundColor Green
    
    # Check Git config
    $gitUser = git config --global user.name 2>&1
    if (-not $gitUser) {
        Write-Host "⚠ Git not configured globally. Run:" -ForegroundColor Yellow
        Write-Host '  git config --global user.name "Your Name"' -ForegroundColor Yellow
        Write-Host '  git config --global user.email "your@email.com"' -ForegroundColor Yellow
    } else {
        Write-Host "✓ Git user configured: $gitUser" -ForegroundColor Green
    }
} catch {
    Write-Host "⚠ Git not found. Install from https://git-scm.com/download/win" -ForegroundColor Yellow
}

# Check secrets file
Write-Host ""
Write-Host "[4/5] Checking secrets file..." -ForegroundColor Yellow
if (-not (Test-Path ".streamlit/secrets.toml")) {
    Write-Host "Creating secrets file from template..." -ForegroundColor Yellow
    Copy-Item ".streamlit/secrets.toml.example" ".streamlit/secrets.toml"
    Write-Host "⚠ Please edit .streamlit/secrets.toml with your Supabase credentials" -ForegroundColor Yellow
} else {
    Write-Host "✓ Secrets file exists" -ForegroundColor Green
}

# Verify project structure
Write-Host ""
Write-Host "[5/5] Verifying project structure..." -ForegroundColor Yellow
$requiredFiles = @("app.py", "requirements.txt", "schema.sql", "seed_recipes.sql")
$allFound = $true
foreach ($file in $requiredFiles) {
    if (Test-Path $file) {
        Write-Host "✓ $file found" -ForegroundColor Green
    } else {
        Write-Host "✗ $file NOT found" -ForegroundColor Red
        $allFound = $false
    }
}

if (-not $allFound) {
    exit 1
}

Write-Host ""
Write-Host "====================================" -ForegroundColor Cyan
Write-Host "Setup Complete!" -ForegroundColor Green
Write-Host "====================================" -ForegroundColor Cyan
Write-Host ""
Write-Host "Next steps:" -ForegroundColor Yellow
Write-Host ""
Write-Host "1. Configure Supabase:" -ForegroundColor White
Write-Host "   - Go to https://supabase.com and create a free project" -ForegroundColor Gray
Write-Host "   - Copy Project URL and Anon Key from Settings > API" -ForegroundColor Gray
Write-Host "   - Edit .streamlit/secrets.toml with your credentials" -ForegroundColor Gray
Write-Host ""
Write-Host "2. Set up database:" -ForegroundColor White
Write-Host "   - In Supabase SQL Editor, run: schema.sql" -ForegroundColor Gray
Write-Host "   - Then run: seed_recipes.sql" -ForegroundColor Gray
Write-Host ""
Write-Host "3. Run the app:" -ForegroundColor White
Write-Host "   streamlit run app.py" -ForegroundColor Gray
Write-Host ""
Write-Host "4. Connect to GitHub:" -ForegroundColor White
Write-Host "   - Read GITHUB_SETUP.md for detailed instructions" -ForegroundColor Gray
Write-Host ""
Write-Host "====================================" -ForegroundColor Cyan
