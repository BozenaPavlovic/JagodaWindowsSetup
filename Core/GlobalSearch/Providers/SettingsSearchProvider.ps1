<#
.SYNOPSIS
    Strawberry Windows - Settings Search Provider.
    Searches application settings and features for Global Search.
#>

# Load base provider and models
$providerPath = Join-Path $PSScriptRoot "..\Models\GlobalSearchProvider.ps1"
if (Test-Path -LiteralPath $providerPath -PathType Leaf) { . $providerPath }

$queryPath = Join-Path $PSScriptRoot "..\Models\GlobalSearchQuery.ps1"
if (Test-Path -LiteralPath $queryPath -PathType Leaf) { . $queryPath }

$resultPath = Join-Path $PSScriptRoot "..\Models\GlobalSearchResult.ps1"
if (Test-Path -LiteralPath $resultPath -PathType Leaf) { . $resultPath }

# Load Settings services
$settingsManagerPath = Join-Path $PSScriptRoot "..\..\..\Services\Settings\SettingsManager.ps1"
if (Test-Path -LiteralPath $settingsManagerPath -PathType Leaf) { . $settingsManagerPath }

$featureManagerPath = Join-Path $PSScriptRoot "..\..\..\Services\Settings\FeatureManager.ps1"
if (Test-Path -LiteralPath $featureManagerPath -PathType Leaf) { . $featureManagerPath }

class SettingsSearchProvider : GlobalSearchProvider {
    SettingsSearchProvider() : base("Settings", "Settings") {}

    [GlobalSearchResult[]]Search([GlobalSearchQuery]$Query) {
        $results = @()

        if ($null -eq $Query -or $Query.IsEmpty()) {
            return $results
        }

        $searchText = $Query.GetNormalizedText()
        $seenIds = @{}

        # Define searchable settings with their user-facing labels, descriptions, and categories
        $settingsList = @(
            @{
                Id          = "Settings.Language"
                Title       = "Language"
                Subtitle    = "Application display language"
                Category    = "General"
                Keywords    = @("language", "lang", "locale", "translation", "english", "hrvatski")
            }
            @{
                Id          = "Settings.BaseTheme"
                Title       = "Theme"
                Subtitle    = "Light, Dark or System theme"
                Category    = "Application Theme"
                Keywords    = @("theme", "dark", "light", "system", "appearance", "mode")
            }
            @{
                Id          = "Settings.AccentColor"
                Title       = "Accent Color"
                Subtitle    = "Application accent colour"
                Category    = "Application Theme"
                Keywords    = @("accent", "color", "colour", "pink", "custom")
            }
            @{
                Id          = "Settings.EnableAnimations"
                Title       = "Animations"
                Subtitle    = "Enable or disable UI animations"
                Category    = "General"
                Keywords    = @("animation", "animate", "transition", "effect", "motion")
            }
            @{
                Id          = "Settings.EnableNotifications"
                Title       = "Notifications"
                Subtitle    = "Enable or disable notifications"
                Category    = "General"
                Keywords    = @("notification", "notify", "alert", "toast")
            }
        )

        # Define searchable features
        $featuresList = @(
            @{
                Id          = "Feature.Updates"
                Title       = "Updates"
                Subtitle    = "Application update management"
                Category    = "Features"
                Keywords    = @("update", "updates", "upgrade", "check for updates")
            }
            @{
                Id          = "Feature.Profiles"
                Title       = "Profiles"
                Subtitle    = "Custom installation profiles"
                Category    = "Features"
                Keywords    = @("profile", "profiles", "installation profile")
            }
            @{
                Id          = "Feature.Apps"
                Title       = "Apps"
                Subtitle    = "Application management"
                Category    = "Features"
                Keywords    = @("app", "apps", "application", "install", "uninstall")
            }
            @{
                Id          = "Feature.Wallpapers"
                Title       = "Wallpapers"
                Subtitle    = "Desktop wallpaper management"
                Category    = "Features"
                Keywords    = @("wallpaper", "background", "desktop")
            }
            @{
                Id          = "Feature.Logs"
                Title       = "Logs"
                Subtitle    = "Application log viewing"
                Category    = "Features"
                Keywords    = @("log", "logs", "logging", "history")
            }
            @{
                Id          = "Feature.Appearance"
                Title       = "Appearance"
                Subtitle    = "Application appearance settings"
                Category    = "Features"
                Keywords    = @("appearance", "look", "style", "theme")
            }
        )

        # Define settings sub-sections for navigation
        $subSections = @(
            @{
                Id          = "SettingsSection.General"
                Title       = "General Settings"
                Subtitle    = "Language, animations, notifications"
                Category    = "Settings Sections"
                Keywords    = @("general", "preferences", "basic")
            }
            @{
                Id          = "SettingsSection.Language"
                Title       = "Language Settings"
                Subtitle    = "Application language selection"
                Category    = "Settings Sections"
                Keywords    = @("language", "lang", "locale")
            }
            @{
                Id          = "SettingsSection.ApplicationTheme"
                Title       = "Application Theme"
                Subtitle    = "Light, Dark, System theme and accent color"
                Category    = "Settings Sections"
                Keywords    = @("theme", "appearance", "dark mode", "accent", "color")
            }
            @{
                Id          = "SettingsSection.Features"
                Title       = "Feature Settings"
                Subtitle    = "Enable or disable application features"
                Category    = "Settings Sections"
                Keywords    = @("feature", "features", "enable", "disable", "toggle")
            }
            @{
                Id          = "SettingsSection.Logs"
                Title       = "Logs Settings"
                Subtitle    = "Manage application log files"
                Category    = "Settings Sections"
                Keywords    = @("log", "logs", "logging", "history", "delete")
            }
            @{
                Id          = "SettingsSection.About"
                Title       = "About"
                Subtitle    = "Application information and version"
                Category    = "Settings Sections"
                Keywords    = @("about", "version", "info", "application")
            }
            @{
                Id          = "SettingsSection.Credits"
                Title       = "Credits"
                Subtitle    = "Acknowledgments and licenses"
                Category    = "Settings Sections"
                Keywords    = @("credit", "credits", "license", "acknowledgment")
            }
            @{
                Id          = "SettingsSection.TermsOfUse"
                Title       = "Terms of Use"
                Subtitle    = "Legal terms and conditions"
                Category    = "Settings Sections"
                Keywords    = @("terms", "terms of use", "legal", "conditions")
            }
        )

        # Search settings
        foreach ($setting in $settingsList) {
            if ($seenIds.ContainsKey($setting.Id)) { continue }

            $score = $this.CalculateScore($searchText, $setting.Title, $setting.Subtitle, $setting.Keywords)
            if ($score -gt 0) {
                $result = $this.CreateResult($setting, $score, "Settings")
                $results += $result
                $seenIds[$setting.Id] = $true
            }
        }

        # Search features
        foreach ($feature in $featuresList) {
            if ($seenIds.ContainsKey($feature.Id)) { continue }

            $score = $this.CalculateScore($searchText, $feature.Title, $feature.Subtitle, $feature.Keywords)
            if ($score -gt 0) {
                $result = $this.CreateResult($feature, $score, "Features")
                $results += $result
                $seenIds[$feature.Id] = $true
            }
        }

        # Search settings sub-sections
        foreach ($section in $subSections) {
            if ($seenIds.ContainsKey($section.Id)) { continue }

            $score = $this.CalculateScore($searchText, $section.Title, $section.Subtitle, $section.Keywords)
            if ($score -gt 0) {
                $result = $this.CreateResult($section, $score, "Settings Sections")
                $results += $result
                $seenIds[$section.Id] = $true
            }
        }

        # Sort by score descending, then by title
        return $results | Sort-Object { -$_.Score }, { $_.Title }
    }

    [double]CalculateScore([string]$SearchText, [string]$Title, [string]$Subtitle, [string[]]$Keywords) {
        $titleLower = $Title.ToLowerInvariant()
        $subtitleLower = $Subtitle.ToLowerInvariant()
        $searchLower = $SearchText.ToLowerInvariant()

        # Exact title match
        if ($titleLower -eq $searchLower) {
            return 1.0
        }

        # Exact subtitle match
        if ($subtitleLower -eq $searchLower) {
            return 0.95
        }

        # Exact keyword match
        foreach ($kw in $Keywords) {
            if ($kw.ToLowerInvariant() -eq $searchLower) {
                return 0.9
            }
        }

        # Title prefix match
        if ($titleLower.StartsWith($searchLower)) {
            return 0.85
        }

        # Subtitle prefix match
        if ($subtitleLower.StartsWith($searchLower)) {
            return 0.8
        }

        # Keyword prefix match
        foreach ($kw in $Keywords) {
            if ($kw.ToLowerInvariant().StartsWith($searchLower)) {
                return 0.75
            }
        }

        # Title substring match
        if ($titleLower.Contains($searchLower)) {
            return 0.7
        }

        # Subtitle substring match
        if ($subtitleLower.Contains($searchLower)) {
            return 0.65
        }

        # Keyword substring match
        foreach ($kw in $Keywords) {
            if ($kw.ToLowerInvariant().Contains($searchLower)) {
                return 0.6
            }
        }

        return 0.0
    }

    [GlobalSearchResult]CreateResult([hashtable]$Item, [double]$Score, [string]$Category) {
        $subtitle = "$($Item.Subtitle) · $Category"

        $metadata = @{
            ItemId       = $Item.Id
            Category     = $Item.Category
            Section      = "Settings"
        }

        # Action: navigate to Settings view
        $action = {
            if (Get-Command NavigateTo -ErrorAction SilentlyContinue) {
                NavigateTo "Settings"
            }
        }.GetNewClosure()

        return [GlobalSearchResult]::new(
            "Settings",
            $Item.Id,
            $Item.Title,
            $subtitle,
            "settings",
            $Score,
            $action,
            $metadata
        )
    }
}
