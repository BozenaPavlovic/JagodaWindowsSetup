# Custom Link Sources GUI integration
function global:Get-GuiCustomLinkSources {
    param([string]$Path)
    try {
        $sources = Get-CustomLinkSources -Path $Path
        return [pscustomobject]@{ Success=$true; Sources=@($sources); ErrorMessage=$null }
    } catch {
        return [pscustomobject]@{ Success=$false; Sources=@(); ErrorMessage=$_.Exception.Message }
    }
}

function global:Get-GuiCustomLinkSourceById {
    param([string]$Id,[string]$Path)
    try {
        $s = Get-CustomLinkSourceById -Id $Id -Path $Path
        return [pscustomobject]@{ Success=($null -ne $s); Source=$s; ErrorMessage= $(if($null -eq $s){"Not found"}else{$null}) }
    } catch {
        return [pscustomobject]@{ Success=$false; Source=$null; ErrorMessage=$_.Exception.Message }
    }
}

function global:Add-GuiCustomLinkSource {
    param([string]$Name,[string]$Url,[bool]$Enabled=$true,[string]$Path)
    try {
        $s = Add-CustomLinkSource -Name $Name -Url $Url -Enabled $Enabled -Path $Path
        return [pscustomobject]@{ Success=$true; Source=$s; ErrorMessage=$null }
    } catch {
        return [pscustomobject]@{ Success=$false; Source=$null; ErrorMessage=$_.Exception.Message }
    }
}

function global:Update-GuiCustomLinkSource {
    param([string]$Id,[string]$Name,[string]$Url,[object]$Enabled,[string]$Path)
    try {
        $params = @{ Id=$Id; Path=$Path }
        if ($PSBoundParameters.ContainsKey('Name')) { $params.Name=$Name }
        if ($PSBoundParameters.ContainsKey('Url')) { $params.Url=$Url }
        if ($PSBoundParameters.ContainsKey('Enabled')) { $params.Enabled=$Enabled }
        $s = Update-CustomLinkSource @params
        return [pscustomobject]@{ Success=$true; Source=$s; ErrorMessage=$null }
    } catch {
        return [pscustomobject]@{ Success=$false; Source=$null; ErrorMessage=$_.Exception.Message }
    }
}

function global:Remove-GuiCustomLinkSource {
    param([string]$Id,[string]$Path)
    try {
        Remove-CustomLinkSource -Id $Id -Path $Path | Out-Null
        return [pscustomobject]@{ Success=$true; ErrorMessage=$null }
    } catch {
        return [pscustomobject]@{ Success=$false; ErrorMessage=$_.Exception.Message }
    }
}

function global:Set-GuiCustomLinkSourceEnabled {
    param([string]$Id,[bool]$Enabled,[string]$Path)
    return (Update-GuiCustomLinkSource -Id $Id -Enabled $Enabled -Path $Path)
}

function global:Refresh-GuiCustomLinkSourceApplications {
    param([string]$Path,[int]$TimeoutSeconds=30)
    try {
        $r = Refresh-CustomLinkSourceApplications -Path $Path -TimeoutSeconds $TimeoutSeconds
        return [pscustomobject]@{ Success=$r.Success; Result=$r; ErrorMessage=$null }
    } catch {
        return [pscustomobject]@{ Success=$false; Result=$null; ErrorMessage=$_.Exception.Message }
    }
}

function global:Get-GuiCustomLinkSourceApplications {
    try {
        $apps = Get-CustomLinkSourceApplications
        return [pscustomobject]@{ Success=$true; Applications=@($apps); ErrorMessage=$null }
    } catch {
        return [pscustomobject]@{ Success=$false; Applications=@(); ErrorMessage=$_.Exception.Message }
    }
}

function global:Install-GuiCustomLinkSourceApplication {
    param([string]$Id,[psobject]$Application,[string[]]$Arguments=@())
    try {
        $r = Install-CustomLinkSourceApplication -Id $Id -Application $Application -Arguments $Arguments
        return [pscustomobject]@{ Success=($r.Status -in @('Success','Skipped')); Result=$r; ErrorMessage=$null }
    } catch {
        return [pscustomobject]@{ Success=$false; Result=$null; ErrorMessage=$_.Exception.Message }
    }
}
