# Drive the Cursor CLI with the prose brief for one model, and optional subagents.
# Windows PowerShell 5.1 and PowerShell 7.
param(
    [string]$Model = "",
    [string]$Style = "",
    [string]$Workspace = "",
    [string]$Prompt = "",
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

if ($PrintBrief -and -not $DryRun -and -not $Prompt) {
    Write-Output $composed
    exit 0
}

if (-not $Workspace) { $Workspace = (Get-Location).Path }
$agent = Get-Command agent -ErrorAction SilentlyContinue
if (-not $agent) {
    Write-Error "agent is not on PATH. Install the Cursor CLI, then run this script again."
    exit 2
}

$agentArgs = @("-p", "--output-format", "text", "--model", $Model, "--workspace", $Workspace)
if (-not $NoTrust) { $agentArgs += "--trust" }
if ($Force) { $agentArgs += "--force" }

if ($DryRun -or -not $Prompt) {
    Write-Output ($agent.Source + " " + ($agentArgs -join " "))
    Write-Output ""
    Write-Output $composed
    exit 0
}

& $agent.Source @agentArgs $composed
exit $LASTEXITCODE
