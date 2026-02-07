@echo off
echo [1/4] Initializing Git...
git init

echo [2/4] Connecting to GitHub (Expiresense)...
git remote add origin https://github.com/alexaman000r/Expiresense.git

echo [3/4] Staging files...
git add .

echo [4/4] Committing changes...
git commit -m "Initialize Expiresense with AI Barcode/Expiry scanning and Ranchi NGO dashboard"

echo Ready to push! 
echo Please run: git push -u origin master
pause
