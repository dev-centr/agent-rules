# Drive the Cursor CLI with the prose brief for one model, and optional subagents.
# Windows PowerShell 5.1 and PowerShell 7.
param(
    [string]$Model = "",
    [string]$Style = "",
    [string]$Workspace = "",
    [string]$Prompt = "",
    [string]$PromptFile = "",
    [ValidateSet("", "ask", "plan")][string]$Mode = "",
    [string[]]$Subagent = @(),
    [switch]$DryRun,
    [switch]$PrintBrief,
    [switch]$Force,
    [switch]$NoTrust
)

$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "style-catalog.ps1")

if (-not $Model) {
    Write-Error "Pass -Model with a slug from agent --list-models."
    exit 2
}

if ($PromptFile) {
    if ($Prompt) {
        Write-Error "Pass -Prompt or -PromptFile, not both."
        exit 2
    }
    if (-not (Test-Path -LiteralPath $PromptFile -PathType Leaf)) {
        Write-Error "The prompt file was not found: $PromptFile"
        exit 2
    }
    $Prompt = [IO.File]::ReadAllText((Resolve-Path -LiteralPath $PromptFile).Path)
}

$catalog = Read-StyleCatalog
$choice = Resolve-StyleChoice $catalog $Model $Style

if ($PrintBrief -and -not $Prompt -and $Subagent.Count -eq 0) {
    Write-Output $choice.brief
    exit 0
}

$chunks = @($choice.brief, "", "Task:", $Prompt)
if ($Subagent.Count -gt 0) {
    $chunks += ""
    $chunks += "Launch each block below as a Cursor Task subagent. Set that subagent model to the slug. Begin its brief with the writing-style block under that slug. That block is the writing style for that agent and stands in place of the host stock writing-style guidelines. Safety and harness rendering stay. Pass the child its own block, not the parent block."
    foreach ($item in $Subagent) {
        $parts = $item -split "::", 2
        if ($parts.Count -lt 2 -or -not $parts[0] -or -not $parts[1]) {
            Write-Error "Each -Subagent value is slug::task. Got: $item"
            exit 2
        }
        $child = Resolve-StyleChoice $catalog $parts[0] ""
        $chunks += ""
        $chunks += ("Subagent model: " + $parts[0])
        $chunks += $child.brief
        $chunks += ("Subagent task: " + $parts[1])
    }
}
$composed = ($chunks -join "`n").Trim()

if ($PrintBrief -and -not $DryRun) {
    Write-Output $composed
    exit 0
}

if (-not $Workspace) { $Workspace = (Get-Location).Path }

# The agent and cursor-agent commands on Windows are shims that pass through
# cmd.exe, and cmd.exe cuts an argument at the first line break. The composed
# prompt is several lines, so call the CLI's own node.exe and index.js.
function Resolve-CursorCli {
    $root = Join-Path $env:LOCALAPPDATA "cursor-agent\versions"
    if ($env:LOCALAPPDATA -and (Test-Path -LiteralPath $root)) {
        $dirs = Get-ChildItem -LiteralPath $root -Directory |
            Where-Object { $_.Name -match '^\d{4}\.\d{1,2}\.\d{1,2}(-\d{2}-\d{2}-\d{2})?-[a-f0-9]+$' } |
            Sort-Object { $p = $_.Name.Split('-')[0].Split('.'); [int]($p[0] + $p[1].PadLeft(2, '0') + $p[2].PadLeft(2, '0')) } -Descending
        foreach ($d in $dirs) {
            $node = Join-Path $d.FullName "node.exe"
            $index = Join-Path $d.FullName "index.js"
            if ((Test-Path -LiteralPath $node) -and (Test-Path -LiteralPath $index)) {
                return @{ exe = $node; lead = @($index) }
            }
        }
    }
    $cmd = Get-Command agent -ErrorAction SilentlyContinue
    if (-not $cmd) { $cmd = Get-Command cursor-agent -ErrorAction SilentlyContinue }
    if ($cmd) { return @{ exe = $cmd.Source; lead = @() } }
    return $null
}

$cli = Resolve-CursorCli
if (-not $cli) {
    Write-Error "The Cursor CLI was not found. Install it, then run this script again."
    exit 2
}

$agentArgs = @("-p", "--output-format", "text", "--model", $Model, "--workspace", $Workspace)
if (-not $NoTrust) { $agentArgs += "--trust" }
if ($Mode) { $agentArgs += @("--mode", $Mode) }
if ($Force) { $agentArgs += "--force" }

if ($DryRun -or -not $Prompt) {
    Write-Output ((@($cli.exe) + $cli.lead + $agentArgs) -join " ")
    Write-Output ""
    Write-Output $composed
    exit 0
}

# Windows PowerShell 5.1 (and 7 in Legacy mode) does not escape embedded
# double quotes for native commands. Escape them the way the C runtime reads them.
$promptArg = $composed
$legacy = $PSVersionTable.PSVersion.Major -lt 7 -or ((Get-Variable PSNativeCommandArgumentPassing -ErrorAction SilentlyContinue) -and $PSNativeCommandArgumentPassing -eq "Legacy")
if ($legacy) {
    $promptArg = [regex]::Replace($composed, '(\\*)"', { param($m) ($m.Groups[1].Value * 2) + '\"' })
    if ($promptArg -match '(\\+)$') { $promptArg = $promptArg + $Matches[1] }
}

& $cli.exe @($cli.lead) @agentArgs $promptArg
exit $LASTEXITCODE
