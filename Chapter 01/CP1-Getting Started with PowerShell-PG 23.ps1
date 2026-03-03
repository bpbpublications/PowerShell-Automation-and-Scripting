# Install Git using Winget
winget install --id Git.Git -e --source winget

# Add remote GitHub repository
git remote add origin https://github.com/your-githubusername/your-githubrepository-name.git

# Configure Git user information
git config --global user.email you@example.com
git config --global user.name "Your Name"

# Show configured remote repositories
git remote -v

# Stage all files for commit
git add .

# Stage a specific file only
# git add update.ps1

# Rename current branch to main
git branch -M main

# Push changes to GitHub and set upstream to main
git push -u origin main
