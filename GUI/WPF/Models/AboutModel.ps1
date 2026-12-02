<#
.SYNOPSIS
    About Model (WPF).

.DESCRIPTION
    Provides static application metadata for the About window.
    No backend logic is duplicated here.
#>

function Get-AboutMetadata {
    [PSCustomObject]@{
        AppName     = "Strawberry Windows"
        Subtitle    = "Windows Setup &amp; Configuration Tool"
        Author      = "Bozena Pavlovic"
        Description = "Automates Windows 10/11 application installation via GUI."
        Technology  = "PowerShell 5.1 and WPF"
    }
}
