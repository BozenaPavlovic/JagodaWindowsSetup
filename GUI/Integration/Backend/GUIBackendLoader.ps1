# GUI Backend Loader
$script:GuiBackendLoaded = $false
$script:GuiBackendResult = $null

function global:Initialize-GUIBackend {
    if ($script:GuiBackendLoaded) { return $script:GuiBackendResult }
    # resolve project root
    $start = $PSScriptRoot
    $current = $start
    while ($current) {
        if (Test-Path -LiteralPath (Join-Path $current "main.ps1") -PathType Leaf) { break }
        $parent = [System.IO.Path]::GetDirectoryName($current)
        if ($parent -eq $current) { $current = $null; break }
        $current = $parent
    }
    if (-not $current) { throw "Project root not found" }
    $projectRoot = $current

    $loaded = @()
    $errors = @()
    $paths = @(
        "Core\Paths.ps1",
        "Core\CustomLinkSources\CustomLinkSourceDatabase.ps1",
        "Core\CustomLinkSources\CustomLinkSourceProvider.ps1",
        "Core\CustomLinkSources\CustomLinkSourceApplicationDatabase.ps1",
        "Core\CustomLinkSources\CustomLinkSourceInstaller.ps1"
    )
    foreach ($rel in $paths) {
        $full = Join-Path $projectRoot $rel
        try {
            if (Test-Path -LiteralPath $full -PathType Leaf) {
                . $full
                $loaded += $rel
            } else {
                $errors += "Missing: $rel"
            }
        } catch {
            $errors += "Failed $rel : $($_.Exception.Message)"
        }
    }

    # init DBs
    try {
        Initialize-CustomLinkSourceDatabase | Out-Null
        Initialize-CustomLinkSourceApplicationDatabase
    } catch {
        $errors += "DB init: $($_.Exception.Message)"
    }

    $script:GuiBackendLoaded = $true
    $script:GuiBackendResult = [pscustomobject]@{
        Success = ($errors.Count -eq 0)
        ProjectRoot = $projectRoot
        Loaded = $loaded
        Errors = $errors
    }
    return $script:GuiBackendResult
}
