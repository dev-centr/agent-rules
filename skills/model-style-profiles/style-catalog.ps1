# Parses catalogs/model-style-profiles.sdl. Windows PowerShell 5.1 and PowerShell 7.

function Get-StyleCatalogPath {
    $here = $PSScriptRoot
    if (-not $here) { $here = Split-Path -Parent $MyInvocation.MyCommand.Path }
    $root = Split-Path (Split-Path $here -Parent) -Parent
    return (Join-Path $root "catalogs\model-style-profiles.sdl")
}

function Read-StyleCatalog {
    param([string]$Path)
    if (-not $Path) { $Path = Get-StyleCatalogPath }
    $modes = @()
    $profiles = @()
    $kind = ""
    $cur = $null
    foreach ($raw in Get-Content -LiteralPath $Path -Encoding UTF8) {
        $t = $raw.Trim()
        if (-not $t -or $t.StartsWith("//")) { continue }
        if ($t.StartsWith("mode """) -and $t.Contains("{")) {
            $kind = "mode"
            $cur = @{ id = (Get-StyleQuotedId $t "mode"); polarity = ""; prose = "" }
            continue
        }
        if ($t.StartsWith("profile """) -and $t.Contains("{")) {
            $kind = "profile"
            $cur = @{ id = (Get-StyleQuotedId $t "profile"); mode = ""; polarity = ""; matches = @(); note = "" }
            continue
        }
        if ($t -eq "}") {
            if ($kind -eq "mode" -and $cur.id) { $modes += $cur }
            elseif ($kind -eq "profile" -and $cur.id) { $profiles += $cur }
            $kind = ""
            $cur = $null
            continue
        }
        if ($kind -eq "mode") {
            $v = ""
            if (Test-StyleField $t "polarity" ([ref]$v)) { $cur.polarity = $v }
            elseif (Test-StyleField $t "prose" ([ref]$v)) { $cur.prose = $v }
        }
        elseif ($kind -eq "profile") {
            $v = ""
            if (Test-StyleField $t "polarity" ([ref]$v)) { $cur.polarity = $v }
            elseif (Test-StyleField $t "mode" ([ref]$v)) { $cur.mode = $v }
            elseif (Test-StyleField $t "match" ([ref]$v)) { $cur.matches += $v }
            elseif (Test-StyleField $t "note" ([ref]$v)) { $cur.note = $v }
        }
    }
    return @{ modes = $modes; profiles = $profiles }
}

function Get-StyleQuotedId {
    param([string]$Line, [string]$Keyword)
    $prefix = $Keyword + ' "'
    $start = $prefix.Length
    $end = $Line.IndexOf('"', $start)
    if ($end -lt 0) { return "" }
    return $Line.Substring($start, $end - $start)
}

function Test-StyleField {
    param([string]$Line, [string]$Key, [ref]$Value)
    $prefix = $Key + ' "'
    if (-not $Line.StartsWith($prefix)) { return $false }
    if (-not $Line.EndsWith('"')) { return $false }
    $Value.Value = $Line.Substring($prefix.Length, $Line.Length - $prefix.Length - 1)
    return $true
}

function Get-StyleModelKeys {
    param([string]$Model)
    if (-not $Model) { return @("") }
    $m = $Model.ToLowerInvariant()
    $keys = @($m)
    $slash = $m.LastIndexOf("/")
    if ($slash -ge 0 -and ($slash + 1) -lt $m.Length) {
        $keys += $m.Substring($slash + 1)
    }
    return $keys
}

function Get-StyleTokenScore {
    param([string[]]$Keys, [string]$Token)
    if ($Token -eq "*") { return 0 }
    foreach ($k in $Keys) {
        if ($k.Length -ge $Token.Length -and $k.Substring(0, $Token.Length) -eq $Token) {
            return $Token.Length
        }
    }
    return -1
}

function Resolve-StyleChoice {
    param($Catalog, [string]$Model, [string]$StyleMode)
    $keys = Get-StyleModelKeys $Model
    $best = -1
    $winner = $null
    foreach ($p in $Catalog.profiles) {
        $score = -1
        foreach ($token in $p.matches) {
            $s = Get-StyleTokenScore $keys $token
            if ($s -gt $score) { $score = $s }
        }
        if ($score -lt 0) { continue }
        if ($null -eq $winner -or $score -gt $best) {
            $best = $score
            $winner = $p
        }
    }
    $modeId = "technical"
    $polarity = "positive"
    $profileId = "default"
    if ($null -ne $winner) {
        $profileId = $winner.id
        $modeId = $winner.mode
        if ($winner.polarity) { $polarity = $winner.polarity }
    }
    if ($StyleMode) {
        $over = $Catalog.modes | Where-Object { $_.id -eq $StyleMode } | Select-Object -First 1
        if ($over) { $modeId = $over.id }
    }
    $chosen = $Catalog.modes | Where-Object { $_.id -eq $modeId } | Select-Object -First 1
    $prose = ""
    if ($chosen) { $prose = $chosen.prose }
    $shown = $Model
    if (-not $shown) { $shown = "(unset)" }
    $polarityLine = "Instruction polarity is positive. State the desired behavior. Rewrite a constraint as the behavior to use."
    if ($polarity -eq "negative-ok") {
        $polarityLine = "Instruction polarity is negative-ok. This model follows a prohibition. Use a prohibition only for a real constraint."
    }
    $brief = @"
Model: $shown
Profile: $profileId
Mode: $modeId
Polarity: $polarity

Layers for this node:
Safety and tool policy stay in force.
Harness rendering stays in force: markdown, backticks, diagrams, and file links this client renders.
Prose for this node is the paragraph below. That paragraph is the complete writing style, in place of the host stock writing-style guidelines.

$polarityLine

$prose
"@
    return @{
        model = $shown
        profile = $profileId
        mode = $modeId
        polarity = $polarity
        brief = $brief.Trim()
    }
}
