param(
    [Parameter(Mandatory = $true)]
    [string]$TaskId,

    [Parameter(Mandatory = $true)]
    [string]$Name,

    [string]$BaseBranch = "main",

    [switch]$NoPull
)

$ErrorActionPreference = "Stop"

function Require-GitRepo {
    git rev-parse --is-inside-work-tree *> $null
    if ($LASTEXITCODE -ne 0) {
        throw "This folder is not a Git repository. Run git init or clone a GitHub repo first."
    }
}

function Require-CleanTree {
    $status = git status --porcelain
    if ($status) {
        Write-Host "Working tree has uncommitted changes:" -ForegroundColor Yellow
        git status --short
        throw "Commit, stash, or discard unrelated changes before starting a new task branch."
    }
}

function Convert-ToSlug([string]$Text) {
    $slug = $Text.ToLowerInvariant()
    $slug = $slug -replace '[^a-z0-9\-_]+', '-'
    $slug = $slug.Trim('-')
    if (-not $slug) {
        $slug = "task"
    }
    return $slug
}

Require-GitRepo
Require-CleanTree

$slug = Convert-ToSlug $Name
$branch = "task/$TaskId-$slug"
$date = Get-Date -Format "yyyyMMdd"
$handoffDir = Join-Path "docs" "handoff"
$handoffFile = Join-Path $handoffDir "$date-$TaskId-$slug.md"

git checkout $BaseBranch
if (-not $NoPull) {
    git pull --ff-only origin $BaseBranch
}

git checkout -b $branch

if (-not (Test-Path $handoffDir)) {
    New-Item -ItemType Directory -Path $handoffDir | Out-Null
}

if (-not (Test-Path $handoffFile)) {
    $templatePath = Join-Path $handoffDir "HANDOFF_TEMPLATE.md"
    if (Test-Path $templatePath) {
        $content = Get-Content $templatePath -Raw -Encoding UTF8
        $content = $content.Replace("<task-id>", $TaskId).Replace("<short-name>", $Name)
    }
    else {
        $content = "# Handoff: $TaskId $Name`n"
    }
    Set-Content -Path $handoffFile -Value $content -Encoding UTF8
}

Write-Host ""
Write-Host "Created branch: $branch" -ForegroundColor Green
Write-Host "Created handoff: $handoffFile" -ForegroundColor Green
Write-Host ""
Write-Host "Next:"
Write-Host "  1. Make the code changes."
Write-Host "  2. Update $handoffFile."
Write-Host "  3. Run git status and git diff before committing."
