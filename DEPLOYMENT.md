# Recipe Box - GitHub & Deployment Guide

Complete guide for pushing your Recipe Box app to GitHub and deploying it.

## Table of Contents

1. [GitHub Setup](#github-setup)
2. [Deploying to Streamlit Community Cloud](#deploying-to-streamlit-community-cloud)
3. [Troubleshooting](#troubleshooting)

---

## GitHub Setup

### Prerequisites

- GitHub account (create at https://github.com)
- Git installed on your computer
- Local repository with your Recipe Box files

### Step 1: Install Git

If you don't have Git installed:

1. Go to https://git-scm.com/download/win
2. Download and run the installer
3. Accept the default options
4. Restart your terminal/PowerShell

### Step 2: Configure Git

Run these commands in PowerShell once (only needed first time):

```powershell
git config --global user.name "Your Full Name"
git config --global user.email "your.email@github.com"
```

Example:
```powershell
git config --global user.name "John Doe"
git config --global user.email "john@example.com"
```

### Step 3: Create a GitHub Repository

1. Go to https://github.com/new
2. Enter repository name: `recipe-box`
3. Choose visibility (Public or Private)
4. Click "Create repository"
5. **IMPORTANT**: Don't check "Initialize with README" (we already have one)

### Step 4: Add GitHub as Remote

Copy your repository URL from GitHub (HTTPS, not SSH).

In PowerShell, navigate to your recipe folder:

```powershell
cd "C:\Users\Adelle\OneDrive\Desktop\recipe"
```

Add the remote:

```powershell
git remote add origin https://github.com/YOUR-USERNAME/recipe-box.git
```

Replace `YOUR-USERNAME` with your GitHub username.

### Step 5: Verify Remote

Check that the remote was added:

```powershell
git remote -v
```

You should see:
```
origin  https://github.com/YOUR-USERNAME/recipe-box.git (fetch)
origin  https://github.com/YOUR-USERNAME/recipe-box.git (push)
```

### Step 6: Push Your Code

First, check what's changed:

```powershell
git status
```

Stage all files:

```powershell
git add .
```

Create a commit:

```powershell
git commit -m "Initial commit: Recipe Box Streamlit application"
```

Push to GitHub:

```powershell
git push -u origin main
```

**Note:** The first push uses `-u origin main` to set the upstream. After that, just use `git push`.

### Verify on GitHub

1. Go to https://github.com/YOUR-USERNAME/recipe-box
2. You should see all your files

---

## Deploying to Streamlit Community Cloud

### Step 1: Prepare Your Repository

Make sure these files are in your GitHub repo:
- ✓ `app.py` - Main application
- ✓ `requirements.txt` - Python dependencies
- ✓ `schema.sql` - Database schema
- ✓ `seed_recipes.sql` - Sample data
- ✓ `README.md` - Documentation
- ✓ `.gitignore` - Prevents secrets from being committed
- ✗ `.streamlit/secrets.toml` - Never committed (only on production)

### Step 2: Set Up Supabase Database

1. Go to https://supabase.com
2. Create a new project (free tier available)
3. Wait for your project to initialize
4. Go to SQL Editor > New query
5. Copy and paste `schema.sql` from your repo and run it
6. Create another query with `seed_recipes.sql` and run it
7. Go to Settings > API and copy:
   - Project URL
   - Anon public key

### Step 3: Deploy on Streamlit Community Cloud

1. Go to https://share.streamlit.io
2. Click "New app"
3. Connect your GitHub account if not already connected
4. Select your repository: `YOUR-USERNAME/recipe-box`
5. Select branch: `main`
6. Select file path: `app.py`
7. Click "Deploy"

### Step 4: Add Secrets to Streamlit Cloud

After deployment starts:

1. Wait for the app to load
2. Click the menu (hamburger icon ☰) on the right
3. Click "Settings"
4. Find "Secrets" section
5. Click on the file icon to edit
6. Paste your secrets:

```toml
SUPABASE_URL = "https://YOUR-PROJECT-REF.supabase.co"
SUPABASE_KEY = "your-anon-public-key"
```

Get these values from Supabase > Settings > API

7. Click "Save"

The app will redeploy automatically with your secrets.

### Step 5: Access Your App

Your app is now live at:
```
https://YOUR-USERNAME-recipe-box.streamlit.app
```

---

## Continuous Deployment

After this first deploy, any push to the `main` branch will automatically redeploy your app.

```powershell
# Make changes locally
# ...

# Commit and push
git add .
git commit -m "Your change description"
git push
```

Wait a minute, and your changes will be live!

---

## Troubleshooting

### "Git is not recognized"

Git is not installed or not in your PATH.

**Solution:**
1. Install Git: https://git-scm.com/download/win
2. Restart PowerShell/terminal
3. Try again

### "fatal: not a git repository"

You're not in the correct directory.

**Solution:**
```powershell
cd "C:\Users\Adelle\OneDrive\Desktop\recipe"
git status
```

### "Permission denied" or "Authentication failed"

Git authentication issue.

**Solution:**
1. Check you're using HTTPS, not SSH:
   ```powershell
   git remote -v
   ```
   Should show `https://` not `git@`

2. On first push, Windows may prompt for GitHub credentials
3. Or create a Personal Access Token:
   - Go to GitHub > Settings > Developer settings > Personal access tokens
   - Click "Generate new token"
   - Select `repo` scope
   - Copy the token
   - Paste it when Git asks for password

### "Secrets not loading in Streamlit"

Make sure `.streamlit/secrets.toml` is:
1. NOT committed to GitHub (check `.gitignore`)
2. Added in Streamlit Cloud Settings > Secrets
3. Using exact key names: `SUPABASE_URL` and `SUPABASE_KEY`

### "Streamlit app won't start"

Check Streamlit Cloud app logs:
1. Go to your app at `https://YOUR-USERNAME-recipe-box.streamlit.app`
2. Click menu ☰ > Manage app
3. View "Logs"
4. Look for error messages

Common issues:
- Missing dependencies in `requirements.txt`
- Secrets not set
- Database not initialized with SQL files

---

## Useful Git Commands

```powershell
# Check status
git status

# View commit history
git log --oneline

# View changes before committing
git diff

# Undo last commit (keeps changes)
git reset --soft HEAD^

# Discard all local changes
git reset --hard HEAD

# Delete a file from git (but keep locally)
git rm --cached filename.txt

# Update from GitHub (if others pushed)
git pull origin main
```

---

## Getting Help

- Streamlit Docs: https://docs.streamlit.io
- Supabase Docs: https://supabase.com/docs
- Git Docs: https://git-scm.com/doc
- GitHub Help: https://docs.github.com

---

## Security Notes

### What's Safe to Commit

✓ `app.py` - Your application code
✓ `requirements.txt` - Package versions
✓ `schema.sql` - Database structure
✓ `seed_recipes.sql` - Sample data
✓ `README.md` - Documentation
✓ `.gitignore` - File exclusion rules

### What's NOT Safe to Commit

✗ `.streamlit/secrets.toml` - Contains API keys
✗ `.env` - Local environment variables
✗ API keys, passwords, tokens
✗ Database credentials

The `.gitignore` file in this repo prevents these from being accidentally committed.

---

Happy coding! 🍲
