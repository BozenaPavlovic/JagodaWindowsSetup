<#
.SYNOPSIS
    Strawberry Windows - Animation Manager.
    Shared GUI animations.
    # AnimateWidth()
    # FadeIn()
    # FadeOut()
    # SlidePanel()
#>

# Shared GUI animations

function AnimateWidth {
    param($Control, [int]$TargetWidth, [int]$DurationMs)

    Write-Host "Animating width of control to $TargetWidth over $DurationMs ms" -ForegroundColor Cyan
}

function FadeIn {
    param($Control, [int]$DurationMs)

    Write-Host "Fading in control over $DurationMs ms" -ForegroundColor Cyan
}

function FadeOut {
    param($Control, [int]$DurationMs)

    Write-Host "Fading out control over $DurationMs ms" -ForegroundColor Cyan
}

function SlidePanel {
    param($Panel, [int]$TargetX, [int]$DurationMs)

    Write-Host "Sliding panel to X=$TargetX over $DurationMs ms" -ForegroundColor Cyan
}
