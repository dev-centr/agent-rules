<#
.SYNOPSIS
  Agent environment check. ASCII only; runs under Windows PowerShell 5.1 and pwsh 7.
.DESCRIPTION
  No -Hook: prints a compact environment summary plus any mismatches. Run it once at session start
  on a harness that cannot inject context, then trust it.
  -Hook <fmt>: for session-start hooks. Silent when everything is fine ('{}' for cursor/gemini);
  otherwise prints one short mismatch string wrapped for that harness's hook protocol.
  The checks are agent-use tweaks (profile and settings patches), not neutral defaults.
#>
param([ValidateSet('plain','cursor','claude','codex','gemini')][string]$Hook, [string]$Caller)
$ErrorActionPreference = 'SilentlyContinue'
$sw = [Diagnostics.Stopwatch]::StartNew()
$bad = New-Object System.Collections.Generic.List[string]
function Add-Bad([string]$m) { if (-not $bad.Contains($m)) { $bad.Add($m) } }
$info = New-Object System.Collections.Generic.List[string]
function Add-Info([string]$m) { $info.Add($m) }
$hintPattern = '^(TERM_PROGRAM|WT_SESSION|VSCODE_PID)'

# ---- scratch dir for the redirect probe (workspace temp when present)
$ws = Join-Path $env:LOCALAPPDATA 'AgentWorkspace\temp\scratch'
$env:ENVCHECK_PROBE_DIR = $(if (Test-Path $ws) { $ws } else { [IO.Path]::GetTempPath() })
$probe = @'
$f = Join-Path $env:ENVCHECK_PROBE_DIR ('envcheck-probe-' + [guid]::NewGuid().ToString('N') + '.tmp')
('A' + [char]0x2014) > $f
$b = [IO.File]::ReadAllBytes($f); Remove-Item -LiteralPath $f -Force
$h = ($b | ForEach-Object { $_.ToString('X2') }) -join ''
$k = 'other'
if ($h.StartsWith('EFBBBF')) { $k = 'utf8-bom' } elseif ($h.StartsWith('FFFE')) { $k = 'utf16le' } elseif ($h.StartsWith('41E28094')) { $k = 'utf8' } elseif ($h.StartsWith('4197')) { $k = 'ansi' }
$k + ';' + $PSVersionTable.PSVersion.ToString() + ';' + [Console]::OutputEncoding.CodePage
'@
$enc = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($probe))
function Start-Probe([string]$exe, [string]$argLine) {
  if (-not (Test-Path -LiteralPath $exe)) { return $null }
  $psi = New-Object Diagnostics.ProcessStartInfo
  $psi.FileName = $exe; $psi.Arguments = $argLine; $psi.UseShellExecute = $false
  $psi.RedirectStandardOutput = $true; $psi.RedirectStandardError = $true; $psi.CreateNoWindow = $true
  [Diagnostics.Process]::Start($psi)
}
function Finish-Probe($p) {
  if (-not $p) { return $null }
  if ($p.WaitForExit(8000)) { return (($p.StandardOutput.ReadToEnd().Trim() -split "\r?\n") | Select-Object -Last 1) }
  try { $p.Kill() } catch { }
  return $null
}
$ps51exe = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$pwshexe = Join-Path $env:LOCALAPPDATA 'Microsoft\WindowsApps\pwsh.exe'
# both probes run in parallel; 5.1 loads its profiles (as an agent shell without -NoProfile does), pwsh runs -NoProfile
$p51 = Start-Probe $ps51exe ('-NoLogo -NonInteractive -ExecutionPolicy Bypass -EncodedCommand ' + $enc)
$p7  = Start-Probe $pwshexe ('-NoLogo -NoProfile -NonInteractive -EncodedCommand ' + $enc)

# ---- PATH
$u = [Environment]::GetEnvironmentVariable('Path','User'); $mch = [Environment]::GetEnvironmentVariable('Path','Machine')
$norm = { param($s) [Environment]::ExpandEnvironmentVariables($s).TrimEnd('\').ToLowerInvariant() }
$ue = @($u -split ';' | Where-Object { $_ } | ForEach-Object { & $norm $_ })
$want0 = & $norm (Join-Path $env:USERPROFILE '.local\bin'); $want1 = & $norm (Join-Path $env:USERPROFILE '.local\bin\auto')
$shimOk = ($ue.Count -ge 2 -and $ue[0] -eq $want0 -and $ue[1] -eq $want1)
if (-not $shimOk) { Add-Bad 'shim dirs are not User PATH idx 0,1 (.local\bin, .local\bin\auto); install pathman' }
$procSet = @{}; foreach ($e in ($env:Path -split ';')) { if ($e) { $procSet[(& $norm $e)] = 1 } }
$dropped = @((@($mch -split ';') + @($u -split ';')) | Where-Object { $_ } | ForEach-Object { & $norm $_ } | Where-Object { -not $procSet.ContainsKey($_) } | Select-Object -Unique)
if ($dropped.Count -gt 0) { Add-Bad ('PATH truncated in this process: ' + $dropped.Count + ' registry entries missing (first: ' + $dropped[0] + ')') }

# ---- collect probes
$r51 = (Finish-Probe $p51) -split ';'
$r7  = (Finish-Probe $p7)  -split ';'
$k51 = $r51[0]; $k7 = $r7[0]
if (-not $pwshexe -or -not (Test-Path -LiteralPath $pwshexe) -or -not $k7) { Add-Bad ('pwsh 7 not launchable via ' + $pwshexe) }
if ($k51 -eq 'utf16le') { Add-Bad "Windows PowerShell 5.1: '>' writes UTF-16LE (profile tweak Out-File:Encoding=utf8 missing)" }
if ($k7 -and $k7 -ne 'utf8') { Add-Bad ("pwsh 7: '>' writes " + $k7 + ', expected utf8') }

# ---- machine-local checks: checks.d\*.ps1 beside this script are dot-sourced; they may call Add-Bad / Add-Info and set $hintPattern
$checksDir = Join-Path $PSScriptRoot 'checks.d'
if (Test-Path -LiteralPath $checksDir) {
  foreach ($cf in (Get-ChildItem -LiteralPath $checksDir -Filter *.ps1 | Sort-Object Name)) {
    try { . $cf.FullName } catch { Add-Bad ('local check ' + $cf.Name + ' failed: ' + $_.Exception.Message) }
  }
}

# ---- hook mode
if ($Hook) {
  if ($bad.Count -eq 0) { if ($Hook -in 'cursor','gemini') { '{}' }; return }
  $text = 'ENV CHECK (agent-use tweaks): ' + $bad.Count + ' mismatch(es): ' + (($bad | ForEach-Object { $_ }) -join '; ') + '. Run env-check for the full summary. Rule: general/text-encoding.md.'
  switch ($Hook) {
    'plain'  { $text }
    'cursor' { @{ additional_context = $text } | ConvertTo-Json -Compress }
    default  { @{ hookSpecificOutput = @{ hookEventName = 'SessionStart'; additionalContext = $text } } | ConvertTo-Json -Compress -Depth 4 }
  }
  return
}

# ---- summary mode
$caller = $(if ($Caller) { $Caller } else { 'unknown (run via the env-check command for caller detection)' })
$osv = [Environment]::OSVersion.Version
$code = $(if ($env:CODE_ROOT) { $env:CODE_ROOT } else { $env:code })
$hints = @(Get-ChildItem Env: | Where-Object { $_.Name -match $hintPattern -and $_.Name -notmatch 'KEY|TOKEN|SECRET|PASS' } | ForEach-Object { $_.Name })
function Ver([string]$exe) { $c = Get-Command $exe -ErrorAction SilentlyContinue; if (-not $c) { return '-' }; if ($exe -in 'git','node') { return (& $exe --version 2>$null | Select-Object -First 1) -replace '^(git version |v)','' }; return 'yes' }
$tools = (@('git','node','gh','python','bw','pwsh','dub') | ForEach-Object { $_ + '=' + (Ver $_) }) -join ' '
$cpHere = [Console]::OutputEncoding.CodePage
"env-check (agent-use tweaks) " + (Get-Date -Format 'yyyy-MM-dd HH:mm') + " " + [TimeZoneInfo]::Local.StandardName
"os: Windows " + $osv + " | user " + $env:USERNAME + " | CODE_ROOT=" + $code
"this process: " + $PSVersionTable.PSVersion + " (" + $PSVersionTable.PSEdition + ") | caller shell process: " + $caller + " | console output cp: " + $cpHere
"harness hints (env var names): " + $(if ($hints.Count) { $hints -join ', ' } else { 'none' })
"powershell 5.1 : '>' => " + $(if ($k51) { $k51 } else { 'probe failed' }) + " | probe ran WITH profiles"
"pwsh 7         : " + $(if ($r7[1]) { $r7[1] } else { 'not found' }) + " | '>' => " + $(if ($k7) { $k7 } else { 'n/a' }) + " | probe ran -NoProfile"
foreach ($i in $info) { 'local: ' + $i }
"tools: " + $tools
"PATH: process len " + $env:Path.Length + " | shim dirs idx0,1 " + $(if ($shimOk) { 'ok' } else { 'MISSING' }) + " | dropped " + $dropped.Count
$what = switch ($k51) { 'utf8-bom' { "5.1 '>' is UTF-8 WITH BOM: fine for logs/scratch" } 'utf16le' { "5.1 '>' is UTF-16LE: do not use it for files" } default { "5.1 '>' behavior: " + $k51 } }
"rules: " + $what + ". pwsh 7 '>' is UTF-8 no BOM. JSON/YAML/scripts/config: file-edit tool or [IO.File]::WriteAllText(path, text, [Text.UTF8Encoding]::new(" + '$false' + ")). Trust this summary; do not re-probe."
if ($bad.Count -eq 0) { "mismatches: none" } else { "mismatches (" + $bad.Count + "):"; $bad | ForEach-Object { "  - " + $_ } }
"elapsed: " + $sw.ElapsedMilliseconds + " ms"
