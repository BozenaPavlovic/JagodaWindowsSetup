# ==========================================
# STRAWBERRY WINDOWS - CUSTOM LINK SOURCES APPLICATION DATABASE
# In-memory store for applications discovered via custom link sources.
# ==========================================

$ErrorActionPreference = "Stop"

if (-not (Get-Variable -Name Global:CustomLinkSourceApplicationDatabase -Scope Global -ErrorAction SilentlyContinue)) {
    $Global:CustomLinkSourceApplicationDatabase = $null
}
if (-not (Get-Variable -Name Global:CustomLinkSourceApplicationDatabaseLoaded -Scope Global -ErrorAction SilentlyContinue)) {
    $Global:CustomLinkSourceApplicationDatabaseLoaded = $false
}

function global:Get-CustomLinkSourceApplicationStableId {
    param(
        [Parameter(Mandatory = $true)][string]$SourceId,
        [Parameter(Mandatory = $true)][string]$DownloadUrl
    )
    $input = "$SourceId|$($DownloadUrl.ToLowerInvariant())"
    $md5 = [System.Security.Cryptography.MD5]::Create()
    try {
        $bytes = [System.Text.Encoding]::UTF8.GetBytes($input)
        $hash = $md5.ComputeHash($bytes)
    }
    finally { $md5.Dispose() }
    $sb = New-Object System.Text.StringBuilder
    foreach ($b in $hash) { [void]$sb.Append($b.ToString("x2")) }
    return $sb.ToString()
}

function global:ConvertTo-CustomLinkSourceApplicationName {
    param([Parameter(Mandatory = $true)][string]$FileName)
    $base = [System.IO.Path]::GetFileNameWithoutExtension($FileName)
    if ([string]::IsNullOrWhiteSpace($base)) { return $FileName }
    # Insert spaces before capital letters (simple heuristic)
    $name = [regex]::Replace($base, '([A-Z])', ' $1')
    $name = $name -replace '[_\-]+', ' '
    $name = ($name -replace '\s+', ' ').Trim()
    if ([string]::IsNullOrWhiteSpace($name)) { return $base }
    return $name
}

function global:New-CustomLinkSourceApplicationObject {
    param(
        [Parameter(Mandatory = $true)][string]$SourceId,
        [string]$SourceName,
        [Parameter(Mandatory = $true)][string]$FileName,
        [Parameter(Mandatory = $true)][string]$DownloadUrl,
        [string]$InstallerType,
        [string]$Name
    )

    if ([string]::IsNullOrWhiteSpace($Name)) {
        $Name = ConvertTo-CustomLinkSourceApplicationName -FileName $FileName
    }

    $id = Get-CustomLinkSourceApplicationStableId -SourceId $SourceId -DownloadUrl $DownloadUrl

    return [pscustomobject]@{
        Id            = $id
        Name          = $Name
        Source        = "CustomLinkSource"
        SourceId      = $SourceId
        SourceName    = $SourceName
        FileName      = $FileName
        DownloadUrl   = $DownloadUrl
        InstallerType = $InstallerType
    }
}

function global:Initialize-CustomLinkSourceApplicationDatabase {
    $Global:CustomLinkSourceApplicationDatabase = @{}
    $Global:CustomLinkSourceApplicationDatabaseLoaded = $true
}

function global:Get-CustomLinkSourceApplications {
    if (-not $Global:CustomLinkSourceApplicationDatabaseLoaded) { return @() }
    return @($Global:CustomLinkSourceApplicationDatabase.Values)
}

function global:Get-CustomLinkSourceApplicationById {
    param([Parameter(Mandatory = $true)][string]$Id)
    if (-not $Global:CustomLinkSourceApplicationDatabaseLoaded) { return $null }
    if ($Global:CustomLinkSourceApplicationDatabase.ContainsKey($Id)) {
        return $Global:CustomLinkSourceApplicationDatabase[$Id]
    }
    return $null
}

function global:Get-CustomLinkSourceApplicationsBySource {
    param([Parameter(Mandatory = $true)][string]$SourceId)
    if (-not $Global:CustomLinkSourceApplicationDatabaseLoaded) { return @() }
    return @($Global:CustomLinkSourceApplicationDatabase.Values | Where-Object { $_.SourceId -eq $SourceId })
}

function global:Set-CustomLinkSourceApplicationDatabase {
    param(
        [Parameter(Mandatory = $true)]
        [AllowEmptyCollection()]
        [object[]]$Applications
    )
    if (-not $Global:CustomLinkSourceApplicationDatabaseLoaded) {
        Initialize-CustomLinkSourceApplicationDatabase
    }
    $newStore = @{}
    foreach ($app in $Applications) {
        if ($null -eq $app) { continue }
        $newStore[$app.Id] = $app
    }
    $Global:CustomLinkSourceApplicationDatabase = $newStore
}

function global:Add-CustomLinkSourceApplication {
    param([Parameter(Mandatory = $true)]$Application)
    if (-not $Global:CustomLinkSourceApplicationDatabaseLoaded) {
        Initialize-CustomLinkSourceApplicationDatabase
    }
    $Global:CustomLinkSourceApplicationDatabase[$Application.Id] = $Application
    return $Application
}

function global:Remove-CustomLinkSourceApplicationsBySource {
    param([Parameter(Mandatory = $true)][string]$SourceId)
    if (-not $Global:CustomLinkSourceApplicationDatabaseLoaded) { return 0 }
    $removed = 0
    $keys = @($Global:CustomLinkSourceApplicationDatabase.Keys)
    foreach ($k in $keys) {
        if ($Global:CustomLinkSourceApplicationDatabase[$k].SourceId -eq $SourceId) {
            $Global:CustomLinkSourceApplicationDatabase.Remove($k) | Out-Null
            $removed++
        }
    }
    return $removed
}

function global:Refresh-CustomLinkSourceApplications {
    param(
        [string]$Path,
        [int]$TimeoutSeconds = 30
    )

    if (-not $Global:CustomLinkSourceApplicationDatabaseLoaded) {
        Initialize-CustomLinkSourceApplicationDatabase
    }

    $results = Get-CustomLinkSourcesInstallerLinks -Path $Path -TimeoutSeconds $TimeoutSeconds

    $added = 0
    $updated = 0
    $removed = 0
    $discovered = 0
    $sourceResults = @()

    foreach ($r in $results) {
        if (-not $r.Success) {
            # preserve existing apps on failure/skip
            $sourceResults += [pscustomobject]@{
                SourceId     = $r.SourceId
                SourceName   = $r.SourceName
                Success      = $r.Success
                Skipped      = ($r.ErrorMessage -match 'disabled')
                Added        = 0
                Updated      = 0
                Removed      = 0
                Count        = 0
                ErrorMessage = $r.ErrorMessage
            }
            continue
        }

        $sourceId = $r.SourceId
        $sourceName = $r.SourceName

        # existing apps for this source
        $existing = @($Global:CustomLinkSourceApplicationDatabase.Values | Where-Object { $_.SourceId -eq $sourceId })
        $existingById = @{}
        foreach ($e in $existing) { $existingById[$e.Id] = $e }

        $newIds = @{}
        $srcAdded = 0
        $srcUpdated = 0
        foreach ($inst in $r.Installers) {
            $discovered++
            $app = New-CustomLinkSourceApplicationObject -SourceId $sourceId -SourceName $sourceName -FileName $inst.FileName -DownloadUrl $inst.DownloadUrl -InstallerType $inst.InstallerType
            $newIds[$app.Id] = $true
            if ($existingById.ContainsKey($app.Id)) {
                # update
                $Global:CustomLinkSourceApplicationDatabase[$app.Id] = $app
                $srcUpdated++
            }
            else {
                $Global:CustomLinkSourceApplicationDatabase[$app.Id] = $app
                $srcAdded++
            }
        }

        # remove outdated for this source (only on success)
        $srcRemoved = 0
        foreach ($e in $existing) {
            if (-not $newIds.ContainsKey($e.Id)) {
                $Global:CustomLinkSourceApplicationDatabase.Remove($e.Id) | Out-Null
                $srcRemoved++
            }
        }

        $added += $srcAdded
        $updated += $srcUpdated
        $removed += $srcRemoved

        $sourceResults += [pscustomobject]@{
            SourceId     = $sourceId
            SourceName   = $sourceName
            Success      = $true
            Skipped      = $false
            Added        = $srcAdded
            Updated      = $srcUpdated
            Removed      = $srcRemoved
            Count        = $r.Installers.Count
            ErrorMessage = $null
        }
    }

    $overallSuccess = $true
    foreach ($sr in $sourceResults) {
        if (-not $sr.Success -and -not $sr.Skipped) { $overallSuccess = $false }
    }

    return [pscustomobject]@{
        Success      = $overallSuccess
        Discovered   = $discovered
        Added        = $added
        Updated      = $updated
        Removed      = $removed
        Total        = (Get-CustomLinkSourceApplications).Count
        Sources      = @($sourceResults)
    }
}

