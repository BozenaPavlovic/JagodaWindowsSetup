<#
.SYNOPSIS
    Strawberry Windows - Global Search Provider Registry.
    Centralized registry for Global Search providers.
    Stores and retrieves provider instances by section identifier.
#>

# Provider registry storage
$script:GlobalSearchProviderRegistry = @{}

# Register a provider instance
function Register-GlobalSearchProvider {
    param(
        [GlobalSearchProvider]$Provider
    )

    if ($null -eq $Provider) {
        Write-Warning "Cannot register null provider"
        return $false
    }

    if ($Provider -isnot [GlobalSearchProvider]) {
        Write-Warning "Provider must derive from GlobalSearchProvider"
        return $false
    }

    if ([string]::IsNullOrWhiteSpace($Provider.Section)) {
        Write-Warning "Provider section cannot be empty"
        return $false
    }

    if ($script:GlobalSearchProviderRegistry.ContainsKey($Provider.Section)) {
        Write-Host "Provider for section '$($Provider.Section)' already registered, replacing" -ForegroundColor Yellow
    }

    $script:GlobalSearchProviderRegistry[$Provider.Section] = $Provider
    Write-Host "Registered Global Search provider: $($Provider.Section) ($($Provider.Id))" -ForegroundColor Cyan
    return $true
}

# Get a provider by section identifier
function Get-GlobalSearchProvider {
    param([string]$Section)

    if ([string]::IsNullOrWhiteSpace($Section)) {
        return $null
    }

    if ($script:GlobalSearchProviderRegistry.ContainsKey($Section)) {
        return $script:GlobalSearchProviderRegistry[$Section]
    }

    return $null
}

# Check if a provider is registered for a section
function Has-GlobalSearchProvider {
    param([string]$Section)

    if ([string]::IsNullOrWhiteSpace($Section)) {
        return $false
    }

    return $script:GlobalSearchProviderRegistry.ContainsKey($Section)
}

# Get all registered providers
function Get-GlobalSearchProviders {
    return @($script:GlobalSearchProviderRegistry.Values)
}

# Get all registered section identifiers
function Get-GlobalSearchProviderSections {
    return @($script:GlobalSearchProviderRegistry.Keys)
}

# Get the count of registered providers
function Get-GlobalSearchProviderCount {
    return $script:GlobalSearchProviderRegistry.Count
}

# Unregister a provider by section
function Unregister-GlobalSearchProvider {
    param([string]$Section)

    if ([string]::IsNullOrWhiteSpace($Section)) {
        return $false
    }

    if ($script:GlobalSearchProviderRegistry.ContainsKey($Section)) {
        $script:GlobalSearchProviderRegistry.Remove($Section)
        Write-Host "Unregistered Global Search provider: $Section" -ForegroundColor Cyan
        return $true
    }

    return $false
}

# Clear all registered providers
function Clear-GlobalSearchProviderRegistry {
    $script:GlobalSearchProviderRegistry.Clear()
    Write-Host "Cleared Global Search provider registry" -ForegroundColor Cyan
}