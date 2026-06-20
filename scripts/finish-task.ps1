param(
    [Parameter(Mandatory = $true)]
    [string]$TaskId,

    [Parameter(Mandatory = $true)]
    [string[]]$Files,

    [Parameter(Mandatory = $true)]
    [string]$Message,

    [switch]$NoPush,

    [switch]$DryRun
)

$ErrorActionPreference = "Stop"

function Require-GitRepo {
    git rev-parse --is-inside-work-tree *> $null
    if ($LASTEXITCODE -ne 0) {
        throw "This folder is not a Git repository. Run git init or clone a GitHub repo first."
    }
}

function Require-TaskBranch {
    $branch = git branch --show-current
    if ($branch -eq "main" -or $branch -eq "master") {
        throw "You are on '$branch'. Create a task branch before committing task work."
    }
    return $branch
}

Require-GitRepo
$branch = Require-TaskBranch

Write-Host "Current branch: $branch" -ForegroundColor Cyan
Write-Host ""
Write-Host "Changed files:"
git status --short
Write-Host ""
Write-Host "Diff summary:"
git diff --stat
Write-Host ""

if ($Files.Count -eq 0) {
    throw "Pass explicit files with -Files. This script intentionally does not run git add ."
}

foreach ($file in $Files) {
    if (-not (Test-Path $file)) {
        throw "File does not exist: $file"
    }
}

Write-Host "Files selected for commit:"
$Files | ForEach-Object { Write-Host "  $_" }
Write-Host ""

if ($DryRun) {
    Write-Host "Dry run only. No files were staged, committed, or pushed." -ForegroundColor Yellow
    exit 0
}

git add -- $Files

Write-Host ""
Write-Host "Staged files:"
git diff --cached --stat
Write-Host ""

git commit -m $Message

if (-not $NoPush) {
    git push -u origin $branch
}

Write-Host ""
Write-Host "Committed task $TaskId on $branch." -ForegroundColor Green
if ($NoPush) {
    Write-Host "Push skipped. Run this when ready:"
    Write-Host "  git push -u origin $branch"
}
else {
    Write-Host "Create a PR on GitHub, or run:"
    Write-Host "  gh pr create --base main --fill"
}

