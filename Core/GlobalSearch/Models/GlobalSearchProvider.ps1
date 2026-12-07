<#
.SYNOPSIS
    Strawberry Windows - Global Search Provider Contract.
    Defines the contract that all Global Search providers must implement.
    Each provider handles search for one navigation section.
#>

class GlobalSearchProvider {
    [string]$Id
    [string]$Section

    GlobalSearchProvider([string]$Id, [string]$Section) {
        $this.Id      = $Id
        $this.Section = $Section
    }

    [GlobalSearchResult[]]Search([GlobalSearchQuery]$Query) {
        throw "Search() must be implemented by derived provider"
    }

    [GlobalSearchResult]GetItemDetails([string]$ItemId) {
        return $null
    }
}