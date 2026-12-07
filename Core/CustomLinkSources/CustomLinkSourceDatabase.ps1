# ==========================================
# STRAWBERRY WINDOWS - CUSTOM LINK SOURCES DATABASE
# Generic user-defined download-directory sources.
# ==========================================

$ErrorActionPreference = "Stop"

function global:Get-CustomLinkSourceStorePath {
    param([string]$Path)

    if (-not [string]::IsNullOrWhiteSpace($Path)) { return $Path }

    if (-not $Global:ProjectRoot) {
        $root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
        while ($root -and -not (Test-Path -LiteralPath (Join-Path $root "main.ps1") -PathType Leaf)) {
            $parent = [System.IO.Path]::GetDirectoryName($root)
            if ($parent -eq $root) { $root = $null; break }
            $root = $parent
        }
        if (-not $root) { throw "Could not locate project root." }
        $Global:ProjectRoot = $root
        $Global:DataFolder = Join-Path $root "DATA"
    }

    return (Join-Path $Global:DataFolder "CustomLinkSources\CustomLinks.json")
}

function global:New-EmptyCustomLinkSourceStore {
    return [pscustomobject]@{
        Version = 1
        Sources = @()
    }
}

function global:Initialize-CustomLinkSourceDatabase {
    param([string]$Path)

    $storePath = Get-CustomLinkSourceStorePath -Path $Path
    $dir = Split-Path $storePath -Parent
    if (-not (Test-Path -LiteralPath $dir -PathType Container)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }

    if (-not (Test-Path -LiteralPath $storePath -PathType Leaf)) {
        $empty = New-EmptyCustomLinkSourceStore
        Save-CustomLinkSourceDatabase -Store $empty -Path $storePath | Out-Null
        return $empty
    }

    return (Read-CustomLinkSourceDatabase -Path $storePath)
}

function global:Read-CustomLinkSourceDatabase {
    param([string]$Path)

    $storePath = Get-CustomLinkSourceStorePath -Path $Path
    $dir = Split-Path $storePath -Parent
    if (-not (Test-Path -LiteralPath $dir -PathType Container)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }

    if (-not (Test-Path -LiteralPath $storePath -PathType Leaf)) {
        return (New-EmptyCustomLinkSourceStore)
    }

    $rawText = Get-Content -LiteralPath $storePath -Raw -Encoding UTF8 -ErrorAction Stop
    if ([string]::IsNullOrWhiteSpace($rawText)) {
        return (New-EmptyCustomLinkSourceStore)
    }

    try {
        $data = $rawText | ConvertFrom-Json -ErrorAction Stop
    }
    catch {
        throw "Invalid JSON in custom link sources file '$storePath': $($_.Exception.Message)"
    }

    $version = 1
    if ($null -ne $data -and $data.PSObject.Properties['Version']) {
        $version = [int]$data.Version
    }

    $sources = @()
    $items = $null
    if ($null -ne $data -and $data.PSObject.Properties['Sources']) {
        $items = $data.Sources
    }
    elseif ($data -is [System.Array]) {
        $items = $data
    }

    if ($null -ne $items) {
        foreach ($item in @($items)) {
            $src = ConvertTo-CustomLinkSourceObject -Raw $item
            if ($null -ne $src) { $sources += $src }
        }
    }

    return [pscustomobject]@{
        Version = $version
        Sources = @($sources)
    }
}

function global:ConvertTo-CustomLinkSourceObject {
    param($Raw)

    if ($null -eq $Raw) { return $null }

    $id = ""
    $name = ""
    $url = ""
    $enabled = $true

    if ($Raw.PSObject.Properties['Id']) { $id = [string]$Raw.Id }
    if ($Raw.PSObject.Properties['Name']) { $name = [string]$Raw.Name }
    if ($Raw.PSObject.Properties['Url']) { $url = [string]$Raw.Url }
    if ($Raw.PSObject.Properties['Enabled']) { $enabled = [bool]$Raw.Enabled }

    if ([string]::IsNullOrWhiteSpace($id)) { return $null }
    if ([string]::IsNullOrWhiteSpace($name)) { return $null }

    $uri = $null
    if (-not [System.Uri]::TryCreate($url, [System.UriKind]::Absolute, [ref]$uri)) { return $null }
    if ($uri.Scheme -ne "http" -and $uri.Scheme -ne "https") { return $null }

    return [pscustomobject]@{
        Id      = $id
        Name    = $name.Trim()
        Url     = $url
        Enabled = [bool]$enabled
    }
}

function global:Save-CustomLinkSourceDatabase {
    param(
        [Parameter(Mandatory = $true)]$Store,
        [string]$Path
    )

    $storePath = Get-CustomLinkSourceStorePath -Path $Path
    $dir = Split-Path $storePath -Parent
    if (-not (Test-Path -LiteralPath $dir -PathType Container)) {
        New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }

    $sourcesOut = @()
    foreach ($s in @($Store.Sources)) {
        $sourcesOut += [ordered]@{
            Id      = [string]$s.Id
            Name    = [string]$s.Name
            Url     = [string]$s.Url
            Enabled = [bool]$s.Enabled
        }
    }

    $version = 1
    if ($null -ne $Store -and $Store.PSObject.Properties['Version']) {
        $version = [int]$Store.Version
    }

    $payload = [ordered]@{
        Version = $version
        Sources = @($sourcesOut)
    }

    $json = $payload | ConvertTo-Json -Depth 6

    $temp = "$storePath.tmp"
    try {
        Set-Content -LiteralPath $temp -Value $json -Encoding UTF8 -ErrorAction Stop
        Move-Item -LiteralPath $temp -Destination $storePath -Force -ErrorAction Stop
        return $true
    }
    catch {
        if (Test-Path -LiteralPath $temp) {
            Remove-Item -LiteralPath $temp -Force -ErrorAction SilentlyContinue
        }
        throw "Failed to save custom link sources: $($_.Exception.Message)"
    }
}

function global:Get-CustomLinkSources {
    param([string]$Path)
    $store = Read-CustomLinkSourceDatabase -Path $Path
    return @($store.Sources)
}

function global:Get-CustomLinkSourceById {
    param(
        [Parameter(Mandatory = $true)][string]$Id,
        [string]$Path
    )
    $sources = Get-CustomLinkSources -Path $Path
    foreach ($s in $sources) {
        if ($s.Id -eq $Id) { return $s }
    }
    return $null
}

function global:Add-CustomLinkSource {
    param(
        [Parameter(Mandatory = $true)][string]$Name,
        [Parameter(Mandatory = $true)][string]$Url,
        [bool]$Enabled = $true,
        [string]$Id,
        [string]$Path
    )

    if ([string]::IsNullOrWhiteSpace($Name)) {
        throw "Source name cannot be empty."
    }
    if (-not $Enabled -is [bool]) { $Enabled = [bool]$Enabled }

    $uri = $null
    if (-not [System.Uri]::TryCreate($Url, [System.UriKind]::Absolute, [ref]$uri)) {
        throw "Invalid URL: $Url"
    }
    if ($uri.Scheme -ne "http" -and $uri.Scheme -ne "https") {
        throw "URL must use HTTP or HTTPS: $Url"
    }

    $store = Read-CustomLinkSourceDatabase -Path $Path
    $sources = @($store.Sources)

    if ([string]::IsNullOrWhiteSpace($Id)) {
        $Id = [guid]::NewGuid().ToString()
    }

    foreach ($s in $sources) {
        if ($s.Id -eq $Id) {
            throw "A source with Id '$Id' already exists."
        }
    }

    # Duplicate URL handling: reject if an identical URL already exists.
    foreach ($s in $sources) {
        if ($s.Url -eq $Url) {
            throw "A source with URL '$Url' already exists (Id: $($s.Id))."
        }
    }

    $newSource = [pscustomobject]@{
        Id      = $Id
        Name    = $Name.Trim()
        Url     = $Url
        Enabled = [bool]$Enabled
    }

    $sources += $newSource
    $store.Sources = @($sources)
    Save-CustomLinkSourceDatabase -Store $store -Path $Path | Out-Null

    return $newSource
}

function global:Update-CustomLinkSource {
    param(
        [Parameter(Mandatory = $true)][string]$Id,
        [string]$Name,
        [string]$Url,
        [object]$Enabled,
        [string]$Path
    )

    $store = Read-CustomLinkSourceDatabase -Path $Path
    $sources = @($store.Sources)

    $index = -1
    for ($i = 0; $i -lt $sources.Count; $i++) {
        if ($sources[$i].Id -eq $Id) { $index = $i; break }
    }
    if ($index -lt 0) {
        throw "Source with Id '$Id' not found."
    }

    $current = $sources[$index]

    if ($PSBoundParameters.ContainsKey('Name')) {
        if ([string]::IsNullOrWhiteSpace($Name)) {
            throw "Source name cannot be empty."
        }
        $current.Name = $Name.Trim()
    }

    if ($PSBoundParameters.ContainsKey('Url')) {
        $uri = $null
        if (-not [System.Uri]::TryCreate($Url, [System.UriKind]::Absolute, [ref]$uri)) {
            throw "Invalid URL: $Url"
        }
        if ($uri.Scheme -ne "http" -and $uri.Scheme -ne "https") {
            throw "URL must use HTTP or HTTPS: $Url"
        }
        # Duplicate URL check excluding self
        foreach ($s in $sources) {
            if ($s.Id -ne $Id -and $s.Url -eq $Url) {
                throw "Another source already uses URL '$Url'."
            }
        }
        $current.Url = $Url
    }

    if ($PSBoundParameters.ContainsKey('Enabled')) {
        if ($Enabled -isnot [bool]) {
            throw "Enabled must be a Boolean."
        }
        $current.Enabled = [bool]$Enabled
    }

    $sources[$index] = $current
    $store.Sources = @($sources)
    Save-CustomLinkSourceDatabase -Store $store -Path $Path | Out-Null

    return $current
}

function global:Remove-CustomLinkSource {
    param(
        [Parameter(Mandatory = $true)][string]$Id,
        [string]$Path
    )

    $store = Read-CustomLinkSourceDatabase -Path $Path
    $sources = @($store.Sources)

    $filtered = @($sources | Where-Object { $_.Id -ne $Id })
    if ($filtered.Count -eq $sources.Count) {
        throw "Source with Id '$Id' not found."
    }

    $store.Sources = @($filtered)
    Save-CustomLinkSourceDatabase -Store $store -Path $Path | Out-Null
    return $true
}

function global:Set-CustomLinkSourceEnabled {
    param(
        [Parameter(Mandatory = $true)][string]$Id,
        [Parameter(Mandatory = $true)][bool]$Enabled,
        [string]$Path
    )
    return (Update-CustomLinkSource -Id $Id -Enabled $Enabled -Path $Path)
}
