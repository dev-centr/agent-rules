# Create {org}/agent-rules wrapper (pointer README + overlay, no submodule) for a NEW org.
# Safe to re-run: existing README.md / AGENTS.md / .github AGENT-RULES.md are never overwritten;
# only missing sections (e.g. "## Org settings") are appended. Re-runs happen when repairing an
# older wrapper (legacy template submodule) or picking up a new template section.
# Usage:
#   pwsh setup-org-agent-rules-wrapper.ps1 -Org FoodTruckNerdz
#   pwsh setup-org-agent-rules-wrapper.ps1 -Org FoodTruckNerdz -CodeRoot Z:\code\github.com

param(
    [Parameter(Mandatory = $true)]
    [string]$Org,
    [string]$CodeRoot = $(if ($env:code) { $env:code + '\github.com' } elseif ($env:CODE_ROOT) { $env:CODE_ROOT + '\github.com' } else { 'Z:\code\github.com' }),
    [string]$CanonicalUrl = 'https://github.com/dev-centr/agent-rules',
    [string]$DocsTemplateUrl = 'https://github.com/dev-centr/agent-rules/blob/main/templates/docs-default.md'
)

function Set-Utf8NoBomContent {
    param([string]$Path, [string]$Value)
    $utf8 = New-Object System.Text.UTF8Encoding $false
    [System.IO.File]::WriteAllText($Path, $Value, $utf8)
}

# Never overwrite an existing org file. Create only when missing; otherwise
# append whole missing sections (by heading) and report what was skipped.
function Write-IfMissing {
    param([string]$Path, [string]$Value, [string[]]$Sections = @())
    $name = Split-Path $Path -Leaf
    if (-not (Test-Path $Path)) {
        Set-Utf8NoBomContent $Path $Value
        Write-Host "created: $Path"
        return
    }
    $utf8 = New-Object System.Text.UTF8Encoding $false
    $existing = [System.IO.File]::ReadAllText($Path, $utf8)
    $added = @()
    foreach ($heading in $Sections) {
        if ($existing -match ('(?m)^' + [regex]::Escape($heading) + '\s*$')) { continue }
        $m = [regex]::Match($Value, '(?ms)^' + [regex]::Escape($heading) + '\s*$.*?(?=^#{1,6} |^Shared changes:|\z)')
        if ($m.Success) {
            $existing = $existing.TrimEnd() + "`n`n" + $m.Value.TrimEnd() + "`n"
            $added += $heading
        }
    }
    if ($added.Count -gt 0) {
        Set-Utf8NoBomContent $Path $existing
        Write-Host "kept existing $name; appended missing section(s): $($added -join ', ')"
    } else {
        Write-Host "skipped: $Path already exists (left untouched)"
    }
}

function Write-WrapperReadme($path, $orgName) {
    $text = @'
# agent-rules ({0})

Org overlay for agent rules. Shared portable rules and agent skills are **not** copied here - a git submodule would pin a SHA and go stale.

Canonical: https://github.com/dev-centr/agent-rules

Clone or fetch that repo (`$CODE_ROOT/github.com/dev-centr/agent-rules`). Install skills per `$CODE_ROOT/harness.md` (see skill `harness-setup`).

## Layout

- `AGENTS.md` - this org's overlay (ORG, docs host, forge quirks)

## Contribution flow

- Org-specific guidance: commit in this repo
- Shared rules/skills: PR https://github.com/dev-centr/agent-rules
'@ -f $orgName
    Write-IfMissing (Join-Path $path 'README.md') $text
}

function Write-WrapperAgents($path, $orgName, $docsUrl) {
    $text = @'
# {0} org overlay

Shared rules and agent skills live in **dev-centr/agent-rules**. This repo is the org overlay only - it does not vendor a snapshot.

When assembling context for this org's repos, resolve:

- `AGENT_RULES_PATH` = `$CODE_ROOT/github.com/dev-centr/agent-rules`
- Org overlay = this `AGENTS.md`

## Org settings

- `PROJECT_MANAGEMENT`: `github-projects` (`github-projects | linear | jira | other`) - where team tasks go (skill `human-task-list`)
- `PROJECT_MANAGEMENT_URL`: `<board / project URL>`

## Docs template

- `DOCS_TEMPLATE`: {1}
- Clone path: `templates/docs-default.md` inside `dev-centr/agent-rules` when that URL is the suggested default.
- Suggested default unless intake chose another URL. Do not paste the template body here.
- When you apply this template, or when someone asks what this org's docs rules are, link the template file in chat (workspace-relative markdown link when the canonical clone is in the workspace; otherwise the URL above).

## Docs & Wiki

- Rebuild triggers: every content-source repo calls `antora-supplemental/.github/.github/workflows/docs-hub-source-dispatch.yml@main` from `.github/workflows/notify-docs-hub.yml` (skill `subscribe-docs-hub-rebuild`).
- Living wiki: offload fast-moving reference catalogs outside the Antora compile loop to the shared multi-tenant `antora-wiki` service (skill `org-wiki-hybrid`).
- Design system: publish `/.well-known/design-system.kdl` on the org site and pull it from Antora via `@antora-supplemental/design-system` (depth-1 origins `<domain>/docs`, `<domain>/wiki`, `team.<domain>/docs`, `team.<domain>/wiki`).

Shared changes: PR `dev-centr/agent-rules`. Org-only: commit here.
'@ -f $orgName, $docsUrl
    Write-IfMissing (Join-Path $path 'AGENTS.md') $text @('## Org settings', '## Docs template', '## Docs & Wiki')
}

function Write-DotGithubPointer($path, $orgName, $docsUrl) {
    $text = @'
# Agent Rules

- Overlay: https://github.com/{0}/agent-rules
- Shared: https://github.com/dev-centr/agent-rules

The wrapper holds org-specific `AGENTS.md` only, including org settings such as `PROJECT_MANAGEMENT` (where team tasks go). Do not submodule the canonical tree — clone/fetch `dev-centr/agent-rules` instead.

## Docs template

- `DOCS_TEMPLATE`: {1}
- The overlay `AGENTS.md` records the same choice. A clone of this repo shows it without a machine-local Cursor settings file.
'@ -f $orgName, $docsUrl
    Write-IfMissing (Join-Path $path 'AGENT-RULES.md') $text @('## Docs template')
}

function Remove-TemplateSubmodule {
    if ((Test-Path '.gitmodules') -or (Test-Path 'template')) {
        git submodule deinit -f -- template 2>$null | Out-Null
        git rm -f template 2>$null | Out-Null
        $mod = Join-Path '.git' 'modules\template'
        if (Test-Path $mod) { Remove-Item -Recurse -Force $mod }
        if ((Test-Path '.gitmodules') -and -not (Get-Content '.gitmodules' -ErrorAction SilentlyContinue | Where-Object { $_.Trim() })) {
            git rm -f .gitmodules 2>$null | Out-Null
            if (Test-Path '.gitmodules') { Remove-Item -Force '.gitmodules' }
        }
        if (Test-Path 'template') { Remove-Item -Recurse -Force 'template' }
    }
}

$wrapperPath = Join-Path $CodeRoot "$Org\agent-rules"
$dotGithubPath = Join-Path $CodeRoot "$Org\.github"

gh repo view "$Org/agent-rules" 2>$null
if ($LASTEXITCODE -ne 0) {
    gh repo create "$Org/agent-rules" --public --description "Org overlay for shared agent-rules (canonical: $CanonicalUrl)" | Out-Null
}

if (-not (Test-Path $wrapperPath)) {
    gh repo clone "$Org/agent-rules" $wrapperPath | Out-Null
}

Push-Location $wrapperPath
try {
    git fetch --quiet 2>$null
    git checkout main 2>$null
    git pull --ff-only 2>$null

    Remove-TemplateSubmodule
    Write-WrapperReadme $wrapperPath $Org
    Write-WrapperAgents $wrapperPath $Org $DocsTemplateUrl

    git add README.md AGENTS.md
    git add -u
    if (git diff --cached --quiet) { Write-Host "wrapper unchanged: $Org/agent-rules" }
    else {
        git commit -m "agent-rules wrapper: create missing files / sections (existing content kept)."
        git push
        Write-Host "pushed: $Org/agent-rules"
    }
}
finally { Pop-Location }

if (Test-Path $dotGithubPath) {
    Push-Location $dotGithubPath
    try {
        git fetch --quiet 2>$null
        git checkout main 2>$null
        git pull --ff-only 2>$null

        if (Test-Path 'agent-rules') {
            git rm -rf agent-rules 2>$null
            if (Test-Path '.gitmodules') {
                $lines = Get-Content '.gitmodules' | Where-Object { $_ -notmatch 'submodule "agent-rules"' -and $_ -notmatch '^\s*url = .*agent-rules' -and $_ -notmatch '^\s*path = agent-rules' }
                if ($lines.Count -eq 0) { Remove-Item '.gitmodules' -Force }
                else { Set-Content '.gitmodules' $lines }
            }
        }

        Write-DotGithubPointer $dotGithubPath $Org $DocsTemplateUrl
        git add -f AGENT-RULES.md .gitmodules 2>$null
        git add -u

        if (git diff --cached --quiet) { Write-Host ".github unchanged: $Org" }
        else {
            git commit -m "Point contributors at the org overlay and canonical agent-rules."
            git push
            Write-Host "updated: $Org/.github"
        }
    }
    finally { Pop-Location }
}
