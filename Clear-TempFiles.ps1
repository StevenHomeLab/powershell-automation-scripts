$LogFolder = "$env:USERPROFILE\Desktop\Maintenance-Logs"
if (-not (Test-Path $LogFolder)) {
    New-Item -Path $LogFolder -ItemType Directory | Out-Null
}

$Timestamp = Get-Date -Format "yyyy-MM-dd_HH-mm-ss"
$TranscriptPath = Join-Path $LogFolder "Cleanup_$Timestamp.txt"

Start-Transcript -Path $TranscriptPath | Out-Null

try {
    Write-Host "===== CLEANUP STARTED =====" -ForegroundColor Cyan

    # Delete temp files from both user and system temp folders
    $tempPaths = @(
        "$env:TEMP",
        "$env:WINDIR\Temp"
    )

    $totalFreedBytes = 0

    foreach ($path in $tempPaths) {
        if (Test-Path $path) {
            Write-Host "Cleaning: $path"

            $items = Get-ChildItem -Path $path -Recurse -Force -ErrorAction SilentlyContinue
            $sizeBefore = ($items | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum

            $items | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue

            if ($sizeBefore) { $totalFreedBytes += $sizeBefore }
        }
        else {
            Write-Host "Path not found, skipping: $path" -ForegroundColor Yellow
        }
    }

    # Empty the Recycle Bin
    Write-Host "Emptying Recycle Bin..."
    try {
        Clear-RecycleBin -Force -ErrorAction Stop
    }
    catch {
        Write-Host "Recycle Bin already empty or inaccessible." -ForegroundColor Yellow
    }

    # Report what we accomplished
    $freedMB = [math]::Round($totalFreedBytes / 1MB, 2)
    Write-Host "Cleanup complete. Approx. temp space freed: $freedMB MB" -ForegroundColor Green
}
finally {
    Stop-Transcript | Out-Null
}