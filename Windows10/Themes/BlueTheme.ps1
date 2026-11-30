# Windows10/Themes/BlueTheme.ps1 - Blue theme definition (delegates to shared Core engine)

function global:Invoke-BlueTheme {
    param([string]$OS)
    if (-not (Get-Command Set-WindowsAccentTheme -ErrorAction SilentlyContinue)) {
        $base = if ($PSScriptRoot) { $PSScriptRoot } else { Split-Path -Parent $MyInvocation.MyCommand.Path }
        if ($base) {
            $core = Join-Path (Split-Path (Split-Path $base -Parent) -Parent) 'Core\ThemeCatalog\ThemeManager.ps1'
            if (Test-Path -LiteralPath $core) { . $core; Initialize-ThemeBackend -OS $OS | Out-Null }
        }
    }
    if (-not (Get-Command Set-WindowsAccentTheme -ErrorAction SilentlyContinue)) {
        throw 'Theme engine not available (Set-WindowsAccentTheme missing).'
    }
    Set-WindowsAccentTheme -Name 'Blue' -Color '#1E90FF' -DisplayColor Cyan -OS $OS
}

function global:Install-BlueTheme { Invoke-BlueTheme }
