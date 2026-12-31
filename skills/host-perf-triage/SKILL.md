---
name: host-perf-triage
description: >-
  Use when diagnosing system freeze, audio stutter, low FPS, desktop lag with
  free RAM, runaway powershell or orphaned shell, high kernel CPU, privileged
  time spike, Electron/Chromium GPU software fallback, --disable-gpu-compositing,
  WARP rendering, DWM high CPU, daemon handle leak, MsMpEng Defender scan storm,
  or host performance triage.
---

# Host performance triage

Diagnose desktop freezes, audio stutter, and single-digit FPS **when RAM is still available**. Read-only probes first; terminate only verified orphaned agent shells. Portable rule: `general/agent-host-performance.md`.

## 5 high-signal checks

Run the platform block in **one** headless command.

### Windows (PowerShell)

```powershell
# 1) System kernel/scheduler snapshot
$counters = @(
  '\Processor(_Total)\% Processor Time',
  '\Processor(_Total)\% Privileged Time',
  '\Processor(_Total)\% DPC Time',
  '\Processor(_Total)\% Interrupt Time',
  '\System\Context Switches/sec',
  '\Memory\Available MBytes',
  '\Memory\Page Faults/sec',
  '\Memory\Pool Nonpaged Bytes',
  '\Process(_Total)\Handle Count'
)
(Get-Counter $counters -SampleInterval 1 -MaxSamples 2 -ErrorAction SilentlyContinue).CounterSamples |
  Group-Object Path | ForEach-Object {
    [PSCustomObject]@{
      Counter = ($_.Name -replace '^\\\\[^\\]+','')
      Avg = [math]::Round(($_.Group.CookedValue | Measure-Object -Average).Average, 2)
    }
  } | Format-Table -AutoSize

# 2) Live 2-second CPU% + Kernel% delta + handle count
$p1 = @{}
Get-Process | ForEach-Object {
  $p1[$_.Id] = [pscustomobject]@{
    CPU = $_.TotalProcessorTime.TotalMilliseconds
    Priv = $_.PrivilegedProcessorTime.TotalMilliseconds
  }
}
Start-Sleep -Seconds 2
Get-Process | ForEach-Object {
  if ($p1.ContainsKey($_.Id)) {
    $dTot = $_.TotalProcessorTime.TotalMilliseconds - $p1[$_.Id].CPU
    $dPriv = $_.PrivilegedProcessorTime.TotalMilliseconds - $p1[$_.Id].Priv
    if ($dTot -gt 20 -or $_.HandleCount -gt 10000) {
      [pscustomobject]@{
        PID = $_.Id
        Name = $_.Name
        CpuPct_1Core = [math]::Round($dTot / 20.0, 1)
        KernelPct_1Core = [math]::Round($dPriv / 20.0, 1)
        Handles = $_.HandleCount
        WS_MB = [math]::Round($_.WorkingSet64 / 1MB, 0)
      }
    }
  }
} | Sort-Object CpuPct_1Core -Descending | Select-Object -First 20 | Format-Table -AutoSize

# 3) Suspect GPU fallback / orphaned shell command lines
Get-CimInstance Win32_Process |
  Where-Object {
    $_.CommandLine -match '--type=gpu-process|--disable-gpu-compositing|--gpu-recent-crash-count' -or
    $_.Name -match '^(powershell|pwsh|bash|sh|node|bun)\.exe$'
  } |
  Select-Object ProcessId, ParentProcessId, Name, CreationDate, HandleCount,
    @{N='Cmd';E={ if ($_.CommandLine.Length -gt 180) { $_.CommandLine.Substring(0,180)+'...' } else { $_.CommandLine } }} |
  Sort-Object Name, CreationDate | Format-Table -AutoSize

# 4) GPU engine utilization by PID + adapter LUID (mismatch vs dwm => WARP/software fallback)
(Get-Counter '\GPU Engine(*)\Utilization Percentage' -ErrorAction SilentlyContinue).CounterSamples |
  Where-Object { $_.CookedValue -gt 0.5 } |
  Sort-Object CookedValue -Descending |
  Select-Object -First 15 InstanceName, @{N='Pct';E={[math]::Round($_.CookedValue,1)}} |
  Format-Table -AutoSize
```

### POSIX (Linux / macOS)

```bash
# 1) Top CPU processes + command lines
ps -eo pid,ppid,pcpu,pmem,etime,comm,args --sort=-pcpu | head -n 25 2>/dev/null || \
  ps -axo pid,ppid,pcpu,pmem,etime,comm,args -r | head -n 25

# 2) Check fd counts for handle leaks on long-running daemons (Linux)
for p in /proc/[0-9]*; do
  [ -d "$p/fd" ] || continue
  c=$(ls -1 "$p/fd" 2>/dev/null | wc -l)
  [ "$c" -gt 1000 ] && echo "$c  $(basename "$p")  $(cat "$p/comm" 2>/dev/null)"
done | sort -rn | head -n 15
```

## What to look for

| Symptom | Culprit pattern | Remediation |
| --- | --- | --- |
| High `% Privileged Time` + audio stutter | Orphaned shells (`powershell`, `bash`, `node`) spinning near 90–100% of a core in kernel mode with old `CreationDate` and 0 child processes | Verify PID + `CreationDate` + `ParentProcessId` + 0 children, then kill those verified orphans and re-sample CPU/kernel % |
| <=2 FPS, high `dwm` CPU, high page faults | Electron/Chromium `--type=gpu-process` running on a different adapter LUID than `dwm` (WARP software fallback) or renderer with `--disable-gpu-compositing` / `--gpu-recent-crash-count` | Report exact PIDs and flags; recommend restarting the affected app to re-acquire hardware GPU acceleration |
| Rising non-paged pool / sluggish OS | Long-running daemon with `HandleCount > 10,000` (climbing over a 60s re-check) | Report PID, exe path, handle count, and growth rate; recommend restart and fixing the leak in source |
| Burst lag on builds/scripts | Antivirus (`MsMpEng` CPU + `IO_Other/s`) scanning rapid CLI/script spawns | Batch commands, prefer `bun run` over repeated `npx`, recommend Dev Drive / trusted exclusions |
| Steady GPU/kernel background load | Screen recorders, overlays, or busy tray docks | Report exact CPU/kernel/GPU % so the user decides whether to close or pause them |

## Safe remediation rules

- **Always verify** `ProcessId`, `Name`, `ParentProcessId`, `CreationDate`, and child-process count before terminating an orphaned agent shell.
- **Never** blindly kill the user's active IDE, browser, background daemons, recorders, or unrelated processes — report them and let the user restart or approve.
- **Re-sample after cleanup** (wait ~3 seconds, measure CPU % and `% Privileged Time`) to confirm recovery.
- **Watch for PS 5.1 pipeline hangs:** avoid piping native CLIs into `Select-Object -First N` in Windows PowerShell 5.1 (`general/agent-host-performance.md`).

## Related

- `general/agent-host-performance.md` — preventive host performance rules
- `general/js-script-runner.md` — `bun run` for one-off JS/TS scripts
- `general/silent-test-shells.md` — headless execution and GUI test cleanup
