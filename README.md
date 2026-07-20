# PowerShell Automation Scripts

A collection of PowerShell scripts for Windows endpoint maintenance, built to move common IT support tasks from manual, repetitive work to logged, repeatable automation.

## Background

While setting up a new system, I noticed a few machines running slower than expected. Digging into it, the root cause was accumulated temp files - the kind of issue that builds up silently over months and rarely gets flagged until performance is already visibly affected.

Rather than fixing it once and moving on, I built it into a proper process: a script for personal use, with logging and error handling designed to be trustworthy even when run unattended - the same standard I'd want applied across a fleet of managed devices.

## Approach

These scripts follow ITIL/ITSM principles rather than being one-off fixes:

- **Proactive Problem Management** — addressing root causes before they generate support tickets, not just reacting to symptoms
- **Logged, auditable output** — every run produces a timestamped transcript, so "did this actually work" is never a guess
- **Resilient error handling** — scripts are built to continue past expected failures (e.g. a locked file) rather than halting entirely, since unattended automation has to tolerate partial failure gracefully
- **Tested before scaled** — designed and validated on a single machine first, with a clear path to fleet deployment via RMM tooling

## Scripts

### `Clear-TempFiles.ps1`
Clears user and system temp folders, empties the Recycle Bin, and logs a timestamped report of space freed. Designed for manual, on-demand use on a single machine.

**Usage:**
```powershell
.\Clear-TempFiles.ps1
```

Logs are saved to `Desktop\Maintenance-Logs\` with a timestamped filename per run.



### `Clear-RecycleBin-AllUsers-ReportOnly.ps1` / `Clear-RecycleBin-AllUsers.ps1`
Cleans stale Recycle Bin items across every user profile on a machine, not just the
signed-in user. Rather than relying on `Clear-RecycleBin` (which has no age filtering),
these scripts read the true deletion timestamp straight out of each item's `$I` metadata
record — a Windows FILETIME value parsed directly from the binary header — and act on
anything older than a configurable threshold.

Split into two scripts by purpose rather than a flag, so there's nothing to forget:
the report-only script performs zero filesystem writes; the live script performs the
actual deletion.

**Usage:**
```powershell
# Preview what would be deleted — always run first
.\Clear-RecycleBin-AllUsers-ReportOnly.ps1

# Delete items older than 30 days (default)
.\Clear-RecycleBin-AllUsers.ps1

# Custom retention window
.\Clear-RecycleBin-AllUsers.ps1 -DaysOld 7
```
Requires an elevated (Run as Administrator) session — reading or deleting another
user's Recycle Bin contents requires rights a standard session doesn't have.

Logs are saved to `Desktop\Maintenance-Logs\` with a timestamped entry per run.


## Sample Output

```
===== CLEANUP STARTED =====
Cleaning: C:\Users\Example\AppData\Local\Temp
Cleaning: C:\Windows\Temp
Emptying Recycle Bin...
Cleanup complete. Approx. temp space freed: 482.15 MB
```

```
2026-07-15 11:23:25 - Cleanup started. Cutoff date: 06/15/2026 (DaysOld=30)
2026-07-15 11:23:25 - Checking SID folder: C:\$Recycle.Bin\S-1-5-21-...-1002
2026-07-15 11:23:25 - DELETED (paired): $I372M62.png + $R372M62.png
2026-07-15 11:23:25 - Cleanup completed. Deleted (paired): 4 | Deleted (orphaned): 0 | Kept: 0 | Failed: 0
```

## Requirements

- Windows PowerShell 5.1 or PowerShell 7+
- Local execution policy allowing script execution (`Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`)

## About

Built as part of an ongoing homelab and IT skills development project, with a focus on the automation and monitoring practices relevant to enterprise and OT/IT security environments.

## License

MIT — see [LICENSE](LICENSE) for details.
