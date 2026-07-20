[CmdletBinding()]
param(
    [int]$DaysOld = 30
)

$LogFolder = "$env:USERPROFILE\Desktop\Maintenance-Logs"
$LogFile = Join-Path $LogFolder "RecycleBinCleanup-Report.log"

if (-not (Test-Path $LogFolder)) {
    New-Item -Path $LogFolder -ItemType Directory | Out-Null
}

function Write-Log {
    param(
        [string]$Message
    )
    $Timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    "$Timestamp - $Message" | Out-File -FilePath $LogFile -Append
}

function Get-RecycleBinDeletionDate {
    param(
        [Parameter(Mandatory)]
        [string]$IFilePath
    )

    try {
        $bytes = [System.IO.File]::ReadAllBytes($IFilePath)
        $timestampBytes = $bytes[16..23]
        $fileTimeValue = [System.BitConverter]::ToInt64($timestampBytes, 0)
        $deletionDate = [DateTime]::FromFileTime($fileTimeValue)
        return $deletionDate
    }
    catch {
        Write-Warning "Failed to parse `$I file header for $IFilePath : $_"
        return $null
    }
}

$flaggedCount = 0
$keptCount = 0

try {
    $cutoffDate = (Get-Date).AddDays(-$DaysOld)
    Write-Log "Report started. Cutoff date: $cutoffDate (DaysOld=$DaysOld)"

    $sidFolders = Get-ChildItem -Path 'C:\$Recycle.Bin' -Force -ErrorAction Stop |
        Where-Object { $_.Name -like 'S-1-5-21-*' }

    foreach ($folder in $sidFolders) {
        $sidFolder = $folder.FullName
        Write-Log "Checking SID folder: $sidFolder"

        $iFiles = Get-ChildItem -Path $sidFolder -Force -Filter '$I*' -ErrorAction SilentlyContinue

        foreach ($item in $iFiles) {
            $iFile = $item.FullName
            $deletionDate = Get-RecycleBinDeletionDate -IFilePath $iFile

            if ($deletionDate -and $deletionDate -lt $cutoffDate) {
                $rFileName = $item.Name -replace '^\$I', '$R'
                $rFilePath = Join-Path $sidFolder $rFileName

                if (Test-Path $rFilePath) {
                    Write-Log "[WOULD DELETE - paired]: $iFile + $rFilePath"
                } else {
                    Write-Log "[WOULD DELETE - orphaned]: $iFile"
                }
                $flaggedCount++
            } else {
                $keptCount++
            }
        }
    }

    $summary = "Report completed. Flagged for deletion: $flaggedCount | Would keep: $keptCount"
    Write-Output $summary
    Write-Log $summary
}
catch {
    Write-Error "Recycle Bin report failed: $_"
    Write-Log "FAILED - $_"
}