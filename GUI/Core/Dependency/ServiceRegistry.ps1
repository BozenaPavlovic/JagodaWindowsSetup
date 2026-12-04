<#
.SYNOPSIS
    Strawberry Windows - Service Registry.
    Registers and provides shared GUI services.
    # RegisterService()
    # GetService()
#>

$script:ServiceRegistry = @{}

function RegisterService {
    param([string]$Name, $Instance)

    $script:ServiceRegistry[$Name] = $Instance
    Write-Host "Registered service: $Name" -ForegroundColor Cyan
}

function GetService {
    param([string]$Name)

    if ($script:ServiceRegistry.ContainsKey($Name)) {
        return $script:ServiceRegistry[$Name]
    }

    Write-Warning "Service not registered: $Name"
    return $null
}
