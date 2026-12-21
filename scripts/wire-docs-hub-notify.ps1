# Idempotent rollout script: wires .github/workflows/notify-docs-hub.yml across every
# umbrella org content-source repo referenced by {org}/docs and {org}/team-docs playbooks.
# Uses the canonical reusable workflow:
#   antora-supplemental/.github/.github/workflows/docs-hub-source-dispatch.yml@main
# Safe with dirty or behind working trees: uses a temporary detached worktree under
# <org>/.worktrees/<repo>-notify-dispatch whenever a repo is behind origin or has conflicts.

param(
    [string]$CodeRoot = $(if ($env:code) { Join-Path $env:code 'github.com' } elseif ($env:CODE_ROOT) { Join-Path $env:CODE_ROOT 'github.com' } else { 'Z:\code\github.com' }),
    [string[]]$Orgs = @(
        'antora-supplemental',
        'connectome-fs',
        'Desktop-Tooling',
        'dev-centr',
        'dlang-supplemental',
        'FoodTruckNerdz',
        'formatte',
        'freecli',
        'HCI-Nerdz',
        'LinxPhotos',
        'nonprofit-resources',
        'PolyglotScan',
        'repolab-dev',
        'userdata-cloud'
    ),
    [string[]]$UpgradeRepos = @('dev-centr/general-knowledge'),
    [switch]$DryRun
)

$ErrorActionPreference = 'Continue'
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$reusableRef = 'antora-supplemental/.github/.github/workflows/docs-hub-source-dispatch.yml@main'

function Write-Utf8NoBom([string]$Path, [string]$Text) {
    $dir = Split-Path -Parent $Path
    if (-not (Test-Path -LiteralPath $dir)) {
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
    }
    [System.IO.File]::WriteAllText($Path, $Text, $utf8NoBom)
}

function Build-CallerWorkflow {
    param(
        [string]$Branch,
        [string]$DefaultHub,
        [string[]]$TargetHubs,
        [bool]$HasDesignSystem
    )
    $lines = [System.Collections.Generic.List[string]]::new()
    $lines.Add('# Auto-notify aggregated Antora docs hub(s) when docs/ or design-system specs change.')
    $lines.Add('# Calls the canonical reusable workflow in antora-supplemental/.github.')
    $lines.Add('# Requires DOCS_DISPATCH_TOKEN (org-level for public repos; repo-level for private repos on GitHub Free).')
    $lines.Add('')
    $lines.Add('name: Notify docs hub')
    $lines.Add('')
    $lines.Add('on:')
    $lines.Add('  push:')
    $lines.Add("    branches: [$Branch]")
    $lines.Add('    paths:')
    $lines.Add('      - "docs/**"')
    $lines.Add('      - "antora.yml"')
    if ($HasDesignSystem) {
        $lines.Add('      - "public/.well-known/design-system.kdl"')
    }
    $lines.Add('  workflow_dispatch:')
    $lines.Add('')
    $lines.Add('permissions:')
    $lines.Add('  contents: read')
    $lines.Add('')
    $lines.Add('jobs:')
    $lines.Add('  notify:')
    $lines.Add("    uses: $reusableRef")
    $sorted = @($TargetHubs | Sort-Object -Unique)
    $needsExplicit = -not ($sorted.Count -eq 1 -and $sorted[0].ToLower() -eq $DefaultHub.ToLower())
    if ($needsExplicit) {
        $hubList = ($sorted -join ' ')
        $lines.Add('    with:')
        $lines.Add("      hubs: `"$hubList`"")
    }
    $lines.Add('    secrets:')
    $lines.Add('      DOCS_DISPATCH_TOKEN: ${{ secrets.DOCS_DISPATCH_TOKEN }}')
    return (($lines -join "`n") + "`n")
}

function Update-AllowListGitignore {
    param([string]$WorkDir, [string]$RelWorkflowPath)
    $giPath = Join-Path $WorkDir '.gitignore'
    if (-not (Test-Path -LiteralPath $giPath)) { return $false }
    $ignoredCheck = git -C $WorkDir check-ignore -q $RelWorkflowPath 2>$null
    if ($LASTEXITCODE -ne 0) { return $false }
    $raw = [System.IO.File]::ReadAllText($giPath, $utf8NoBom)
    $eol = if ($raw.Contains("`r`n")) { "`r`n" } else { "`n" }
    $trimmed = $raw.TrimEnd("`r", "`n")
    $additions = @(
        '!.github/',
        '!.github/workflows/',
        '!.github/workflows/notify-docs-hub.yml'
    )
    $toAdd = @()
    foreach ($line in $additions) {
        if ($raw -notmatch ('(?m)^' + [regex]::Escape($line) + '\s*$')) {
            $toAdd += $line
        }
    }
    if ($toAdd.Count -eq 0) { return $false }
    $updated = $trimmed + $eol + ($toAdd -join $eol) + $eol
    [System.IO.File]::WriteAllText($giPath, $updated, $utf8NoBom)
    return $true
}

# 1. Build source -> hubs[] map from every org's docs and team-docs playbooks
$map = @{}
foreach ($org in $Orgs) {
    foreach ($hubName in @('docs', 'team-docs')) {
        $pbPath = Join-Path $CodeRoot "$org\$hubName\antora-playbook.yml"
        if (-not (Test-Path -LiteralPath $pbPath)) { continue }
        $pbText = [System.IO.File]::ReadAllText($pbPath, $utf8NoBom)
        $urls = [regex]::Matches($pbText, 'url:\s*[''"]?([^\s''"]+)[''"]?') |
            ForEach-Object { $_.Groups[1].Value } | Select-Object -Unique
        $hubId = "$org/$hubName"
        foreach ($u in $urls) {
            if ($u -match 'github\.com[:/]([^/]+)/([^/\s]+?)(?:\.git)?$') {
                $so = $Matches[1]
                $sr = $Matches[2]
                if ($so.ToLower() -ne $org.ToLower()) { continue } # skip cross-org theme/extension pins
                if ("$so/$sr".ToLower() -eq $hubId.ToLower()) { continue } # skip hub self-source
                $key = "$org/$sr"
                if (-not $map.ContainsKey($key)) {
                    $map[$key] = [System.Collections.Generic.HashSet[string]]::new([System.StringComparer]::OrdinalIgnoreCase)
                }
                [void]$map[$key].Add($hubId)
            }
        }
    }
}

$stats = @{
    wired = [System.Collections.Generic.List[string]]::new()
    worktree_wired = [System.Collections.Generic.List[string]]::new()
    upgraded = [System.Collections.Generic.List[string]]::new()
    already_wired = [System.Collections.Generic.List[string]]::new()
    remote_only = [System.Collections.Generic.List[string]]::new()
    failed = [System.Collections.Generic.List[string]]::new()
}

foreach ($key in ($map.Keys | Sort-Object)) {
    $parts = $key.Split('/')
    $org = $parts[0]
    $repo = $parts[1]
    $hubs = @($map[$key] | Sort-Object)
    $repoPath = Join-Path $CodeRoot "$org\$repo"
    if (-not (Test-Path -LiteralPath (Join-Path $repoPath '.git'))) {
        $stats.remote_only.Add("$key -> $($hubs -join ', ')")
        continue
    }

    $wfRel = '.github/workflows/notify-docs-hub.yml'
    $wfLocal = Join-Path $repoPath $wfRel
    $extWfLocal = Join-Path $repoPath '.github/workflows/notify-docs-hub-extension.yml'
    $shouldUpgrade = $UpgradeRepos | Where-Object { $_.ToLower() -eq $key.ToLower() }

    if ((Test-Path -LiteralPath $extWfLocal) -and -not (Test-Path -LiteralPath $wfLocal)) {
        # Extension repos keep extension dispatch, still add source dispatch only if they have docs/
        if (-not (Test-Path -LiteralPath (Join-Path $repoPath 'docs'))) {
            $stats.already_wired.Add("$key (extension-only)")
            continue
        }
    }
    if ((Test-Path -LiteralPath $wfLocal) -and -not $shouldUpgrade) {
        $existing = [System.IO.File]::ReadAllText($wfLocal, $utf8NoBom)
        if ($existing.Contains($reusableRef)) {
            $stats.already_wired.Add("$key (canonical)")
            continue
        }
        $stats.already_wired.Add("$key (existing custom)")
        continue
    }

    if ($DryRun) {
        Write-Output "DRY-RUN: would wire $key -> $($hubs -join ' ')"
        continue
    }

    # Fetch remote state & detect default branch
    git -C $repoPath fetch origin --quiet 2>$null
    $originHead = (git -C $repoPath symbolic-ref --short refs/remotes/origin/HEAD 2>$null)
    if ($originHead -match '^origin/(.+)$') {
        $defaultBranch = $Matches[1]
    } else {
        $curBranch = (git -C $repoPath rev-parse --abbrev-ref HEAD 2>$null).Trim()
        if ($curBranch -and $curBranch -ne 'HEAD') { $defaultBranch = $curBranch } else { $defaultBranch = 'main' }
    }

    $counts = (git -C $repoPath rev-list --left-right --count "HEAD...origin/$defaultBranch" 2>$null)
    $behind = 0
    if ($counts -match '^\d+\s+(\d+)$') { $behind = [int]$Matches[1] }
    $dirty = [bool](git -C $repoPath status --porcelain 2>$null)
    $curHeadBranch = (git -C $repoPath rev-parse --abbrev-ref HEAD 2>$null).Trim()
    $useWorktree = ($behind -gt 0) -or ($curHeadBranch -ne $defaultBranch)

    $workDir = $repoPath
    $wtDir = $null
    if ($useWorktree) {
        $wtDir = Join-Path $CodeRoot "$org\.worktrees\$repo-notify-dispatch"
        $wtParent = Split-Path -Parent $wtDir
        if (-not (Test-Path -LiteralPath $wtParent)) {
            New-Item -ItemType Directory -Force -Path $wtParent | Out-Null
        }
        if (Test-Path -LiteralPath $wtDir) {
            git -C $repoPath worktree remove --force $wtDir 2>$null | Out-Null
        }
        git -C $repoPath worktree add --detach $wtDir "origin/$defaultBranch" 2>$null | Out-Null
        if ($LASTEXITCODE -ne 0) {
            $stats.failed.Add("$key (worktree add failed)")
            continue
        }
        $workDir = $wtDir
    }

    try {
        $hasDs = (Test-Path -LiteralPath (Join-Path $workDir 'public/.well-known/design-system.kdl')) -or
                 (($key.ToLower() -eq 'dev-centr/devcentr.org') -and (Test-Path -LiteralPath (Join-Path $repoPath 'public/.well-known/design-system.kdl')))
        $wfTarget = Join-Path $workDir $wfRel
        $content = Build-CallerWorkflow -Branch $defaultBranch -DefaultHub "$org/docs" -TargetHubs $hubs -HasDesignSystem $hasDs
        Write-Utf8NoBom -Path $wfTarget -Text $content
        $giChanged = Update-AllowListGitignore -WorkDir $workDir -RelWorkflowPath $wfRel

        git -C $workDir add -f -- $wfRel 2>$null
        if ($giChanged) {
            git -C $workDir add -- .gitignore 2>$null
        }
        $diffCheck = git -C $workDir diff --cached --quiet 2>$null
        if ($LASTEXITCODE -eq 0) {
            $stats.already_wired.Add("$key (unchanged)")
            continue
        }
        $verb = if ($shouldUpgrade) { 'upgrade' } else { 'add' }
        git -C $workDir commit -m "ci: $verb notify-docs-hub caller for automatic hub rebuilds" 2>$null | Out-Null
        if ($LASTEXITCODE -ne 0) {
            $stats.failed.Add("$key (commit failed)")
            continue
        }
        $pushOut = git -C $workDir push origin "HEAD:$defaultBranch" 2>&1
        if ($LASTEXITCODE -ne 0) {
            $stats.failed.Add("$key (push failed: $($pushOut -join ' '))")
            continue
        }
        if ($shouldUpgrade) {
            $stats.upgraded.Add("$key -> $($hubs -join ', ')")
        } elseif ($useWorktree) {
            $stats.worktree_wired.Add("$key -> $($hubs -join ', ')")
        } else {
            $stats.wired.Add("$key -> $($hubs -join ', ')")
        }
    } finally {
        if ($wtDir -and (Test-Path -LiteralPath $wtDir)) {
            git -C $repoPath worktree remove --force $wtDir 2>$null | Out-Null
        }
    }
}

Write-Output "=== ROLLOUT SUMMARY ==="
Write-Output ("wired_direct   ({0}): {1}" -f $stats.wired.Count, ($stats.wired -join '; '))
Write-Output ("wired_worktree ({0}): {1}" -f $stats.worktree_wired.Count, ($stats.worktree_wired -join '; '))
Write-Output ("upgraded       ({0}): {1}" -f $stats.upgraded.Count, ($stats.upgraded -join '; '))
Write-Output ("already_wired  ({0}): {1}" -f $stats.already_wired.Count, ($stats.already_wired -join '; '))
Write-Output ("remote_only    ({0}): {1}" -f $stats.remote_only.Count, ($stats.remote_only -join '; '))
Write-Output ("failed         ({0}): {1}" -f $stats.failed.Count, ($stats.failed -join '; '))
