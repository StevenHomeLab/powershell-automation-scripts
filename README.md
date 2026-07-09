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

## Sample Output

```
===== CLEANUP STARTED =====
Cleaning: C:\Users\Example\AppData\Local\Temp
Cleaning: C:\Windows\Temp
Emptying Recycle Bin...
Cleanup complete. Approx. temp space freed: 482.15 MB
```

## Requirements

- Windows PowerShell 5.1 or PowerShell 7+
- Local execution policy allowing script execution (`Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`)

## About

Built as part of an ongoing homelab and IT skills development project, with a focus on the automation and monitoring practices relevant to enterprise and OT/IT security environments.

## License

MIT — see [LICENSE](LICENSE) for details.
