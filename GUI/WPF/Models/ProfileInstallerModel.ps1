<#
.SYNOPSIS
    Profile Installer Model (WPF).

.DESCRIPTION
    Wraps shared profile backend from GUI\Models\ProfileModel.ps1 and
    GUI\Controllers\ProfileController.ps1.
    No backend logic is duplicated here.
#>

function Initialize-ProfileInstallerBackend-Wpf {
    $projectRoot = $script:ProjectRoot

    # Load application database (read-only)
    $coreDbPath = Join-Path $projectRoot "Core\ProgramDatabase.ps1"
    if (Test-Path -LiteralPath $coreDbPath -PathType Leaf) {
        . $coreDbPath
    }

    # Load OBZ backend (optional, independent)
    $obzRoot = Join-Path $projectRoot "Core\OBZ"
    $obzProviderPath = Join-Path $obzRoot "OBZApplicationProvider.ps1"
    $obzInstallerPath = Join-Path $obzRoot "OBZInstaller.ps1"
    $obzAvailable = $false
    $obzApps = @()

    if ((Test-Path -LiteralPath $obzProviderPath -PathType Leaf) -and (Test-Path -LiteralPath $obzInstallerPath -PathType Leaf)) {
        try {
            . $obzProviderPath
            . $obzInstallerPath
            $obzAvailable = $true
            $obzApps = @(Get-OBZApplication)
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

    return [PSCustomObject]@{
        ObzAvailable = $obzAvailable
        ObzApps      = $obzApps
    }
}

function Get-AllApps-Wpf {
    if (Get-Variable -Name Apps -ValueOnly -ErrorAction SilentlyContinue) {
        return @($Global:Apps | Where-Object { $_ -and $_.Name })
    }
    return @()
}

function Get-AllProfiles-Wpf {
    if (Get-Command Get-AllCustomProfiles -ErrorAction SilentlyContinue) {
        return @(Get-AllCustomProfiles)
    }
    return @()
}

function New-CustomProfile-Wpf {
    param([string]$Name, [object[]]$Applications)
    if (Get-Command New-CustomProfile -ErrorAction SilentlyContinue) {
        return New-CustomProfile -Name $Name -Applications $Applications
    }
    throw "New-CustomProfile function is not available."
}

function Update-CustomProfile-Wpf {
    param([string]$Id, [string]$Name, [object[]]$Applications)
    if (Get-Command Update-CustomProfile -ErrorAction SilentlyContinue) {
        return Update-CustomProfile -Id $Id -Name $Name -Applications $Applications
    }
    throw "Update-CustomProfile function is not available."
}

function Remove-CustomProfile-Wpf {
    param([string]$Id)
    if (Get-Command Remove-CustomProfile -ErrorAction SilentlyContinue) {
        return Remove-CustomProfile -Id $Id
    }
    throw "Remove-CustomProfile function is not available."
}

function Resolve-ProfileApps-Wpf {
    param([object]$Profile)
    if (Get-Command Resolve-ProfileApplications -ErrorAction SilentlyContinue) {
        return Resolve-ProfileApplications -Profile $Profile
    }
    return $null
}

function Install-OBZApp-Wpf {
    param([string]$Id)
    if (Get-Command Install-OBZApplication -ErrorAction SilentlyContinue) {
        return Install-OBZApplication -Id $Id
    }
    throw "Install-OBZApplication function is not available."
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
