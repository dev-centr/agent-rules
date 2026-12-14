# Example machine-local check (copy to checks.d next to env-check.ps1 and edit; not run from here).
# A harness settings file that pins a versioned shell path goes stale on upgrade.
# $hintPattern = '^(MY_HARNESS_MARKER_)'   # env var NAMES to list as harness hints (values are never printed)
$settings = Join-Path $env:APPDATA 'ExampleHarness\settings.json'
if (Test-Path -LiteralPath $settings) {
  $raw = [IO.File]::ReadAllText($settings)
  foreach ($m in [regex]::Matches($raw, '"path"\s*:\s*"([^"]*pwsh\.exe)"')) {
    $p = $m.Groups[1].Value -replace '\\\\','\'
    if (Test-Path -LiteralPath $p) { Add-Info ('shell path ok: ' + $p) } else { Add-Bad ('shell path missing: ' + $p) }
  }
}
