<#
.SYNOPSIS
    Strawberry Windows - Apps Search Provider.
    Searches the application database for Global Search.
#>

# Load base provider and models
$providerPath = Join-Path $PSScriptRoot "..\Models\GlobalSearchProvider.ps1"
if (Test-Path -LiteralPath $providerPath -PathType Leaf) { . $providerPath }

$queryPath = Join-Path $PSScriptRoot "..\Models\GlobalSearchQuery.ps1"
if (Test-Path -LiteralPath $queryPath -PathType Leaf) { . $queryPath }

$resultPath = Join-Path $PSScriptRoot "..\Models\GlobalSearchResult.ps1"
if (Test-Path -LiteralPath $resultPath -PathType Leaf) { . $resultPath }

# Load Apps integration
$appsIntegrationPath = Join-Path $PSScriptRoot "..\..\..\GUI\Integration\Backend\Apps\AppsIntegration.ps1"
if (Test-Path -LiteralPath $appsIntegrationPath -PathType Leaf) { . $appsIntegrationPath }

class AppsSearchProvider : GlobalSearchProvider {
    AppsSearchProvider() : base("Apps", "Apps") {}

    [GlobalSearchResult[]]Search([GlobalSearchQuery]$Query) {
        $results = @()

        if ($null -eq $Query -or $Query.IsEmpty()) {
            return $results
        }

        $apps = Get-GuiApps
        if (-not $apps -or $apps.Count -eq 0) {
            return $results
        }

        $searchText = $Query.GetNormalizedText()

        foreach ($app in $apps) {
            if ($null -eq $app) { continue }

            $name = if ($app.Name) { [string]$app.Name } else { "" }
            $category = if ($app.Category) { [string]$app.Category } else { "" }
            $match = if ($app.Match) { [string]$app.Match } else { "" }
            $publisher = if ($app.Publisher) { [string]$app.Publisher } else { "" }
            $wingetId = if ($app.WingetID) { [string]$app.WingetID } else { "" }
            $number = if ($app.Number) { [string]$app.Number } else { "" }

            $nameLower = $name.ToLowerInvariant()
            $categoryLower = $category.ToLowerInvariant()
            $matchLower = $match.ToLowerInvariant()
            $publisherLower = $publisher.ToLowerInvariant()

            $score = 0.0

            # Exact name match
            if ($nameLower -eq $searchText) {
                $score = 1.0
            }
            # Prefix match on name
            elseif ($nameLower.StartsWith($searchText)) {
                $score = 0.9
            }
            # Prefix match on match field
            elseif ($matchLower.StartsWith($searchText)) {
                $score = 0.85
            }
            # Substring match on name
            elseif ($nameLower.Contains($searchText)) {
                $score = 0.7
            }
            # Substring match on match field
            elseif ($matchLower.Contains($searchText)) {
                $score = 0.65
            }
            # Category prefix match
            elseif ($categoryLower.StartsWith($searchText)) {
                $score = 0.6
            }
            # Category substring match
            elseif ($categoryLower.Contains($searchText)) {
                $score = 0.5
            }
            # Publisher substring match
            elseif ($publisherLower.Contains($searchText)) {
                $score = 0.4
            }
            # WingetID match
            elseif ($wingetId -and $wingetId.ToLowerInvariant().Contains($searchText)) {
                $score = 0.35
            }

            if ($score -gt 0) {
                $subtitle = $category
                if ($publisher -and $publisher -ne $category) {
                    $subtitle += " · $publisher"
                }

                $metadata = @{
                    Number     = $number
                    Category   = $category
                    Match      = $match
                    Publisher  = $publisher
                    WingetID   = $wingetId
                    Type       = if ($app.Type) { [string]$app.Type } else { "" }
                    File       = if ($app.File) { [string]$app.File } else { "" }
                }

                # Action: navigate to Apps view and potentially highlight/select the app
                $action = {
                    param($AppNumber)
                    if (Get-Command NavigateTo -ErrorAction SilentlyContinue) {
                        NavigateTo "Apps"
                    }
                    # The Apps view can handle selection by Number if implemented
                }.GetNewClosure()

                $result = [GlobalSearchResult]::new(
                    "Apps",
                    $number,
                    $name,
                    $subtitle,
                    "apps",
                    $score,
                    $action,
                    $metadata
                )

                $results += $result
            }
        }

        # Sort by score descending, then by name
        return $results | Sort-Object { -$_.Score }, { $_.Title }
    }
}
