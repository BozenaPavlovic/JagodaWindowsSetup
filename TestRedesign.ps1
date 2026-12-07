# ==========================================
# STRAWBERRY WINDOWS - LAYOUT / NAVIGATION RAIL TEST
# Verifies: native title bar, full-width application toolbar + square toggle,
# collapsed-by-default rail with real icons, expand/collapse, settings bottom,
# view switching, Home dashboard, and real rendering (no OnPaint errors).
# Exits nonzero if any critical check fails.
# ==========================================

$script:failures = 0
$script:passes   = 0

function Check {
    param([string]$Name, [bool]$Condition)
    if ($Condition) { $script:passes++; Write-Host "[PASS] $Name" -ForegroundColor Green }
    else { $script:failures++; Write-Host "[FAIL] $Name" -ForegroundColor Red }
}

function Pump-Duration {
    param([int]$Milliseconds = 800)
    $end = (Get-Date).AddMilliseconds($Milliseconds)
    while ((Get-Date) -lt $end) { [System.Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 5 }
}

try {
    . "C:\Users\Bozena\Documents\JagodaWindowsSetup\GUI\Core\Application\GUIApplication.ps1"
    Initialize-GUIApplication
    $form = Initialize-MainWindow
    $form.PerformLayout()

    # --- Native title bar ---
    Check "Native title text is STRAWBERRY WINDOWS" ($form.Text -eq "STRAWBERRY WINDOWS")
    Check "Native window icon loaded" ($null -ne $form.Icon)

    # --- Composition: toolbar (Top) + working area (Fill) ---
    $layoutPanel = Get-LayoutPanel
    $toolbar = Get-ApplicationToolbar
    Check "Application toolbar exists" ($null -ne $toolbar)
    Check "Toolbar docked Top" ($toolbar.Dock -eq [System.Windows.Forms.DockStyle]::Top)
    Check "Toolbar spans full window width" ($toolbar.Width -eq $form.ClientSize.Width)
    Check "Toolbar has consistent height (48)" ($toolbar.Height -eq 48)

    # --- Square navigation toggle at toolbar left ---
    $toggle = $toolbar.ToggleButton
    Check "Toggle exists in toolbar" ($null -ne $toggle)
    Check "Toggle is square (48x48)" ($toggle.Width -eq 48 -and $toggle.Height -eq 48)
    Check "Toggle at toolbar left (x == 0)" ($toggle.Location.X -eq 0)

    # --- Global Search Bar (upper-right, fixed) ---
    $search = $toolbar.SearchBar
    $searchBox = $toolbar.SearchBox
    Check "Search bar exists" ($null -ne $search)
    Check "Search bar size 280x32" ($search.Width -eq 280 -and $search.Height -eq 32)
    Check "Search bar pinned upper-right" ($search.Location.X -eq ($toolbar.Width - 280 - 12))
    Check "Search bar vertically centred" ($search.Location.Y -eq 8)
    Check "Space between toggle and search" (($search.Location.X - ($toggle.Location.X + $toggle.Width)) -gt 0)
    $searchXBefore = $search.Location.X

    # --- Working area ---
    $navRailPanel = Get-NavRailPanel
    $contentPanel = Get-ContentPanel
    Check "NavRailPanel has exactly 1 child" ($navRailPanel.Controls.Count -eq 1)
    $navRail = $navRailPanel.Controls[0]
    Check "NavigationRail is a single Control" ($navRail -is [System.Windows.Forms.Control])
    Check "Layout column follows rail (collapsed 64)" ($layoutPanel.ColumnStyles[0].Width -eq 64)

    # --- Default COLLAPSED ---
    Check "Default rail width collapsed (64)" ($navRail.Width -eq 64)
    Check "Default IsExpanded == false" (-not $navRail.Tag.IsExpanded)

    # --- Icons loaded (not null) ---
    $itemIds = @($navRail.GetItemIds())
    Check "7 nav items + Settings" ($itemIds.Count -eq 8)
    $iconsOk = $true
    foreach ($id in $itemIds) {
        $it = $navRail.GetItem($id)
        if ($null -eq $it.Tag.Icon) { $iconsOk = $false }
    }
    Check "All items have a real icon (no null)" $iconsOk
    $homeItem = $navRail.GetItem("Home")
    Check "Collapsed item width == 48" ($homeItem.Width -eq 48)
    Check "Collapsed item IsExpanded == false" (-not $homeItem.Tag.IsExpanded)
    Check "Active item is Home" ($navRail.ActiveItem -eq "Home")

    # --- Settings anchored bottom ---
    $settingsBtn = $navRail.GetItem("Settings")
    $settingsPanel = $settingsBtn.Parent.Parent
    Check "Settings in bottom row" ($navRail.Controls[0].GetRow($settingsPanel) -eq 1)

    # --- Expand (toolbar toggle is wired to the same rail.Toggle()) ---
    $navRail.Toggle()
    Pump-Duration 900
    Check "Expanded width == 240" ($navRail.Width -eq 240)
    Check "Expanded IsExpanded == true" ($navRail.Tag.IsExpanded)
    Check "Layout column follows (240)" ($layoutPanel.ColumnStyles[0].Width -eq 240)
    Check "Expanded item width == 224" ($homeItem.Width -eq 224)
    Check "Expanded item IsExpanded == true" ($homeItem.Tag.IsExpanded)

    # --- Collapse (toolbar toggle is wired to the same rail.Toggle()) ---
    $navRail.Toggle()
    Pump-Duration 900
    Check "Collapsed width == 64" ($navRail.Width -eq 64)
    Check "Layout column follows (64)" ($layoutPanel.ColumnStyles[0].Width -eq 64)
    Check "Collapsed item width == 48" ($homeItem.Width -eq 48)

    # --- Search bar stays fixed across rail states ---
    Check "Search bar did not move with rail state" ($search.Location.X -eq $searchXBefore)

    # --- Context-sensitive enable/disable ---
    Check "Search disabled on Home (default)" (-not $searchBox.Enabled)
    NavigateTo "Apps"; Pump-Duration 120
    Check "Search enabled on Apps" ($searchBox.Enabled)
    $searchBox.Text = "foo"
    Check "Search text captured" ($toolbar.GetSearchText() -eq "foo")
    NavigateTo "Home"; Pump-Duration 120
    Check "Search cleared on section change" ($toolbar.GetSearchText() -eq "")
    Check "Search disabled on Home" (-not $searchBox.Enabled)
    NavigateTo "Updates"; Pump-Duration 120
    Check "Search disabled on Updates" (-not $searchBox.Enabled)
    NavigateTo "Appearance"; Pump-Duration 120
    Check "Search disabled on Appearance" (-not $searchBox.Enabled)
    NavigateTo "Profiles"; Pump-Duration 120
    Check "Search enabled on Profiles" ($searchBox.Enabled)
    NavigateTo "Wallpapers"; Pump-Duration 120
    Check "Search enabled on Wallpapers" ($searchBox.Enabled)
    NavigateTo "Logs"; Pump-Duration 120
    Check "Search enabled on Logs" ($searchBox.Enabled)
    NavigateTo "Settings"; Pump-Duration 120
    Check "Search enabled on Settings" ($searchBox.Enabled)
    NavigateTo "Home"; Pump-Duration 120
    Check "Search bar still fixed after navigation" ($search.Location.X -eq $searchXBefore)

    # --- Navigation + Home dashboard ---
    NavigateTo "Apps"
    Pump-Duration 150
    Check "Content shows Apps view" ($contentPanel.Controls.Count -gt 0 -and $contentPanel.Controls[0].Text -eq "Apps")
    NavigateTo "Home"
    Pump-Duration 200
    $root = $contentPanel.Controls[0]
    $hasHeading = $false
    foreach ($c in $root.Controls) { if ($c.Text -eq "Welcome to Strawberry Windows") { $hasHeading = $true } }
    Check "Home dashboard shows welcome heading" $hasHeading

    # --- Real render (catches OnPaint errors) ---
    $closer = New-Object System.Windows.Forms.Timer
    $closer.Interval = 1000
    $closer.add_Tick({ $form.Close(); $closer.Stop() }.GetNewClosure())
    $closer.Start()
    $form.ShowDialog()

    $paintErrors = @($Error | Where-Object {
        $_.Exception.Message -match 'op_Subtraction|OnPaint|Object\[\]|Rectangle|Cannot convert null to type.*Color|Icon asset missing'
    })
    Check "No paint/theme/missing-icon errors during render" ($paintErrors.Count -eq 0)

    Write-Host ""
    Write-Host "----------------------------------------"
    Write-Host "PASSED: $script:passes   FAILED: $script:failures"
    Write-Host "----------------------------------------"
    if ($script:failures -gt 0) { Write-Host "RESULT: FAILED" -ForegroundColor Red; exit 1 }
    else { Write-Host "RESULT: ALL CHECKS PASSED" -ForegroundColor Green; exit 0 }
}
catch {
    Write-Host ""
    Write-Host "CRITICAL INITIALIZATION FAILURE: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host $_.ScriptStackTrace -ForegroundColor Red
    Write-Host "RESULT: FAILED" -ForegroundColor Red
    exit 1
}