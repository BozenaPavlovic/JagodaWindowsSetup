<#
.SYNOPSIS
    Strawberry Windows - Wallpapers Search Provider.
    Searches wallpaper images for Global Search.
#>

# Load base provider and models
$providerPath = Join-Path $PSScriptRoot "..\Models\GlobalSearchProvider.ps1"
if (Test-Path -LiteralPath $providerPath -PathType Leaf) { . $providerPath }

$queryPath = Join-Path $PSScriptRoot "..\Models\GlobalSearchQuery.ps1"
if (Test-Path -LiteralPath $queryPath -PathType Leaf) { . $queryPath }

$resultPath = Join-Path $PSScriptRoot "..\Models\GlobalSearchResult.ps1"
if (Test-Path -LiteralPath $resultPath -PathType Leaf) { . $resultPath }

# Load Wallpapers integration
$wallpapersIntegrationPath = Join-Path $PSScriptRoot "..\..\..\GUI\Integration\Backend\Wallpapers\WallpapersIntegration.ps1"
if (Test-Path -LiteralPath $wallpapersIntegrationPath -PathType Leaf) { . $wallpapersIntegrationPath }

class WallpapersSearchProvider : GlobalSearchProvider {
    WallpapersSearchProvider() : base("Wallpapers", "Wallpapers") {}

    [GlobalSearchResult[]]Search([GlobalSearchQuery]$Query) {
        $results = @()

        if ($null -eq $Query -or $Query.IsEmpty()) {
            return $results
        }

        # Check if Get-GuiWallpapers function is available
        if (-not (Get-Command Get-GuiWallpapers -ErrorAction SilentlyContinue)) {
            return $results
        }

        $wallpapers = Get-GuiWallpapers
        if (-not $wallpapers -or $wallpapers.Count -eq 0) {
            return $results
        }

        $searchText = $Query.GetNormalizedText()
        $seenPaths = @{}

        foreach ($wallpaper in $wallpapers) {
            if ($null -eq $wallpaper) { continue }

            $fullPath = $wallpaper.FullName
            if ([string]::IsNullOrWhiteSpace($fullPath)) { continue }
            if ($seenPaths.ContainsKey($fullPath)) { continue }

            $fileName = $wallpaper.Name
            $fileNameNoExt = [System.IO.Path]::GetFileNameWithoutExtension($fileName)
            $extension = $wallpaper.Extension

            $fileNameLower = $fileName.ToLowerInvariant()
            $fileNameNoExtLower = $fileNameNoExt.ToLowerInvariant()

            $score = 0.0

            # Exact filename match (with extension)
            if ($fileNameLower -eq $searchText) {
                $score = 1.0
            }
            # Exact filename match (without extension)
            elseif ($fileNameNoExtLower -eq $searchText) {
                $score = 0.95
            }
            # Filename prefix match (with extension)
            elseif ($fileNameLower.StartsWith($searchText)) {
                $score = 0.9
            }
            # Filename prefix match (without extension)
            elseif ($fileNameNoExtLower.StartsWith($searchText)) {
                $score = 0.85
            }
            # Filename substring match (with extension)
            elseif ($fileNameLower.Contains($searchText)) {
                $score = 0.7
            }
            # Filename substring match (without extension)
            elseif ($fileNameNoExtLower.Contains($searchText)) {
                $score = 0.65
            }

            if ($score -gt 0) {
                $subtitle = $fileName
                if ($extension) { $subtitle += " ($extension)" }

                $metadata = @{
                    FullPath     = $fullPath
                    FileName     = $fileName
                    Extension    = $extension
                    Length       = $wallpaper.Length
                    LastWriteTime= $wallpaper.LastWriteTime
                }

                # Action: navigate to Wallpapers view
                $action = {
                    if (Get-Command NavigateTo -ErrorAction SilentlyContinue) {
                        NavigateTo "Wallpapers"
                    }
                }.GetNewClosure()

                $result = [GlobalSearchResult]::new(
                    "Wallpapers",
                    $fullPath,
                    $fileNameNoExt,
                    $subtitle,
                    "wallpapers",
                    $score,
                    $action,
                    $metadata
                )

                $results += $result
                $seenPaths[$fullPath] = $true
            }
        }

        # Sort by score descending, then by title
        return $results | Sort-Object { -$_.Score }, { $_.Title }
    }
}
