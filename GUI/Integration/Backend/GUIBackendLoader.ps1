# GUI Backend Loader
# Centralized loader for all Strawberry Windows core backend modules.
# Mirrors the old TempOldGUI LoadInstallerBackend.ps1 pattern:
#   Logging -> ProgramDatabase -> InstallerHelpers -> Installers/Programs -> ThemeCatalog/ThemeManager
#
# Called once from GUI\Core\Application\GUIApplication.ps1 during Initialize-GUIApplication.

$script:GuiBackendLoaded = $false
$script:GuiBackendResult = $null

function global:Initialize-GUIBackend {
    if ($script:GuiBackendLoaded) { return $script:GuiBackendResult }

    # Resolve project root by walking up from GUI\Integration\Backend to find main.ps1
    $start = $PSScriptRoot
    $current = $start
    while ($current) {
        if (Test-Path -LiteralPath (Join-Path $current "main.ps1") -PathType Leaf) { break }
        $parent = [System.IO.Path]::GetDirectoryName($current)
        if ($parent -eq $current) { $current = $null; break }
        $current = $parent
    }
    if (-not $current) { throw "Project root not found (main.ps1 not found above $start)" }
    $projectRoot = $current

    $loaded = @()
    $errors = @()

    # Core backend modules (same set as old LoadInstallerBackend.ps1)
    $paths = @(
        "Core\Logging.ps1",
        "Core\ProgramDatabase.ps1",
        "Core\InstallerHelpers.ps1",
        "Core\Installers\Programs.ps1",
        "Core\ThemeCatalog\ThemeManager.ps1",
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

    # Initialize theme backend
    try {
        if (Get-Command Initialize-ThemeBackend -ErrorAction SilentlyContinue) {
            Initialize-ThemeBackend | Out-Null
        }
    } catch {
        $errors += "ThemeBackend init: $($_.Exception.Message)"
    }

    # Initialize custom link source database
    try {
        if (Get-Command Initialize-CustomLinkSourceDatabase -ErrorAction SilentlyContinue) {
            Initialize-CustomLinkSourceDatabase | Out-Null
        }
        if (Get-Command Initialize-CustomLinkSourceApplicationDatabase -ErrorAction SilentlyContinue) {
            Initialize-CustomLinkSourceApplicationDatabase | Out-Null
        }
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
