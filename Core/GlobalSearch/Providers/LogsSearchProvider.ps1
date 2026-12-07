<#
.SYNOPSIS
    Strawberry Windows - Logs Search Provider.
    Searches log files (filename and content) for Global Search.
#>

# Load base provider and models
$providerPath = Join-Path $PSScriptRoot "..\Models\GlobalSearchProvider.ps1"
if (Test-Path -LiteralPath $providerPath -PathType Leaf) { . $providerPath }

$queryPath = Join-Path $PSScriptRoot "..\Models\GlobalSearchQuery.ps1"
if (Test-Path -LiteralPath $queryPath -PathType Leaf) { . $queryPath }

$resultPath = Join-Path $PSScriptRoot "..\Models\GlobalSearchResult.ps1"
if (Test-Path -LiteralPath $resultPath -PathType Leaf) { . $resultPath }

# Load Logs integration
$logsIntegrationPath = Join-Path $PSScriptRoot "..\..\..\GUI\Integration\Backend\Logs\LogsIntegration.ps1"
if (Test-Path -LiteralPath $logsIntegrationPath -PathType Leaf) { . $logsIntegrationPath }

class LogsSearchProvider : GlobalSearchProvider {
    LogsSearchProvider() : base("Logs", "Logs") {}

    [GlobalSearchResult[]]Search([GlobalSearchQuery]$Query) {
        $results = @()

        if ($null -eq $Query -or $Query.IsEmpty()) {
            return $results
        }

        # Check if Get-GuiAvailableLogs function is available
        if (-not (Get-Command Get-GuiAvailableLogs -ErrorAction SilentlyContinue)) {
            return $results
        }

        $logs = Get-GuiAvailableLogs
        if (-not $logs -or $logs.Count -eq 0) {
            return $results
        }

        $searchText = $Query.GetNormalizedText()
        $seenPaths = @{}

        foreach ($log in $logs) {
            if ($null -eq $log) { continue }

            $fullPath = $log.FullName
            if ([string]::IsNullOrWhiteSpace($fullPath)) { continue }
            if ($seenPaths.ContainsKey($fullPath)) { continue }

            $fileName = $log.Name
            $fileNameNoExt = [System.IO.Path]::GetFileNameWithoutExtension($fileName)
            $extension = $log.Extension

            $fileNameLower = $fileName.ToLowerInvariant()
            $fileNameNoExtLower = $fileNameNoExt.ToLowerInvariant()

            $bestScore = 0.0
            $matchType = ""
            $matchedSnippet = ""

            # 1. Filename exact match (with extension)
            if ($fileNameLower -eq $searchText) {
                $bestScore = 1.0
                $matchType = "FilenameExact"
            }
            # 2. Filename exact match (without extension)
            elseif ($fileNameNoExtLower -eq $searchText) {
                $bestScore = 0.95
                $matchType = "FilenameExactNoExt"
            }
            # 3. Filename prefix match
            elseif ($fileNameLower.StartsWith($searchText)) {
                $bestScore = 0.9
                $matchType = "FilenamePrefix"
            }
            # 4. Filename prefix match (without extension)
            elseif ($fileNameNoExtLower.StartsWith($searchText)) {
                $bestScore = 0.85
                $matchType = "FilenamePrefixNoExt"
            }
            # 5. Filename substring match
            elseif ($fileNameLower.Contains($searchText)) {
                $bestScore = 0.7
                $matchType = "FilenameSubstring"
            }
            # 6. Filename substring match (without extension)
            elseif ($fileNameNoExtLower.Contains($searchText)) {
                $bestScore = 0.65
                $matchType = "FilenameSubstringNoExt"
            }

            # 7. Content search (only if Read-GuiLogContents is available)
            # This is a basic implementation - reads file content on each search.
            # For better performance with large logs, consider limiting content search to when explicitly requested.
            if ((Get-Command Read-GuiLogContents -ErrorAction SilentlyContinue)) {
                try {
                    $content = Read-GuiLogContents -LogPath $fullPath
                    if ($content -and $content.Length -gt 0) {
                        $lines = $content -split "`r?`n"
                        $lineMatches = @()
                        foreach ($line in $lines) {
                            if ($line.ToLowerInvariant().Contains($searchText)) {
                                $lineMatches += $line.Trim()
                            }
                        }

                        if ($lineMatches.Count -gt 0) {
                            $contentScore = 0.0
                            $contentMatchType = ""
                            # Content exact line match
                            if ($lineMatches | Where-Object { $_ -eq $searchText }) {
                                $contentScore = 0.6
                                $contentMatchType = "ContentExact"
                            }
                            # Content line prefix match
                            elseif ($lineMatches | Where-Object { $_.StartsWith($searchText) }) {
                                $contentScore = 0.55
                                $contentMatchType = "ContentPrefix"
                            }
                            # Content line substring match
                            else {
                                $contentScore = 0.45
                                $contentMatchType = "ContentSubstring"
                            }

                            if ($contentScore -gt $bestScore) {
                                $bestScore = $contentScore
                                $matchType = $contentMatchType
                            }
                            elseif ($bestScore -eq 0) {
                                $bestScore = $contentScore
                                $matchType = $contentMatchType
                            }

                            # Store first matching line as snippet (truncated)
                            $matchedSnippet = $lineMatches[0]
                            if ($matchedSnippet.Length -gt 120) {
                                $matchedSnippet = $matchedSnippet.Substring(0, 117) + "..."
                            }
                        }
                    }
                }
                catch {
                    # Ignore read errors for this file, continue with filename match only
                }
            }

            if ($bestScore -gt 0) {
                $subtitle = $fileName
                if ($matchedSnippet) {
                    $subtitle += " · $matchedSnippet"
                }

                $metadata = @{
                    FullPath      = $fullPath
                    FileName      = $fileName
                    Extension     = $extension
                    Length        = $log.Length
                    LastWriteTime = $log.LastWriteTime
                    MatchType     = $matchType
                    MatchedSnippet= $matchedSnippet
                }

                # Action: navigate to Logs view
                $action = {
                    if (Get-Command NavigateTo -ErrorAction SilentlyContinue) {
                        NavigateTo "Logs"
                    }
                }.GetNewClosure()

                $result = [GlobalSearchResult]::new(
                    "Logs",
                    $fullPath,
                    $fileNameNoExt,
                    $subtitle,
                    "logs",
                    $bestScore,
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
