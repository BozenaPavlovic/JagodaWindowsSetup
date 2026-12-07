<#
.SYNOPSIS
    Strawberry Windows - Global Search Service.
    Coordinates Global Search providers and executes searches against the active section.
#>

# Load models
$providerModelPath = Join-Path $PSScriptRoot "Models\\GlobalSearchProvider.ps1"
if (Test-Path -LiteralPath $providerModelPath -PathType Leaf) { . $providerModelPath }

$queryModelPath = Join-Path $PSScriptRoot "Models\\GlobalSearchQuery.ps1"
if (Test-Path -LiteralPath $queryModelPath -PathType Leaf) { . $queryModelPath }

$resultModelPath = Join-Path $PSScriptRoot "Models\\GlobalSearchResult.ps1"
if (Test-Path -LiteralPath $resultModelPath -PathType Leaf) { . $resultModelPath }

# Load registry
$registryPath = Join-Path $PSScriptRoot "GlobalSearchProviderRegistry.ps1"
if (Test-Path -LiteralPath $registryPath -PathType Leaf) { . $registryPath }

# Load providers
$appsProviderPath = Join-Path $PSScriptRoot "Providers\AppsSearchProvider.ps1"
if (Test-Path -LiteralPath $appsProviderPath -PathType Leaf) { . $appsProviderPath }

$profilesProviderPath = Join-Path $PSScriptRoot "Providers\ProfilesSearchProvider.ps1"
if (Test-Path -LiteralPath $profilesProviderPath -PathType Leaf) { . $profilesProviderPath }

$wallpapersProviderPath = Join-Path $PSScriptRoot "Providers\WallpapersSearchProvider.ps1"
if (Test-Path -LiteralPath $wallpapersProviderPath -PathType Leaf) { . $wallpapersProviderPath }

$logsProviderPath = Join-Path $PSScriptRoot "Providers\LogsSearchProvider.ps1"
if (Test-Path -LiteralPath $logsProviderPath -PathType Leaf) { . $logsProviderPath }

$settingsProviderPath = Join-Path $PSScriptRoot "Providers\SettingsSearchProvider.ps1"
if (Test-Path -LiteralPath $settingsProviderPath -PathType Leaf) { . $settingsProviderPath }

# Load required integrations for providers
$appsIntegrationPath = Join-Path $PSScriptRoot "..\..\GUI\Integration\Backend\\Apps\AppsIntegration.ps1"
if (Test-Path -LiteralPath $appsIntegrationPath -PathType Leaf) { . $appsIntegrationPath }

# Load ProgramDatabase for Apps provider
$programDatabasePath = Join-Path $PSScriptRoot "..\..\..\DATABASE\ProgramDatabase.ps1"
if (Test-Path -LiteralPath $programDatabasePath -PathType Leaf) { . $programDatabasePath }

$profilesIntegrationPath = Join-Path $PSScriptRoot "..\..\GUI\Integration\Backend\\Profiles\ProfilesIntegration.ps1"
if (Test-Path -LiteralPath $profilesIntegrationPath -PathType Leaf) { . $profilesIntegrationPath }

$wallpapersIntegrationPath = Join-Path $PSScriptRoot "..\..\GUI\Integration\Backend\\Wallpapers\WallpapersIntegration.ps1"
if (Test-Path -LiteralPath $wallpapersIntegrationPath -PathType Leaf) { . $wallpapersIntegrationPath }

$logsIntegrationPath = Join-Path $PSScriptRoot "..\..\GUI\Integration\Backend\\Logs\LogsIntegration.ps1"
if (Test-Path -LiteralPath $logsIntegrationPath -PathType Leaf) { . $logsIntegrationPath }

$settingsManagerPath = Join-Path $PSScriptRoot "..\..\GUI\Services\Settings\\SettingsManager.ps1"
if (Test-Path -LiteralPath $settingsManagerPath -PathType Leaf) { . $settingsManagerPath }

$featureManagerPath = Join-Path $PSScriptRoot "..\..\GUI\Services\Settings\\FeatureManager.ps1"
if (Test-Path -LiteralPath $featureManagerPath -PathType Leaf) { . $featureManagerPath }

# Service state
$script:GlobalSearchServiceInitialized = $false
$script:GlobalSearchServiceInitializedProviders = @{}

# Initialize the Global Search Service and register all providers
function Initialize-GlobalSearchService {
    Write-Host "Initializing Global Search Service..." -ForegroundColor Cyan

    $providerSpecs = @(
        @{ Key = "Apps";       Section = "Apps";       Type = "AppsSearchProvider" }
        @{ Key = "Profiles";   Section = "Profiles";   Type = "ProfilesSearchProvider" }
        @{ Key = "Wallpapers"; Section = "Wallpapers"; Type = "WallpapersSearchProvider" }
        @{ Key = "Logs";       Section = "Logs";       Type = "LogsSearchProvider" }
        @{ Key = "Settings";   Section = "Settings";   Type = "SettingsSearchProvider" }
    )

    $success = $true

    foreach ($spec in $providerSpecs) {
        $key = $spec.Key
        $section = $spec.Section
        $typeName = $spec.Type

        $existing = $null
        if ($script:GlobalSearchServiceInitializedProviders.ContainsKey($key)) {
            $existing = $script:GlobalSearchServiceInitializedProviders[$key]
        }

        $registryProvider = Get-GlobalSearchProvider -Section $section

        if ($null -ne $registryProvider) {
            if ($null -eq $existing -or $existing -ne $registryProvider) {
                $script:GlobalSearchServiceInitializedProviders[$key] = $registryProvider
            }
            continue
        }

        $provider = $existing
        if ($null -eq $provider) {
            try {
                $provider = New-Object $typeName
            }
            catch {
                Write-Warning "Failed to create $typeName`: $($_.Exception.Message)"
                $success = $false
                continue
            }
        }

        if (Register-GlobalSearchProvider -Provider $provider) {
            $script:GlobalSearchServiceInitializedProviders[$key] = $provider
        }
        else {
            $success = $false
        }
    }

    $allPresent = $true
    foreach ($spec in $providerSpecs) {
        if (-not (Has-GlobalSearchProvider -Section $spec.Section)) {
            $allPresent = $false
            break
        }
    }

    if ($allPresent) {
        $script:GlobalSearchServiceInitialized = $true
        Write-Host "Global Search Service initialized with $($script:GlobalSearchServiceInitializedProviders.Count) providers" -ForegroundColor Cyan
    }
    else {
        $script:GlobalSearchServiceInitialized = $false
        Write-Warning "Global Search Service initialized with errors, some providers may be unavailable"
    }

    return $success
}

# Check if service is initialized
function Is-GlobalSearchServiceInitialized {
    return $script:GlobalSearchServiceInitialized
}

# Execute a search query against the active section's provider
function Search-GlobalSearch {
    param(
        [GlobalSearchQuery]$Query
    )

    $results = @()

    if ($null -eq $Query) {
        Write-Host "Search-GlobalSearch: Query is null" -ForegroundColor Yellow
        return $results
    }

    if ($Query.IsEmpty()) {
        return $results
    }

    if (-not $script:GlobalSearchServiceInitialized) {
        Write-Warning "Global Search Service not initialized, attempting lazy initialization"
        Initialize-GlobalSearchService
    }

    $section = $Query.Section
    if ([string]::IsNullOrWhiteSpace($section)) {
        Write-Host "Search-GlobalSearch: Query section is empty" -ForegroundColor Yellow
        return $results
    }

    $provider = Get-GlobalSearchProvider -Section $section
    if ($null -eq $provider) {
        Write-Host "Search-GlobalSearch: No provider registered for section '$section'" -ForegroundColor Yellow
        return $results
    }

    try {
        $results = $provider.Search($Query)
        if ($results -and $results.Count -gt 0) {
            Write-Host "Search-GlobalSearch: Found $($results.Count) results for '$($Query.Text)' in section '$section'" -ForegroundColor Cyan
        }
        else {
            Write-Host "Search-GlobalSearch: No results for '$($Query.Text)' in section '$section'" -ForegroundColor Gray
        }
    }
    catch {
        Write-Warning "Search-GlobalSearch: Provider for section '$section' threw exception: $($_.Exception.Message)"
        $results = @()
    }

    return $results
}

# Get the provider for a specific section
function Get-GlobalSearchServiceProvider {
    param([string]$Section)

    return Get-GlobalSearchProvider -Section $Section
}

# Get all registered providers
function Get-GlobalSearchServiceProviders {
    return Get-GlobalSearchProviders
}

# Get all registered sections
function Get-GlobalSearchServiceSections {
    return Get-GlobalSearchProviderSections
}

# Check if a provider exists for a section
function Has-GlobalSearchServiceProvider {
    param([string]$Section)

    return Has-GlobalSearchProvider -Section $Section
}

# Get the count of registered providers
function Get-GlobalSearchServiceProviderCount {
    return Get-GlobalSearchProviderCount
}
