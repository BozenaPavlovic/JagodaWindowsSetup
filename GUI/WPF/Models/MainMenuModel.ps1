<#
.SYNOPSIS
    Main Menu Model (WPF).

.DESCRIPTION
    Wraps shared Get-SystemInformation from GUI\Models\MainMenuModel.ps1.
    No backend logic is duplicated here.
#>

# Load shared system information backend from WinForms model
$sharedModelPath = Join-Path `
    (Split-Path -Parent (Split-Path -Parent $PSScriptRoot)) `
    "Models\MainMenuModel.ps1"

if (Test-Path -LiteralPath $sharedModelPath -PathType Leaf) {
    . $sharedModelPath
}
