# GitHub Integration Guide

## Prerequisites
1. Create a GitHub account at https://github.com
2. Install Git from https://git-scm.com/download/win

## Setup Steps

### 1. Create a GitHub Repository

1. Go to https://github.com/new
2. Enter repository name: `recipe-box`
3. Choose "Private" or "Public" based on preference
4. Check "Add a README file"
5. Click "Create repository"

### 2. Add Remote to Local Repository

After creating the GitHub repo, copy the HTTPS URL and run:

```bash
git remote add origin https://github.com/YOUR-USERNAME/recipe-box.git
git branch -M main
git push -u origin main
```

Replace `YOUR-USERNAME` with your GitHub username.

### 3. Push Your Code

```bash
# Stage all files
git add .

# Create initial commit
git commit -m "Initial commit: Recipe Box Streamlit app"

# Push to GitHub
git push origin main
```

### 4. Configure Git (First Time Only)

```bash
git config --global user.email "your.email@example.com"
git config --global user.name "Your Name"
```

## Important Files

- `.gitignore` - Prevents secrets from being committed
- `.streamlit/secrets.toml` - Your local secrets (never committed)
- `requirements.txt` - Python dependencies
- `app.py` - Main Streamlit application
- `schema.sql` - Database schema for Supabase
- `seed_recipes.sql` - Sample data

## Supabase Configuration

1. Go to https://supabase.com and create a free project
2. Get your Project URL and anon public key from Settings > API
3. Create `.streamlit/secrets.toml`:

```toml
SUPABASE_URL = "https://YOUR-PROJECT-REF.supabase.co"
SUPABASE_KEY = "YOUR-ANON-PUBLIC-KEY"
```

4. Run the SQL files in Supabase:
   - First: `schema.sql` (creates tables and RLS)
   - Then: `seed_recipes.sql` (adds sample recipes)

## Running Locally

```bash
streamlit run app.py
```

The app will be available at http://localhost:8501

## Deployment

### Streamlit Community Cloud

1. Push code to GitHub
2. Go to https://share.streamlit.io
3. Click "New app"
4. Select your repository and branch
5. Enter `app.py` as the main file path
6. Add secrets in Settings > Secrets:

```toml
SUPABASE_URL = "your-project-url"
SUPABASE_KEY = "your-anon-key"
```

7. Click "Deploy"

## Troubleshooting

### Git not recognized
- Install Git from https://git-scm.com/download/win
- Restart your terminal/PowerShell

### Secrets not working
- Check that `.streamlit/secrets.toml` exists and is in `.gitignore`
- Never commit secrets to GitHub

### Streamlit app not starting
- Run: `pip install -r requirements.txt`
- Check that all dependencies are installed
- Verify SUPABASE_URL and SUPABASE_KEY are set

## API Keys Location

- **SUPABASE_URL**: Supabase Dashboard > Settings > API > Project URL
- **SUPABASE_KEY**: Supabase Dashboard > Settings > API > Anon Public Key (the long one starting with `eyJ...`)

Never use the `service_role` key - the anon key is safe because RLS enforces permissions.
