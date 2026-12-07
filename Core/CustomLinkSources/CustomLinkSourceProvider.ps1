# ==========================================
# STRAWBERRY WINDOWS - CUSTOM LINK SOURCES PROVIDER
# Generic directory listing retrieval and parsing.
# ==========================================

$ErrorActionPreference = "Stop"

function global:ConvertFrom-CustomLinkSourceDirectoryListing {
    param(
        [Parameter(Mandatory = $true)]
        [string]$Html,

        [Parameter(Mandatory = $true)]
        [string]$BaseUrl
    )

    $results = @()
    $seen = @{}

    if ([string]::IsNullOrWhiteSpace($Html)) {
        return @($results)
    }

    $baseUri = $null
    if (-not [System.Uri]::TryCreate($BaseUrl, [System.UriKind]::Absolute, [ref]$baseUri)) {
        throw "Invalid base URL: $BaseUrl"
    }

    $anchorPattern = '(?is)<a\b[^>]*?href\s*=\s*(["''])(.*?)\1'
    $anchorMatches = [regex]::Matches($Html, $anchorPattern)

    foreach ($m in $anchorMatches) {
        $href = [System.Net.WebUtility]::HtmlDecode($m.Groups[2].Value.Trim())

        if ([string]::IsNullOrWhiteSpace($href)) { continue }

        # Skip fragments, queries, navigation, parent dirs
        if ($href.StartsWith("#")) { continue }
        if ($href.StartsWith("?")) { continue }
        if ($href.Contains("?")) { continue }
        if ($href -eq ".." -or $href -eq "../" -or $href -eq "./") { continue }
        if ($href.EndsWith("/")) { continue }

        # Skip unsupported protocols
        if ($href -match '^[a-zA-Z][a-zA-Z0-9+.-]*:') {
            if ($href -notmatch '^https?://') { continue }
        }

        # Decode URL-encoded filename
        $decoded = [System.Uri]::UnescapeDataString($href)
        $leaf = ""
        try { $leaf = Split-Path -Path $decoded -Leaf } catch { $leaf = $decoded }
        if ([string]::IsNullOrWhiteSpace($leaf)) { continue }

        $installerType = $null
        if ($leaf -match '\.exe$') { $installerType = "exe" }
        elseif ($leaf -match '\.msi$') { $installerType = "msi" }
        else { continue }

        # Resolve absolute URL
        $downloadUrl = $null
        if ($href -match '^https?://') {
            $downloadUrl = $href
        }
        else {
            try {
                $absUri = New-Object System.Uri($baseUri, $href)
                $downloadUrl = $absUri.AbsoluteUri
            }
            catch { continue }
        }

        if ([string]::IsNullOrWhiteSpace($downloadUrl)) { continue }

        $dlUri = $null
        if (-not [System.Uri]::TryCreate($downloadUrl, [System.UriKind]::Absolute, [ref]$dlUri)) { continue }
        if ($dlUri.Scheme -ne "http" -and $dlUri.Scheme -ne "https") { continue }

        # Dedupe by download URL (case-insensitive)
        $key = $downloadUrl.ToLowerInvariant()
        if ($seen.ContainsKey($key)) { continue }
        $seen[$key] = $true

        $results += [pscustomobject]@{
            FileName      = $leaf
            DownloadUrl   = $downloadUrl
            InstallerType = $installerType
        }
    }

    return @($results)
}

function global:Get-CustomLinkSourceInstallerLinks {
    param(
        [Parameter(Mandatory = $true)]
        $Source,

        [int]$TimeoutSeconds = 30
    )

    # Accept source object or id
    if ($Source -is [string]) {
        $Source = Get-CustomLinkSourceById -Id $Source
    }

    if ($null -eq $Source) {
        return [pscustomobject]@{
            Success      = $false
            SourceId     = $null
            SourceName   = $null
            Installers   = @()
            ErrorMessage = "Source not found."
        }
    }

    if (-not $Source.Enabled) {
        return [pscustomobject]@{
            Success      = $false
            SourceId     = $Source.Id
            SourceName   = $Source.Name
            Installers   = @()
            ErrorMessage = "Source is disabled; skipped."
        }
    }

    $sourceId = $Source.Id
    $sourceName = $Source.Name
    $baseUrl = $Source.Url

    try {
        $response = Invoke-WebRequest -Uri $baseUrl -UseBasicParsing -TimeoutSec $TimeoutSeconds -ErrorAction Stop
        $html = $response.Content
    }
    catch {
        return [pscustomobject]@{
            Success      = $false
            SourceId     = $sourceId
            SourceName   = $sourceName
            Installers   = @()
            ErrorMessage = "Failed to retrieve listing: $($_.Exception.Message)"
        }
    }

    if ([string]::IsNullOrWhiteSpace($html)) {
        return [pscustomobject]@{
            Success      = $false
            SourceId     = $sourceId
            SourceName   = $sourceName
            Installers   = @()
            ErrorMessage = "Empty response from source."
        }
    }

    if ($html -notmatch '(?is)<a\b') {
        return [pscustomobject]@{
            Success      = $false
            SourceId     = $sourceId
            SourceName   = $sourceName
            Installers   = @()
            ErrorMessage = "Response is not an HTML directory listing."
        }
    }

    try {
        $installers = ConvertFrom-CustomLinkSourceDirectoryListing -Html $html -BaseUrl $baseUrl
    }
    catch {
        return [pscustomobject]@{
            Success      = $false
            SourceId     = $sourceId
            SourceName   = $sourceName
            Installers   = @()
            ErrorMessage = "Failed to parse listing: $($_.Exception.Message)"
        }
    }

    return [pscustomobject]@{
        Success      = $true
        SourceId     = $sourceId
        SourceName   = $sourceName
        Installers   = @($installers)
        ErrorMessage = $null
    }
}

function global:Get-CustomLinkSourcesInstallerLinks {
    param(
        [string]$Path,
        [int]$TimeoutSeconds = 30
    )

    $sources = Get-CustomLinkSources -Path $Path
    $results = @()
    foreach ($src in $sources) {
        $r = Get-CustomLinkSourceInstallerLinks -Source $src -TimeoutSeconds $TimeoutSeconds
        $results += $r
    }
    return @($results)
}
