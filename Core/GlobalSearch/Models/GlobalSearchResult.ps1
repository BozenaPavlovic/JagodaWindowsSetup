<#
.SYNOPSIS
    Strawberry Windows - Global Search Result Model.
    Represents a standardized search result with section, identifier, title, subtitle, icon, and relevance score.
#>

class GlobalSearchResult {
    [string]$Section
    [string]$ItemId
    [string]$Title
    [string]$Subtitle
    [string]$Icon
    [double]$Score
    [scriptblock]$Action
    [hashtable]$Metadata

    GlobalSearchResult([string]$Section, [string]$ItemId, [string]$Title, [string]$Subtitle, [string]$Icon, [double]$Score, [scriptblock]$Action) {
        $this.Section  = $Section
        $this.ItemId   = $ItemId
        $this.Title    = $Title
        $this.Subtitle = $Subtitle
        $this.Icon     = $Icon
        $this.Score    = $Score
        $this.Action   = $Action
        $this.Metadata = @{}
    }

    GlobalSearchResult([string]$Section, [string]$ItemId, [string]$Title, [string]$Subtitle, [string]$Icon, [double]$Score, [scriptblock]$Action, [hashtable]$Metadata) {
        $this.Section  = $Section
        $this.ItemId   = $ItemId
        $this.Title    = $Title
        $this.Subtitle = $Subtitle
        $this.Icon     = $Icon
        $this.Score    = $Score
        $this.Action   = $Action
        $this.Metadata = if ($Metadata) { $Metadata } else { @{} }
    }

    [bool]HasAction() {
        return $null -ne $this.Action
    }

    [void]InvokeAction() {
        if ($this.HasAction()) {
            & $this.Action
        }
    }
}