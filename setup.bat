# Create the .github/workflows directory structure
@echo off
REM Setup script for Recipe Box application

echo.
echo ====================================
echo Recipe Box - Initial Setup
echo ====================================
echo.

REM Check if Python is installed
python --version >nul 2>&1
if %errorlevel% neq 0 (
    echo ERROR: Python is not installed!
    echo Please install Python from https://www.python.org/downloads/
    exit /b 1
)

echo [1/4] Installing dependencies...
pip install -r requirements.txt
if %errorlevel% neq 0 (
    echo ERROR: Failed to install dependencies
    exit /b 1
)

echo.
echo [2/4] Checking Git configuration...
git --version >nul 2>&1
if %errorlevel% neq 0 (
    echo WARNING: Git is not installed!
    echo Install from: https://git-scm.com/download/win
    echo.
) else (
    git config --global --list | findstr user.name >nul
    if %errorlevel% neq 0 (
        echo Git is installed but not configured globally
        echo Run these commands to configure Git:
        echo   git config --global user.email "your-email@example.com"
        echo   git config --global user.name "Your Name"
        echo.
    ) else (
        echo Git is properly configured
    )
)

echo.
echo [3/4] Checking for secrets file...
if not exist ".streamlit\secrets.toml" (
    echo Creating secrets file from template...
    copy ".streamlit\secrets.toml.example" ".streamlit\secrets.toml" >nul
    echo WARNING: Please edit .streamlit/secrets.toml with your Supabase credentials
    echo Edit the file and add your SUPABASE_URL and SUPABASE_KEY
    echo.
) else (
    echo Secrets file already exists
)

echo.
echo [4/4] Verifying project structure...
echo Checking required files...
if not exist "app.py" (
    echo ERROR: app.py not found
    exit /b 1
)
if not exist "requirements.txt" (
    echo ERROR: requirements.txt not found
    exit /b 1
)
if not exist "schema.sql" (
    echo ERROR: schema.sql not found
    exit /b 1
)
if not exist "seed_recipes.sql" (
    echo ERROR: seed_recipes.sql not found
    exit /b 1
)

echo All required files found!

echo.
echo ====================================
echo Setup Complete!
echo ====================================
echo.
echo Next steps:
echo.
echo 1. Configure Supabase:
echo    - Go to https://supabase.com and create a free project
echo    - Copy Project URL and Anon Key from Settings ^> API
echo    - Edit .streamlit/secrets.toml and add your credentials
echo.
echo 2. Set up database:
echo    - In Supabase SQL Editor, run: schema.sql
echo    - Then run: seed_recipes.sql
echo.
echo 3. Run the app:
echo    streamlit run app.py
echo.
echo 4. Connect to GitHub (optional):
echo    - Create repository on GitHub
echo    - git remote add origin https://github.com/YOUR-USERNAME/recipe-box.git
echo    - git push -u origin main
echo    - See GITHUB_SETUP.md for detailed instructions
echo.
echo ====================================
