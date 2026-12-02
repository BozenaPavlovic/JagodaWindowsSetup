<#
.SYNOPSIS
    Apps Installer Model (WPF).

.DESCRIPTION
    Wraps shared installer backend from Core\Installers\Programs.ps1,
    Core\Uninstallers\Uninstaller.ps1 and Core\OBZ\OBZInstaller.ps1.
    No backend logic is duplicated here.
#>

function Initialize-AppsInstallerBackend-Wpf {
    $projectRoot = $script:ProjectRoot

    # Load installer backend
    $backendPath = Join-Path $projectRoot "GUI\OtherWindows\LoadInstallerBackend.ps1"
    if (Test-Path -LiteralPath $backendPath -PathType Leaf) {
        . $backendPath
    }

    # Load uninstaller engine
    $uninstallerPath = Join-Path $projectRoot "Core\Uninstallers\Uninstaller.ps1"
    if (Test-Path -LiteralPath $uninstallerPath -PathType Leaf) {
        . $uninstallerPath
    }

    # Load OBZ backend
    $obzProviderPath = Join-Path $projectRoot "Core\OBZ\OBZApplicationProvider.ps1"
    $obzInstallerPath = Join-Path $projectRoot "Core\OBZ\OBZInstaller.ps1"
    $obzAvailable = $false
    if ((Test-Path -LiteralPath $obzProviderPath -PathType Leaf) -and (Test-Path -LiteralPath $obzInstallerPath -PathType Leaf)) {
        try {
            . $obzProviderPath
            . $obzInstallerPath
            $obzAvailable = $true
        }
        catch {
            Write-Warning "OBZ backend failed to load: $($_.Exception.Message)"
        }
    }

    # Load profile backend
    $profileModelPath = Join-Path $projectRoot "GUI\Models\ProfileModel.ps1"
    $profileControllerPath = Join-Path $projectRoot "GUI\Controllers\ProfileController.ps1"
    foreach ($modulePath in @($profileModelPath, $profileControllerPath)) {
        if (Test-Path -LiteralPath $modulePath -PathType Leaf) {
            . $modulePath
        }
    }

    return $obzAvailable
}

function Get-StandardApps-Wpf {
    if (Get-Variable -Name Apps -ValueOnly -ErrorAction SilentlyContinue) {
        return @($Global:Apps | Where-Object { $_ -and $_.Name })
    }
    return @()
}

function Get-InstalledApps-Wpf {
    if (Get-Command Get-InstalledPrograms -ErrorAction SilentlyContinue) {
        return @(Get-InstalledPrograms)
    }
    return @()
}

function Get-CustomProfiles-Wpf {
    if (Get-Command Get-AllCustomProfiles -ErrorAction SilentlyContinue) {
        return @(Get-AllCustomProfiles)
    }
    return @()
}

function Get-OBZApps-Wpf {
    if (Get-Command Get-OBZApplication -ErrorAction SilentlyContinue) {
        return @(Get-OBZApplication)
    }
    return @()
}

function Resolve-ProfileApps-Wpf {
    param([object]$Profile)

    if (Get-Command Resolve-ProfileApplications -ErrorAction SilentlyContinue) {
        $resolution = Resolve-ProfileApplications -Profile $Profile
        return $resolution
    }
    return $null
}

function Install-StandardApp-Wpf {
    param([object]$App, [int]$Index, [int]$Total)

    if (Get-Command Install-OneApp -ErrorAction SilentlyContinue) {
        Install-OneApp -App $App -Index $Index -Total $Total
    }
    else {
        throw "Install-OneApp function is not available."
    }
}

function Uninstall-StandardApps-Wpf {
    param([object[]]$Programs)

    if (Get-Command Uninstall-MultipleApps -ErrorAction SilentlyContinue) {
        return Uninstall-MultipleApps -Programs $Programs -Silent
    }
    throw "Uninstall-MultipleApps function is not available."
}

function Install-OBZApp-Wpf {
    param([string]$Id)

    if (Get-Command Install-OBZApplication -ErrorAction SilentlyContinue) {
        return Install-OBZApplication -Id $Id
    }
    throw "Install-OBZApplication function is not available."
}
