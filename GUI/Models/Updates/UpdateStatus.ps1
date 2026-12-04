<#
.SYNOPSIS
    Strawberry Windows - Update Status Model.
    Standardized application update statuses.
    # Up to date, update available, checking, updating,
    # updated, failed, manual update required,
    # and update method unavailable
#>

enum UpdateStatus {
    UpToDate
    UpdateAvailable
    Checking
    Updating
    Updated
    Failed
    ManualUpdateRequired
    UpdateMethodUnavailable
}
