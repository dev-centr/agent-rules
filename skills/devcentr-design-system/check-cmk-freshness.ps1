param(
    [Parameter(Mandatory = $true)]
    [string]$CmkPath,
    [string]$CentrMarkRepo = (Join-Path ($env:CODE_ROOT, "Z:\code" | Where-Object { $_ } | Select-Object -First 1) "github.com\dev-centr\centrmark")
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path -LiteralPath $CmkPath)) {
    throw "CMK file not found: $CmkPath"
}
if (-not (Test-Path -LiteralPath (Join-Path $CentrMarkRepo "spec"))) {
    throw "CentrMark spec directory not found under: $CentrMarkRepo"
}

$specLine = git -C $CentrMarkRepo log -1 --format="%ad %h" --date=short -- spec/
if (-not $specLine) {
    throw "Could not read git log for centrmark/spec/"
}
$parts = $specLine.Trim().Split(" ")
$specDate = $parts[0]
$specSha = $parts[1]

$content = [System.IO.File]::ReadAllText($CmkPath, [System.Text.UTF8Encoding]::new($false))
$fmSpecDate = $null
$fmSpecSha = $null
if ($content -match '(?m)^centrmark-spec-date\s+"([^"]+)"') { $fmSpecDate = $Matches[1] }
if ($content -match '(?m)^centrmark-spec-sha\s+"([^"]+)"') { $fmSpecSha = $Matches[1] }

$result = [ordered]@{
    cmk_path             = $CmkPath
    centrmark_spec_date  = $specDate
    centrmark_spec_sha   = $specSha
    file_spec_date       = $fmSpecDate
    file_spec_sha        = $fmSpecSha
    stale                = ($null -eq $fmSpecDate -or $fmSpecDate -lt $specDate)
}

$result | ConvertTo-Json
if ($result.stale) {
    exit 1
}
exit 0
