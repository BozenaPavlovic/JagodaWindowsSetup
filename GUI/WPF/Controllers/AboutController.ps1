<#
.SYNOPSIS
    About Controller (WPF).

.DESCRIPTION
    Coordinates display of application metadata for the About window.
    Delegates to AboutModel for static metadata.
#>

function Initialize-WpfAboutController {

    param(
        [Parameter(Mandatory)]
        [System.Windows.Window]$Window
    )

    # ==========================================
    # METADATA (from model)
    # ==========================================

    $meta = Get-AboutMetadata

    $titleText   = $Window.FindName("TitleText")
    $subText     = $Window.FindName("SubtitleText")
    $authorText  = $Window.FindName("AuthorText")
    $descText    = $Window.FindName("DescriptionText")
    $techText    = $Window.FindName("TechnologyText")

    if ($titleText)   { $titleText.Text   = $meta.AppName }
    if ($subText)     { $subText.Text     = $meta.Subtitle }
    if ($authorText)  { $authorText.Text  = "Author: $($meta.Author)" }
    if ($descText)    { $descText.Text    = $meta.Description }
    if ($techText)    { $techText.Text    = $meta.Technology }

    # ==========================================
    # CLOSE BUTTON
    # ==========================================

    $closeBtn = $Window.FindName("CloseButton")
    if ($closeBtn) {
        $closeBtn.Add_Click({
            $Window.Close()
        })
    }
}
