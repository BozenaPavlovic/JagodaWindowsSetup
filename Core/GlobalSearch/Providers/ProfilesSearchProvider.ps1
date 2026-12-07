<#
.SYNOPSIS
    Strawberry Windows - Profiles Search Provider.
    Searches custom profiles and their contained applications for Global Search.
#>

# Load base provider and models
$providerPath = Join-Path $PSScriptRoot "..\Models\GlobalSearchProvider.ps1"
if (Test-Path -LiteralPath $providerPath -PathType Leaf) { . $providerPath }

$queryPath = Join-Path $PSScriptRoot "..\Models\GlobalSearchQuery.ps1"
if (Test-Path -LiteralPath $queryPath -PathType Leaf) { . $queryPath }

$resultPath = Join-Path $PSScriptRoot "..\Models\GlobalSearchResult.ps1"
if (Test-Path -LiteralPath $resultPath -PathType Leaf) { . $resultPath }

# Load Profiles integration
$profilesIntegrationPath = Join-Path $PSScriptRoot "..\..\..\GUI\Integration\Backend\Profiles\ProfilesIntegration.ps1"
if (Test-Path -LiteralPath $profilesIntegrationPath -PathType Leaf) { . $profilesIntegrationPath }

class ProfilesSearchProvider : GlobalSearchProvider {
    ProfilesSearchProvider() : base("Profiles", "Profiles") {}

    [GlobalSearchResult[]]Search([GlobalSearchQuery]$Query) {
        $results = @()

        if ($null -eq $Query -or $Query.IsEmpty()) {
            return $results
        }

        # Check if Get-GuiProfiles function is available
        if (-not (Get-Command Get-GuiProfiles -ErrorAction SilentlyContinue)) {
            return $results
        }

        $profiles = Get-GuiProfiles
        if (-not $profiles) {
            return $results
        }
        # Get-GuiProfiles returns the parsed JSON object with a Profiles property
        if ($profiles.Profiles) {
            $profiles = $profiles.Profiles
        }
        if (-not $profiles -or $profiles.Count -eq 0) {
            return $results
        }

        $searchText = $Query.GetNormalizedText()
        $seenProfileIds = @{}

        foreach ($profile in $profiles) {
            if ($null -eq $profile) { continue }

            $profileId = if ($profile.Id) { [string]$profile.Id } else { "" }
            $profileName = if ($profile.Name) { [string]$profile.Name } else { "" }

            if ([string]::IsNullOrWhiteSpace($profileId)) { continue }
            if ($seenProfileIds.ContainsKey($profileId)) { continue }

            $applications = $profile.Applications
            if (-not $applications) { $applications = @() }

            $bestScore = 0.0
            $matchType = ""
            $matchedAppName = ""

            # 1. Exact profile name match
            if ($profileName.ToLowerInvariant() -eq $searchText) {
                $bestScore = 1.0
                $matchType = "ProfileNameExact"
            }
            # 2. Profile name prefix match
            elseif ($profileName.ToLowerInvariant().StartsWith($searchText)) {
                $bestScore = 0.9
                $matchType = "ProfileNamePrefix"
            }
            # 3. Profile name substring match
            elseif ($profileName.ToLowerInvariant().Contains($searchText)) {
                $bestScore = 0.7
                $matchType = "ProfileNameSubstring"
            }

            # 4. Search within profile applications
            foreach ($app in $applications) {
                if ($null -eq $app) { continue }

                $appName = if ($app.Name) { [string]$app.Name } else { "" }
                if ([string]::IsNullOrWhiteSpace($appName)) { continue }

                $appNameLower = $appName.ToLowerInvariant()
                $appScore = 0.0
                $appMatchType = ""

                # Exact application name match
                if ($appNameLower -eq $searchText) {
                    $appScore = 0.85
                    $appMatchType = "AppNameExact"
                }
                # Application name prefix match
                elseif ($appNameLower.StartsWith($searchText)) {
                    $appScore = 0.8
                    $appMatchType = "AppNamePrefix"
                }
                # Application name substring match
                elseif ($appNameLower.Contains($searchText)) {
                    $appScore = 0.6
                    $appMatchType = "AppNameSubstring"
                }

                if ($appScore -gt $bestScore) {
                    $bestScore = $appScore
                    $matchType = $appMatchType
                    $matchedAppName = $appName
                }
            }

            if ($bestScore -gt 0) {
                $subtitle = "Profile"
                if ($matchedAppName) {
                    $subtitle += " · Contains: $matchedAppName"
                }
                else {
                    $subtitle += " · $($applications.Count) application(s)"
                }

                $metadata = @{
                    ProfileId    = $profileId
                    ProfileName  = $profileName
                    AppCount     = $applications.Count
                    MatchType    = $matchType
                    MatchedApp   = $matchedAppName
                    SourceTypes  = @($applications | ForEach-Object { [string]$_.Source } | Sort-Object -Unique) -join ", "
                }

                # Action: navigate to Profiles view
                $action = {
                    if (Get-Command NavigateTo -ErrorAction SilentlyContinue) {
                        NavigateTo "Profiles"
                    }
                }.GetNewClosure()

                $result = [GlobalSearchResult]::new(
                    "Profiles",
                    $profileId,
                    $profileName,
                    $subtitle,
                    "profiles",
                    $bestScore,
                    $action,
                    $metadata
                )

                $results += $result
                $seenProfileIds[$profileId] = $true
            }
        }

        # Sort by score descending, then by profile name
        return $results | Sort-Object { -$_.Score }, { $_.Title }
    }
}
