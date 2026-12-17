#!/usr/bin/env bash
# Puts the habit app online with GitHub Pages. Run from inside this folder in WSL.
set -e
command -v gh >/dev/null || { sudo apt update && sudo apt install -y gh git; }
gh auth status >/dev/null 2>&1 || gh auth login --web --git-protocol https
USER_NAME=$(gh api user -q .login)
if [ ! -d .git ]; then git init -q -b main; fi
git add -A && (git commit -qm "Update habit app" || true)
if ! gh repo view "$USER_NAME/habits" >/dev/null 2>&1; then
  gh repo create habits --public --source=. --push
  gh api -X POST "repos/$USER_NAME/habits/pages" -f "source[branch]=main" -f "source[path]=/" >/dev/null || true
else
  git remote get-url origin >/dev/null 2>&1 || git remote add origin "https://github.com/$USER_NAME/habits.git"
  git push -u origin main
fi
echo
echo "Done! In a minute or two your app is at: https://$USER_NAME.github.io/habits/"
