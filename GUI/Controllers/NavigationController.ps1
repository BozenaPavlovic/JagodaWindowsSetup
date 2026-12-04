<#
.SYNOPSIS
    Strawberry Windows - Navigation Controller.
    Handles navigation between sections.
    # NavigateTo()
    # GoBack()
#>

# Handles navigation between sections

$script:NavigationHistory = @()

function NavigateTo {
    param([string]$ViewName)

    $script:NavigationHistory += $ViewName
    Write-Host "Navigated to: $ViewName" -ForegroundColor Cyan
}

function GoBack {
    param()

    if ($script:NavigationHistory.Count -gt 1) {
        $script:NavigationHistory = $script:NavigationHistory[0..($script:NavigationHistory.Count - 2)]
        Write-Host "Went back to: $($script:NavigationHistory[-1])" -ForegroundColor Cyan
    }
}
