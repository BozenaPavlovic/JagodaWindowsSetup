<#
.SYNOPSIS
    Strawberry Windows - Global Search Query Model.
    Represents a user's search input with active section context.
#>

class GlobalSearchQuery {
    [string]$Text
    [string]$Section
    [hashtable]$Filters
    [datetime]$Timestamp

    GlobalSearchQuery([string]$Text, [string]$Section) {
        $this.Text      = $Text
        $this.Section   = $Section
        $this.Filters   = @{}
        $this.Timestamp = Get-Date
    }

    GlobalSearchQuery([string]$Text, [string]$Section, [hashtable]$Filters) {
        $this.Text      = $Text
        $this.Section   = $Section
        $this.Filters   = if ($Filters) { $Filters } else { @{} }
        $this.Timestamp = Get-Date
    }

    [bool]IsEmpty() {
        return [string]::IsNullOrWhiteSpace($this.Text)
    }

    [string]GetNormalizedText() {
        return $this.Text.Trim().ToLowerInvariant()
    }
}