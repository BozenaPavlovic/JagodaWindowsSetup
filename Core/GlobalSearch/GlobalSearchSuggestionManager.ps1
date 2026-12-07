<#
.SYNOPSIS
    Strawberry Windows - Global Search Suggestion Manager.
    Coordinates debounced search input and suggestion results for the future UI.
#>

class GlobalSearchSuggestionManager {
    [int]$DebounceInterval
    [string]$ActiveSection
    [object]$CurrentResults
    [object]$PendingQuery
    [datetime]$PendingDueTime
    [int]$PendingRequestId
    [int]$LastExecutedRequestId
    [bool]$HasPending
    [bool]$IsDisabledSection
    [bool]$IsDisposed
    [scriptblock]$SearchExecutor

    GlobalSearchSuggestionManager() {
        $this.DebounceInterval = 300
        $this.ActiveSection = ""
        $this.CurrentResults = @()
        $this.PendingQuery = $null
        $this.PendingDueTime = [datetime]::MinValue
        $this.PendingRequestId = 0
        $this.LastExecutedRequestId = 0
        $this.HasPending = $false
        $this.IsDisabledSection = $false
        $this.IsDisposed = $false
        $this.SearchExecutor = { param($Query) Search-GlobalSearch -Query $Query }
    }

    GlobalSearchSuggestionManager([int]$DebounceInterval) {
        $this.DebounceInterval = $DebounceInterval
        $this.ActiveSection = ""
        $this.CurrentResults = @()
        $this.PendingQuery = $null
        $this.PendingDueTime = [datetime]::MinValue
        $this.PendingRequestId = 0
        $this.LastExecutedRequestId = 0
        $this.HasPending = $false
        $this.IsDisabledSection = $false
        $this.IsDisposed = $false
        $this.SearchExecutor = { param($Query) Search-GlobalSearch -Query $Query }
    }

    [void] SetActiveSection([string]$Section) {
        $this.ActiveSection = $Section
        $this.PendingQuery = $null
        $this.HasPending = $false
        $this.CurrentResults = @()
        $disabled = @("Home","Updates","Appearance")
        $this.IsDisabledSection = $disabled -contains $Section
    }

    [void] RequestSearch([string]$Text) {
        if ($this.IsDisabledSection) {
            $this.PendingQuery = $null
            $this.HasPending = $false
            $this.CurrentResults = @()
            return
        }
        if ([string]::IsNullOrWhiteSpace($Text)) {
            $this.PendingQuery = $null
            $this.HasPending = $false
            $this.CurrentResults = @()
            return
        }
        $this.PendingRequestId++
        $this.PendingQuery = [GlobalSearchQuery]::new($Text, $this.ActiveSection)
        $this.PendingDueTime = (Get-Date).AddMilliseconds($this.DebounceInterval)
        $this.HasPending = $true
    }

    [bool] TryExecutePending() {
        if ($this.IsDisposed) { return $false }
        if (-not $this.HasPending) { return $false }
        if ((Get-Date) -lt $this.PendingDueTime) { return $false }
        $requestId = $this.PendingRequestId
        $query = $this.PendingQuery
        $this.PendingQuery = $null
        $this.HasPending = $false
        if ($requestId -lt $this.LastExecutedRequestId) { return $false }
        $results = & $this.SearchExecutor $query
        if ($requestId -lt $this.LastExecutedRequestId) { return $false }
        $this.CurrentResults = $results
        $this.LastExecutedRequestId = $requestId
        return $true
    }

    [void] ExecuteNow([string]$Text) {
        if ($this.IsDisabledSection) {
            $this.CurrentResults = @()
            return
        }
        if ([string]::IsNullOrWhiteSpace($Text)) {
            $this.CurrentResults = @()
            return
        }
        $q = [GlobalSearchQuery]::new($Text, $this.ActiveSection)
        $this.CurrentResults = & $this.SearchExecutor $q
    }

    [object] GetResults() {
        return $this.CurrentResults
    }

    [void] Clear() {
        $this.PendingQuery = $null
        $this.HasPending = $false
        $this.CurrentResults = @()
    }

    [void] Dispose() {
        $this.IsDisposed = $true
        $this.Clear()
    }
}
