# ==========================================
# STRAWBERRY WINDOWS - CUSTOM LINK SOURCES INSTALLER
# Generic installer for discovered custom link applications.
# ==========================================

$ErrorActionPreference = "Stop"

$CLSInstallerRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$CLSDownloadFolder = Join-Path $CLSInstallerRoot "DATA\CustomLinkSources\Downloads"
$CLSLogDirectory = Join-Path $CLSInstallerRoot "Logs"
if (-not (Test-Path -LiteralPath $CLSLogDirectory -PathType Container)) {
    New-Item -ItemType Directory -Path $CLSLogDirectory -Force | Out-Null
}
$Global:CustomLinkSourceInstallationLog = Join-Path $CLSLogDirectory "CustomLinkSourceInstallation.log"

function global:Write-CustomLinkSourceLog {
    param(
        [Parameter(Mandatory = $true)][string]$Message,
        [ValidateSet("INFO","SUCCESS","WARNING","ERROR")][string]$Level = "INFO"
    )
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $entry = "[$timestamp] [$Level] [$env:COMPUTERNAME] $Message"
    try { Add-Content -LiteralPath $Global:CustomLinkSourceInstallationLog -Value $entry -Encoding UTF8 -ErrorAction Stop } catch { }
}

function global:Resolve-CustomLinkSourceApplicationReference {
    param([string]$Id, [psobject]$Application)
    if (-not $Id -and $null -ne $Application -and $Application.PSObject.Properties['Id']) {
        $Id = [string]$Application.Id
    }
    if ([string]::IsNullOrWhiteSpace($Id)) { throw "No custom link source application reference supplied." }
    $app = Get-CustomLinkSourceApplicationById -Id $Id
    if ($null -eq $app) { throw "Application '$Id' does not exist in the custom link source database." }
    return $app
}

function global:Test-CustomLinkSourceDownloadUrl {
    param([Parameter(Mandatory=$true)][string]$DownloadUrl)
    $uri = $null
    if (-not [System.Uri]::TryCreate($DownloadUrl, [System.UriKind]::Absolute, [ref]$uri)) { return $false }
    if ($uri.Scheme -ne "http" -and $uri.Scheme -ne "https") { return $false }
    return $true
}

function global:Test-CustomLinkSourceInstallerFile {
    param([Parameter(Mandatory=$true)][string]$Path)
    if (-not (Test-Path -LiteralPath $Path -PathType Leaf)) { return $false }
    $item = Get-Item -LiteralPath $Path
    if ($item.Length -le 0) { return $false }
    try {
        $stream = [System.IO.File]::OpenRead($Path)
        try {
            $buffer = New-Object byte[] 8
            $read = $stream.Read($buffer, 0, 8)
            if ($read -ge 2 -and $buffer[0] -eq 0x4D -and $buffer[1] -eq 0x5A) { return $true }
            if ($read -ge 4 -and $buffer[0] -eq 0xD0 -and $buffer[1] -eq 0xCF -and $buffer[2] -eq 0x11 -and $buffer[3] -eq 0xE0) { return $true }
        } finally { $stream.Dispose() }
    } catch { return $false }
    return $false
}

function global:Get-CustomLinkSourceInstallerFile {
    param([Parameter(Mandatory=$true)][psobject]$Application)
    if (-not (Test-Path -LiteralPath $CLSDownloadFolder -PathType Container)) {
        New-Item -ItemType Directory -Path $CLSDownloadFolder -Force | Out-Null
    }
    # Path safety: use only leaf filename
    $safeName = [System.IO.Path]::GetFileName($Application.FileName)
    if ([string]::IsNullOrWhiteSpace($safeName) -or $safeName -ne $Application.FileName) {
        throw "Invalid installer filename."
    }
    $installer = Join-Path $CLSDownloadFolder $safeName
    $temporary = "$installer.partial"

    if ((Test-Path -LiteralPath $installer -PathType Leaf) -and (Test-CustomLinkSourceInstallerFile -Path $installer)) {
        Unblock-File -LiteralPath $installer -ErrorAction SilentlyContinue
        return $installer
    }

    $timeoutSec = 60
    $retries = 2
    $retryDelay = 3

    $oldProgressPreference = $ProgressPreference
    $ProgressPreference = "SilentlyContinue"
    try {
        for ($attempt = 1; $attempt -le $retries; $attempt++) {
            if (Test-Path -LiteralPath $temporary) { Remove-Item -LiteralPath $temporary -Force -ErrorAction SilentlyContinue }
            try {
                Invoke-WebRequest -Uri $Application.DownloadUrl -OutFile $temporary -TimeoutSec $timeoutSec -UseBasicParsing -ErrorAction Stop
                break
            } catch {
                if ($attempt -ge $retries) { throw }
                Start-Sleep -Seconds $retryDelay
            }
        }
    } finally { $ProgressPreference = $oldProgressPreference }

    if (-not (Test-Path -LiteralPath $temporary -PathType Leaf)) { throw "Downloaded file does not exist." }
    if (-not (Test-CustomLinkSourceInstallerFile -Path $temporary)) { throw "Downloaded file failed validation." }
    Unblock-File -LiteralPath $temporary -ErrorAction SilentlyContinue
    Move-Item -LiteralPath $temporary -Destination $installer -Force
    return $installer
}

function global:Get-CustomLinkSourceSilentArguments {
    param([Parameter(Mandatory=$true)][string]$InstallerPath)

    if (-not (Test-Path -LiteralPath $InstallerPath -PathType Leaf)) { return @() }

    $bytes = [System.IO.File]::ReadAllBytes($InstallerPath)
    $text = [System.Text.Encoding]::ASCII.GetString($bytes)

    # Inno Setup
    if ($text -match "Inno Setup") {
        return @("/VERYSILENT", "/SUPPRESSMSGBOXES", "/NORESTART", "/SP-")
    }

    # NSIS
    if ($text -match "Nullsoft.NSIS" -or $text -match "Nullsoft Install System" -or $text -match "Nullsoft") {
        return @("/S")
    }

    # InstallShield
    if ($text -match "InstallShield") {
        return @("/s", "/v`"/qn`"")
    }

    # Wise InstallMaster
    if ($text -match "Wise InstallMaster" -or $text -match "WiseInstallation") {
        return @("/s")
    }

    # MSI-based EXE
    if ($text -match "Windows Installer" -or $text -match "msiexec") {
        return @("/quiet", "/norestart")
    }

    return @()
}

function global:Test-CustomLinkSourceAppInstalled {
    param([Parameter(Mandatory=$true)][psobject]$Application)
    $root = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
    $UninstallerRoot = Join-Path $root "Core\Uninstallers"
    $RegistryDetection = Join-Path $UninstallerRoot "02_RegistryDetection.ps1"
    $AppXDetection = Join-Path $UninstallerRoot "03_AppXDetection.ps1"
    if (-not (Get-Command Get-InstalledProgramsFromRegistry -ErrorAction SilentlyContinue)) {
        if (Test-Path -LiteralPath $RegistryDetection) { . $RegistryDetection }
    }
    if (-not (Get-Command Get-InstalledProgramsFromAppx -ErrorAction SilentlyContinue)) {
        if (Test-Path -LiteralPath $AppXDetection) { . $AppXDetection }
    }
    $searchNames = @()
    if ($Application.Name) { $searchNames += $Application.Name }
    if ($Application.FileName) { $searchNames += [System.IO.Path]::GetFileNameWithoutExtension($Application.FileName) }

    foreach ($name in $searchNames) {
        if ([string]::IsNullOrWhiteSpace($name)) { continue }
        try {
            $regMatches = Get-InstalledProgramsFromRegistry -Pattern $name
            if ($regMatches -and $regMatches.Count -gt 0) { return $true }
        } catch { }
        try {
            $appxMatches = Get-InstalledProgramsFromAppx -Pattern $name
            if ($appxMatches -and $appxMatches.Count -gt 0) { return $true }
        } catch { }
    }
    return $false
}

function global:Install-CustomLinkSourceApplication {
    param(
        [string]$Id,
        [psobject]$Application,
        [string[]]$Arguments = @()
    )
    try {
        $app = Resolve-CustomLinkSourceApplicationReference -Id $Id -Application $Application

        if (-not (Test-CustomLinkSourceDownloadUrl -DownloadUrl $app.DownloadUrl)) {
            throw "Download URL is not valid HTTP/HTTPS."
        }

        if (Test-CustomLinkSourceAppInstalled -Application $app) {
            return [pscustomobject]@{
                Status        = "Skipped"
                ExitCode      = $null
                InstallerPath = $null
                ApplicationId = $app.Id
                Message       = "$($app.Name) is already installed."
            }
        }

        $installerPath = Get-CustomLinkSourceInstallerFile -Application $app
        if (-not (Test-CustomLinkSourceInstallerFile -Path $installerPath)) {
            throw "Installer failed validation before execution."
        }

        $argumentsList = @()
        if ($Arguments -and $Arguments.Count -gt 0) { $argumentsList = @($Arguments) }

        if ($app.FileName -match '\.msi$') {
            $msiArgs = @("/i", "`"$installerPath`"", "/qn", "/norestart")
            if ($argumentsList.Count -gt 0) { $msiArgs += $argumentsList }
            $process = Start-Process -FilePath "msiexec.exe" -ArgumentList $msiArgs -Wait -PassThru
        } else {
            if ($argumentsList.Count -eq 0) {
                $detected = Get-CustomLinkSourceSilentArguments -InstallerPath $installerPath
                if ($detected -and $detected.Count -gt 0) { $argumentsList = @($detected) }
            }
            if ($argumentsList.Count -gt 0) {
                $process = Start-Process -FilePath $installerPath -ArgumentList $argumentsList -Wait -PassThru
                $exitCode = $process.ExitCode
                if ($exitCode -ne 0 -and $exitCode -ne 1641 -and $exitCode -ne 3010) {
                    $process = Start-Process -FilePath $installerPath -Wait -PassThru
                }
            } else {
                $process = Start-Process -FilePath $installerPath -Wait -PassThru
            }
        }

        $exitCode = $process.ExitCode
        if ($exitCode -eq 0 -or $exitCode -eq 1641 -or $exitCode -eq 3010) {
            Write-CustomLinkSourceLog -Level SUCCESS -Message "Installed $($app.Name) (exit $exitCode)"
            return [pscustomobject]@{
                Status        = "Success"
                ExitCode      = $exitCode
                InstallerPath = $installerPath
                ApplicationId = $app.Id
                Message       = "Installed $($app.Name)."
            }
        }
        return [pscustomobject]@{
            Status        = "Error"
            ExitCode      = $exitCode
            InstallerPath = $installerPath
            ApplicationId = $app.Id
            Message       = "Installer exited with code $exitCode."
        }
    } catch {
        Write-CustomLinkSourceLog -Level ERROR -Message $_.Exception.Message
        return [pscustomobject]@{
            Status        = "Error"
            ExitCode      = $null
            InstallerPath = $null
            ApplicationId = $null
            Message       = $_.Exception.Message
        }
    }
}
