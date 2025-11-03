<#
PowerShell helper to create a GitHub repo and push this workspace, then wait for GitHub Pages to deploy.

Usage:
  .\publish_to_github.ps1 -RepoName "keypad-encoder-debouncer" -Visibility public -Branch main

Requirements:
 - git installed and in PATH
 - (Optional but recommended) GitHub CLI `gh` (for zero-interaction repo creation)
 - You must authenticate `gh` (run `gh auth login`) if using gh.

This script will:
 1. Initialize git if needed
 2. Commit all files
 3. Create a GitHub repo (via gh if available) or ask for remote URL
 4. Push to `main`
 5. Poll the expected GitHub Pages URL until it responds or timeout
#>
param(
  [Parameter(Mandatory=$true)][string]$RepoName,
  [ValidateSet('public','private')][string]$Visibility = 'public',
  [string]$Branch = 'main',
  [int]$TimeoutSeconds = 300
)

function Exec($cmd){
  Write-Host "> $cmd" -ForegroundColor Yellow
  & powershell -Command $cmd
}

# Ensure git exists
if (-not (Get-Command git -ErrorAction SilentlyContinue)){
  Write-Error "git is not installed or not in PATH. Install git before running this script."; exit 1
}

# Initialize repo if .git missing
if (-not (Test-Path .git)){
  git init
}

# Add and commit
git add -A
$alreadyCommit = $false
try { git commit -m "Deploy site" } catch { $alreadyCommit = $true }
if ($alreadyCommit) { Write-Host "Nothing to commit or commit failed (already up-to-date). Continuing." }

$useGH = $false
if (Get-Command gh -ErrorAction SilentlyContinue) { $useGH = $true }

if ($useGH) {
  Write-Host "GitHub CLI found. Creating repo via gh..."
  # Attempt to create remote and push in one command
  try {
    gh repo create $RepoName --$Visibility --source=. --remote=origin --push --confirm
  } catch {
    Write-Warning "gh repo create failed or repo may already exist. Falling back to manual remote setup."
    $useGH = $false
  }
}

if (-not $useGH) {
  # Ask for remote URL or construct one
  $username = Read-Host "Enter your GitHub username (for https remote)"
  if (-not $username) { Write-Error "Username required."; exit 1 }
  $remoteUrl = "https://github.com/$username/$RepoName.git"
  git remote remove origin 2>$null
  git remote add origin $remoteUrl
  git branch -M $Branch
  git push -u origin $Branch
}

# Expected Pages URL
$pagesUrl = "https://$($RepoName -replace '\\s','')" # placeholder
# If user used gh and we can query API, try to figure URL
# Simplify: pages at https://<username>.github.io/<repo>/keypad_encoder_debouncer.html
if ($useGH) {
  $user = gh api user --jq .login 2>$null
  if ($user) {
    $pagesUrl = "https://$user.github.io/$RepoName/keypad_encoder_debouncer.html"
  } else {
    $pagesUrl = "https://<your-username>.github.io/$RepoName/keypad_encoder_debouncer.html"
  }
} else {
  $user = Read-Host "Enter your GitHub username again to build Pages URL"
  $pagesUrl = "https://$user.github.io/$RepoName/keypad_encoder_debouncer.html"
}

Write-Host "Waiting for Pages to become available at: $pagesUrl"

$deadline = (Get-Date).AddSeconds($TimeoutSeconds)
while ((Get-Date) -lt $deadline) {
  try {
    $resp = Invoke-WebRequest -Uri $pagesUrl -UseBasicParsing -Method Head -TimeoutSec 10 -ErrorAction Stop
    if ($resp.StatusCode -eq 200) {
      Write-Host "Pages site is live: $pagesUrl" -ForegroundColor Green
      exit 0
    }
  } catch {
    Write-Host -NoNewline "."
  }
  Start-Sleep -Seconds 5
}
Write-Warning "Timeout reached and Pages site did not respond. Check Actions logs on GitHub or visit the repo settings.";
exit 1
