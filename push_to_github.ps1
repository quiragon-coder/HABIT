# ============================
#  push_to_github.ps1
#  - Init repo if needed
#  - Ensure remote 'origin'
#  - Create Flutter .gitignore (optional)
#  - Commit and push to main
# ============================

param(
  [string]$ProjectRoot = (Get-Location).Path,
  [string]$RemoteUrl   = "https://github.com/quiragon-coder/Habits-Timer-FullProject.git",
  [string]$Branch      = "main",
  [string]$CommitMessage,
  [switch]$ForcePush,
  [switch]$NoGitIgnore
)

function Ensure-Git {
  if (-not (Get-Command git -ErrorAction SilentlyContinue)) {
    Write-Error "Git not found in PATH."
    exit 1
  }
}

function Ensure-Dir([string]$path) {
  if (-not (Test-Path $path)) {
    Write-Error "Folder not found: $path"
    exit 1
  }
}

function Write-FlutterGitIgnore([string]$path) {
  $gitignore = Join-Path $path ".gitignore"
  if (Test-Path $gitignore) {
    Write-Host ".gitignore already exists."
    return
  }

  $lines = @(
    "# ---- Flutter / Dart ----",
    ".dart_tool/",
    ".packages",
    ".pub-cache/",
    ".pub/",
    "build/",
    "coverage/",
    ".melos_tool/",
    "",
    "# ---- IDEs ----",
    ".idea/",
    ".vscode/",
    "*.iml",
    "*.ipr",
    "*.iws",
    "",
    "# ---- OS ----",
    ".DS_Store",
    "Thumbs.db",
    "",
    "# ---- Android ----",
    "android/.gradle/",
    "android/local.properties",
    "android/**/GeneratedPluginRegistrant.java",
    "",
    "# ---- iOS ----",
    "ios/Pods/",
    "ios/.symlinks/",
    "ios/Flutter/.last_build_id",
    "ios/Flutter/Flutter.podspec",
    "ios/Flutter/Generated.xcconfig",
    "ios/Flutter/ephemeral/",
    "Runner.xcworkspace/",
    "",
    "# ---- Web / Others ----",
    "**/*.lock"
  )

  Set-Content -Path $gitignore -Value $lines -Encoding UTF8
  Write-Host "Created: $gitignore"
}

function Git-InitIfNeeded([string]$path, [string]$branch) {
  if (-not (Test-Path (Join-Path $path ".git"))) {
    Write-Host "Initializing Git repository..."
    git -C $path init | Out-Null
    # Create/checkout default branch
    git -C $path checkout -b $branch 2>$null | Out-Null
  } else {
    $current = (git -C $path rev-parse --abbrev-ref HEAD)
    if ($current -ne $branch) {
      $hasBranch = (& git -C $path branch --list $branch).Trim()
      if ([string]::IsNullOrWhiteSpace($hasBranch)) {
        git -C $path checkout -b $branch | Out-Null
      } else {
        git -C $path checkout $branch | Out-Null
      }
    }
  }
}

function Git-EnsureRemote([string]$path, [string]$remoteUrl) {
  $existing = ""
  try {
    $existing = git -C $path remote get-url origin 2>$null
  } catch {}
  if ([string]::IsNullOrWhiteSpace($existing)) {
    git -C $path remote add origin $remoteUrl
    Write-Host "Added remote 'origin' => $remoteUrl"
  } elseif ($existing -ne $remoteUrl) {
    git -C $path remote set-url origin $remoteUrl
    Write-Host "Updated remote 'origin' => $remoteUrl"
  } else {
    Write-Host "Remote 'origin' already set."
  }
}

function Git-CommitAll([string]$path, [string]$message) {
  git -C $path add -A

  $status = git -C $path status --porcelain
  if ([string]::IsNullOrWhiteSpace($status)) {
    Write-Host "Nothing to commit."
    return $false
  }

  if ([string]::IsNullOrWhiteSpace($message)) {
    $timestamp = (Get-Date).ToString("yyyy-MM-dd HH:mm:ss")
    $message = "chore: snapshot $timestamp"
  }
  git -C $path commit -m $message | Out-Null
  Write-Host "Commit: $message"
  return $true
}

function Git-Push([string]$path, [string]$branch, [switch]$force) {
  if ($force.IsPresent) {
    git -C $path push -u origin $branch --force-with-lease
  } else {
    git -C $path push -u origin $branch
  }
}

# --------- MAIN ---------
Ensure-Git
Ensure-Dir $ProjectRoot

Write-Host ""
Write-Host "==> Project: $ProjectRoot"
Write-Host "==> Remote : $RemoteUrl"
Write-Host "==> Branch : $Branch"
Write-Host ""

Git-InitIfNeeded -path $ProjectRoot -branch $Branch

if (-not $NoGitIgnore) {
  Write-FlutterGitIgnore -path $ProjectRoot
}

Git-EnsureRemote -path $ProjectRoot -remoteUrl $RemoteUrl

# Optional: user identity hint
try {
  $userName = git -C $ProjectRoot config user.name
  $userEmail = git -C $ProjectRoot config user.email
  if ([string]::IsNullOrWhiteSpace($userName) -or [string]::IsNullOrWhiteSpace($userEmail)) {
    Write-Host ""
    Write-Host "Tip: configure your Git identity if needed:"
    Write-Host '  git config --global user.name  "Your Name"'
    Write-Host '  git config --global user.email "you@example.com"'
  }
} catch {}

$didCommit = Git-CommitAll -path $ProjectRoot -message $CommitMessage

Write-Host ""
Write-Host "Pushing to GitHub..."
Git-Push -path $ProjectRoot -branch $Branch -force:$ForcePush

Write-Host ""
Write-Host "Done."
Write-Host "If asked, authenticate with browser or a GitHub Personal Access Token (PAT)."
Write-Host "Repo URL: $RemoteUrl"
Write-Host ""
