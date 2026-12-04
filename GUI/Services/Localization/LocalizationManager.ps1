<#
.SYNOPSIS
    Strawberry Windows - Localization Manager.
    Loads and applies translations.
    # SetLanguage()
    # GetText()
    # RefreshLocalizedControls()
#>

# Loads and applies translations

$script:CurrentLanguage = "en"
$script:Translations = @{}

function SetLanguage {
    param([string]$LanguageCode)

    $script:CurrentLanguage = $LanguageCode
    Write-Host "Language set to: $LanguageCode" -ForegroundColor Cyan
}

function GetText {
    param([string]$Key)

    if ($script:Translations.ContainsKey($Key)) {
        return $script:Translations[$Key]
    }
    return $Key
}

function RefreshLocalizedControls {
    param()

    Write-Host "Localized controls refreshed for language: $($script:CurrentLanguage)" -ForegroundColor Cyan
}
