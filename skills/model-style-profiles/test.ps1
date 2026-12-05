$ErrorActionPreference = "Stop"
. (Join-Path $PSScriptRoot "style-catalog.ps1")
$cat = Read-StyleCatalog
$neon = Resolve-StyleChoice $cat "gemini-4-neon-xhigh" ""
if ($neon.polarity -ne "negative-ok") { throw "neon polarity" }
if ($neon.mode -ne "minimal") { throw "neon mode" }
if ($neon.profile -ne "gemini-4-neon") { throw "neon profile" }
if ($neon.brief -notmatch "do not apply") { throw "neon brief" }
$grok = Resolve-StyleChoice $cat "grok-4.7-high" ""
if ($grok.profile -ne "grok-4.7") { throw "grok 4.7 profile" }
if ($grok.mode -ne "grok-summary") { throw "grok mode" }
if ($grok.polarity -ne "positive") { throw "grok polarity" }
$old = Resolve-StyleChoice $cat "grok-4" ""
if ($old.profile -ne "grok") { throw "older grok profile" }
$cg = Resolve-StyleChoice $cat "cursor-grok-4.6-high" ""
if ($cg.profile -ne "grok") { throw "cursor-grok profile" }
$glm = Resolve-StyleChoice $cat "z-ai/glm-5.3" ""
if ($glm.profile -ne "glm") { throw "glm profile" }
$other = Resolve-StyleChoice $cat "mystery-model" ""
if ($other.profile -ne "default") { throw "default profile" }
$over = Resolve-StyleChoice $cat "gemini-4-neon-high" "grok-summary"
if ($over.mode -ne "grok-summary") { throw "mode override" }
if ($over.polarity -ne "negative-ok") { throw "override keeps profile polarity" }
$composed = & (Join-Path $PSScriptRoot "cursor-agent.ps1") -Model grok-4.7-low -Prompt "say ""hi"" twice" -Subagent "gemini-4-neon-low::child task" -PrintBrief
if (($composed -join "`n") -notmatch "Subagent model: gemini-4-neon-low") { throw "composed subagent block" }
$promptPath = Join-Path ([IO.Path]::GetTempPath()) ("style-test-" + [guid]::NewGuid().ToString("N") + ".txt")
try {
    [IO.File]::WriteAllText($promptPath, "first line`nsecond line", (New-Object Text.UTF8Encoding($false)))
    $fromFile = & (Join-Path $PSScriptRoot "cursor-agent.ps1") -Model grok-4.7-low -PromptFile $promptPath -PrintBrief
    if (($fromFile -join "`n") -notmatch "second line") { throw "prompt file body" }
    $cursorRoot = if ($env:LOCALAPPDATA) { Join-Path $env:LOCALAPPDATA "cursor-agent\versions" } else { "" }
    if ($cursorRoot -and (Test-Path -LiteralPath $cursorRoot)) {
        $dry = & (Join-Path $PSScriptRoot "cursor-agent.ps1") -Model grok-4.7-low -Mode ask -PromptFile $promptPath -DryRun
        if (($dry -join "`n") -notmatch "--mode ask") { throw "mode ask flag" }
    }
} finally {
    Remove-Item -LiteralPath $promptPath -ErrorAction SilentlyContinue
}
Write-Output "ok"
