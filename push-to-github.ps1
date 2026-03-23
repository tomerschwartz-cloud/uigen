# Edit this line with your GitHub username:
$username = "YOUR_GITHUB_USERNAME"

$repoName = "uigen"
$remote = "https://github.com/$username/$repoName.git"

Set-Location $PSScriptRoot

git init
git add .
git commit -m "Initial commit"
git branch -M main
git remote add origin $remote
git push -u origin main

Write-Host "`nDone! Your code is now on GitHub." -ForegroundColor Green
