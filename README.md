# JagodaWindowsSetup (Strawberry Windows)

**Complete, accurate documentation of the project as it exists in the repository.**  
This README is generated from the actual source code — no placeholder or aspirational content.

---

## Overview

**JagodaWindowsSetup** (also referred to as **Strawberry Windows**) is a PowerShell-based automation framework for Windows 10 and Windows 11 that provides:

- **Program installation** — MSI, EXE, Winget, and direct-download installers with verification and cooldown
- **Program uninstallation** — Registry + AppX detection, MSI/EXE/AppX/Winget command resolution, execution with timeout, verification, and managed store
- **Theme management** — Four accent themes (Pink, Blue, Yellow, Green) applied via Windows registry + DWM, with explorer restart
- **Wallpaper management** — JPG wallpapers from `DATA/Photos` applied via `SystemParametersInfo`
- **System information** — CPU, GPU, RAM, disk, uptime, OS build, admin status (GUI and CLI)
- **Custom profiles** — User-created installation profiles persisted to JSON
- **OBZ addon** — Independent module for discovering/installing applications from a network directory (`http://192.168.254.22/instalacije/`)
- **Custom Link Sources** — Generic user-defined download-directory sources (JSON store, directory listing parsing, installer download + execution)
- **Global Search** — Search service with providers for Apps, Profiles, Wallpapers, Logs, Settings sections, with debounced suggestions
- **Redesigned GUI** — New WinForms GUI with navigation rail, application toolbar, theming services, settings, views (Home, Apps, Add Your Links, Profiles, Wallpapers, Updates, Logs, Appearance, Settings)

**Supported OS:** Windows 10 (build < 22000), Windows 11 (build >= 22000)  
**Required PowerShell:** 5.1+  
**Architecture:** Modular, shared-core design. OS-specific entry points (`Windows10/`, `Windows11/`) load shared modules from `Core/`. A redesigned GUI layer (`GUI/`) sits alongside the legacy MVC GUI.

---

## Entry Points

| File | Purpose |
|------|---------|
| `START/START.bat` / `START/START.ps1` | Primary user launcher. Checks Windows + PowerShell 5.1+, loads `START/Config.ps1`, starts GUI (`GUI/MainMenu.ps1`). Requires elevation. |
| `START/install.ps1` | Runs from START folder; requests admin and invokes `main.ps1`. |
| `START/PinkSetup.ps1` | CLI menu (wallpaper, theme, programs, specs, complete install) using shared Core modules. |
| `main.ps1` | OS router. Detects OS via `Get-WindowsVersion` (Core/Model.ps1), logs to `Logs/main.log`, launches `Windows10/install.ps1` or `Windows11/install.ps1`. |
| `Windows10/install.ps1` | Elevation, loads Core modules + `Windows10/Config.ps1`, calls `Run-Installation`. |
| `Windows11/install.ps1` | Same pattern for Windows 11. |
| `GUI/MainMenu.ps1` | Legacy WinForms GUI entry (MVC: Model/View/Controller). |
| `GUI/Core/Application/GUIApplication.ps1` | New GUI application entry point. `Run-GUIApplication` initializes services, loads resources/settings, builds the main window, shows it. `Initialize-MainWindow` builds the navigation rail + toolbar + content panels. |
| `TestRedesign.ps1` | Layout / navigation rail test script. Verifies native title bar, toolbar, collapsed-by-default rail, expand/collapse, view switching, Home dashboard, and real rendering. Exits nonzero on failure. |

---

## Complete Directory Structure

```
JagodaWindowsSetup/
├── main.ps1                          # OS router entry point
├── README.md
├── .gitignore
├── TestRedesign.ps1                  # Layout / navigation rail test
│
├── START/                            # Portable launcher folder
│   ├── START.bat                     # Batch wrapper for START.ps1
│   ├── START.ps1                     # Main launcher (elevation, checks, loads GUI)
│   ├── PinkSetup.ps1                 # CLI menu (wallpaper, theme, programs, specs)
│   ├── install.ps1                   # Elevates and calls main.ps1
│   ├── Config.ps1                    # START-specific config (paths, version)
│   ├── service.conf.lock             # Empty lock file
│   ├── system.conf.lock              # Empty lock file
│   ├── Logs/                         # START-specific logs
│   │   └── LogsForApp/
│   │       └── ManagedPrograms.json
│
├── Core/                             # SHARED CORE (used by Windows10, Windows11, GUI, CLI)
│   ├── Controller.ps1                # Get-SelectedApps, Show-MainMenu, Show-OSSpecs, Run-Installation (CLI controller)
│   ├── Installer.ps1                 # Compat shim -> Core/Installers/Programs.ps1
│   ├── InstallerHelpers.ps1          # Get-InstallCooldownSeconds, Invoke-InstallCooldown (5s default, log + countdown)
│   ├── Logging.ps1                   # Write-AppLog (Activity.log, Installation.log, Errors.log; levels INFO/SUCCESS/WARNING/ERROR)
│   ├── Model.ps1                     # Get-WindowsVersion (build>=22000=Win11), Get-OSConfig (loads Windows10/11 Config.ps1)
│   ├── Paths.ps1                     # Get-ProjectRoot (walks up to main.ps1), $Global:ProjectRoot/DataFolder/PhotosFolder/LogsFolder
│   ├── ProgramDatabase.ps1           # Wrapper -> DATABASE/ProgramDatabase.ps1
│   ├── UiHelpers.ps1                 # Invoke-UiRefresh (Application.DoEvents), Wait-ProcessWithUiRefresh (1s poll + UI refresh, 5-min default timeout)
│   │
│   ├── CustomLinkSources/            # Generic user-defined download-directory sources (JSON store)
│   │   ├── CustomLinkSourceDatabase.ps1      # Store CRUD: Initialize/Read/Save-CustomLinkSourceDatabase, Get/Add/Update/Remove/Set-CustomLinkSource(-Enabled), ConvertTo-CustomLinkSourceObject
│   │   ├── CustomLinkSourceProvider.ps1      # Directory listing: ConvertFrom-CustomLinkSourceDirectoryListing, Get-CustomLinkSourceInstallerLinks, Get-CustomLinkSourcesInstallerLinks
│   │   ├── CustomLinkSourceApplicationDatabase.ps1 # In-memory app store: New/Get/Set/Add/Remove-CustomLinkSourceApplication, Refresh-CustomLinkSourceApplications
│   │   └── CustomLinkSourceInstaller.ps1     # Install flow: Install-CustomLinkSourceApplication, Get/Test-CustomLinkSourceInstallerFile, Get-CustomLinkSourceSilentArguments, Test-CustomLinkSourceAppInstalled, Write-CustomLinkSourceLog
│   │
│   ├── GlobalSearch/                 # Global search service
│   │   ├── GlobalSearchService.ps1           # Initialize-GlobalSearchService, Search-GlobalSearch, Get/Has-GlobalSearchServiceProvider(-Count/-Sections)
│   │   ├── GlobalSearchProviderRegistry.ps1  # Register/Get/Has/Unregister/Clear-GlobalSearchProvider, Get-GlobalSearchProviderSections/Count
│   │   ├── GlobalSearchSuggestionManager.ps1 # class GlobalSearchSuggestionManager (debounce 300ms, RequestSearch/TryExecutePending/ExecuteNow)
│   │   ├── Models/
│   │   │   ├── GlobalSearchProvider.ps1      # class GlobalSearchProvider (Id, Section, Search, GetItemDetails)
│   │   │   ├── GlobalSearchQuery.ps1         # class GlobalSearchQuery (Text, Section, Filters, Timestamp, IsEmpty, GetNormalizedText)
│   │   │   └── GlobalSearchResult.ps1        # class GlobalSearchResult (Section, ItemId, Title, Subtitle, Icon, Score, Action, Metadata)
│   │   └── Providers/
│   │       ├── AppsSearchProvider.ps1
│   │       ├── LogsSearchProvider.ps1
│   │       ├── ProfilesSearchProvider.ps1
│   │       ├── SettingsSearchProvider.ps1
│   │       └── WallpapersSearchProvider.ps1
│   │
│   ├── Installers/                   # Installation engine (modules 01-06)
│   │   ├── 01_Configuration.ps1      # OS detection, folders, TLS, InstallerSettings (InstallCooldownSeconds=5)
│   │   ├── 02_UiHelpers.ps1          # Thin shim -> Core/UiHelpers.ps1
│   │   ├── 03_AppDetection.ps1       # Find-InstalledApp (registry Uninstall + AppX)
│   │   ├── 04_Download.ps1           # Get-ProgramInstaller (WebClient, .partial, MinBytes, 10-min timeout)
│   │   ├── 05_Winget.ps1             # Test-Winget, Install-WithWinget (sync, 15-min timeout, --silent --exact)
│   │   ├── 06_InstallApplication.ps1 # Install-OneApp, Install-Programs (MSI/EXE/Winget + verification + cooldown)
│   │   └── Programs.ps1              # Loader: validates & dot-sources 01-06 + Core/UiHelpers.ps1 + Core/InstallerHelpers.ps1
│   │
│   ├── Uninstallers/                 # Uninstallation engine (modules 01-07)
│   │   ├── 01_Configuration.ps1      # UninstallerSettings (timeouts, enable flags for AppX/MSI/EXE/Winget)
│   │   ├── 02_RegistryDetection.ps1  # Get-InstalledProgramsFromRegistry, Get-AllInstalledProgramsFromRegistry, Find-InstalledAppByRegistry
│   │   ├── 03_AppXDetection.ps1      # Get-InstalledProgramsFromAppx, Get-AllInstalledProgramsFromAppx, Find-InstalledAppByAppx
│   │   ├── 04_UninstallCommandResolver.ps1 # Resolve-UninstallCommand (MSI/AppX/EXE/Winget), Find-InstalledProgramFromDbApp
│   │   ├── 05_UninstallExecution.ps1 # Execute-UninstallCommand, Stop-RunningAppProcesses, Execute-WingetUninstall
│   │   ├── 06_UninstallVerification.ps1 # Verify-Uninstall, Verify-AppxUninstall, Verify-MsiUninstall
│   │   ├── 07_UninstallLogging.ps1   # Write-UninstallLog, managed store (ManagedPrograms.json), Register/Unregister-ManagedProgram
│   │   └── Uninstaller.ps1           # Loader: validates & dot-sources 01-07 + UiHelpers/InstallerHelpers; exports Uninstall-OneApp, Uninstall-MultipleApps
│   │
│   ├── OBZ/                          # Independent OBZ addon (network directory installer)
│   │   ├── OBZConfiguration.ps1      # $Global:OBZSettings (URL, DisplayNameOverrides, WingetIdOverrides, download folder, timeouts, TLS1.2)
│   │   ├── OBZApplicationDatabase.ps1 # Set-OBZApplicationDatabase, Get-OBZApplicationDatabase (in-memory cache)
│   │   ├── OBZApplicationProvider.ps1 # Get-OBZInstallerLinks (HTML parse), Update-OBZApplicationDatabase (fetch+cache)
│   │   ├── OBZInstaller.ps1          # Install-OBZApplication (download+execute, winget fallback, silent arg detection, firewall auto-allow)
│   │   ├── OBZSilentInstaller.ps1    # Get-OBZSilentArguments (Inno/NSIS/InstallShield/Wise/MSI detection)
│   │   └── OBZWinget.ps1             # Optional Winget support for OBZ (public/private app install, manifest generation)
│   │
│   ├── ThemeCatalog/
│   │   ├── ThemeEngine.ps1           # Set-ThemeDword, ConvertTo-WindowsColor, New-AccentPalette, Invoke-ThemeRefresh, Set-WindowsAccentTheme
│   │   └── ThemeManager.ps1          # Get-ThemeCatalog, Get-TargetThemeOS, Initialize-ThemeBackend, Get-ThemeDefinition, Invoke-Theme, Install-*Theme aliases
│   │
│   ├── SystemTools/Get-SystemSpecs.ps1 # Get-SystemSpecs, Test-IsWindows
│   └── Wallpapers/Wallpaper.ps1      # WALLPAPERS (SystemParametersInfo SPI_SETDESKWALLPAPER)
│
├── DATABASE/                         # Program definitions
│   ├── ProgramDatabase.ps1           # Loads all *.ps1 from DATABASE/Installers into $Global:Apps
│   └── Installers/
│       ├── Compression.ps1
│       ├── Development.ps1
│       ├── Media.ps1
│       ├── Messaging.ps1
│       ├── Office.ps1
│       ├── Utilities.ps1
│       ├── WebBrowsers.ps1
│       └── Programs.ps1
│
├── GUI/                              # Redesigned WinForms GUI (new architecture + legacy MVC)
│   ├── MainMenu.ps1                  # Legacy entry: loads Model/View/Controller, shows form
│   │
│   ├── Core/
│   │   ├── Application/
│   │   │   ├── GUIApplication.ps1    # Initialize-GUIApplication, Initialize-MainWindow, Run-GUIApplication, Resize-ImageForIcon
│   │   │   └── GUIInitializer.ps1    # Initialize-Services, Load-Resources, Load-UserSettings
│   │   └── Dependency/
│   │       └── ServiceRegistry.ps1   # RegisterService, GetService
│   │
│   ├── Controllers/
│   │   ├── AppsController.ps1
│   │   ├── FeatureController.ps1
│   │   ├── LogsSettingsController.ps1
│   │   ├── MainController.ps1
│   │   ├── NavigationController.ps1
│   │   ├── ProfilesController.ps1
│   │   ├── SettingsController.ps1
│   │   └── UpdatesController.ps1
│   │
│   ├── Integration/
│   │   ├── Adapters/
│   │   │   └── BackendResultAdapter.ps1   # Convert-InstallResult, Convert-UpdateStatus
│   │   └── Backend/
│   │       ├── BackendLoader.ps1          # Load-Backend (loads Core + DATABASE backend scripts)
│   │       ├── GUIBackendLoader.ps1       # Initialize-GUIBackend (loads CustomLinkSources backend)
│   │       ├── Apps/                      # AppsIntegration.ps1, InstallationProgressIntegration.ps1
│   │       ├── CustomLinkSources/         # CustomLinkSourcesIntegration.ps1
│   │       ├── Logs/                      # LogsIntegration.ps1
│   │       ├── OBZ/                       # OBZIntegration.ps1
│   │       ├── Profiles/                  # ProfilesIntegration.ps1
│   │       ├── System/                    # SystemInformationIntegration.ps1
│   │       ├── Updates/                   # UpdatesIntegration.ps1
│   │       ├── Wallpapers/                # WallpapersIntegration.ps1
│   │       └── WindowsTheme/              # WindowsThemeIntegration.ps1
│   │
│   ├── Repositories/
│   │   ├── FeatureSettingsRepository.ps1
│   │   └── SettingsRepository.ps1
│   │
│   ├── Services/
│   │   ├── Animation/AnimationManager.ps1
│   │   ├── ApplicationTheme/
│   │   │   ├── ApplicationThemeManager.ps1      # ApplyApplicationTheme, GetCurrentApplicationTheme (app UI only)
│   │   │   ├── ApplicationThemeAccentColorManager.ps1
│   │   │   └── ApplicationThemeColors.ps1
│   │   ├── IconManager.ps1                      # Initialize-IconManager, Get-Icon, Resize-Image, Preload-NavigationIcons, Clear-IconCache, Get-CachedIcons
│   │   ├── Localization/LocalizationManager.ps1
│   │   ├── Navigation/NavigationService.ps1     # Register-View, Set/Get-ContentPanel, Navigate-ToView/-Back, Get-ActiveView, Get-/Clear-NavigationHistory
│   │   ├── Notifications/NotificationService.ps1 # ShowNotification, ShowWarning, ShowSuccess
│   │   ├── Settings/
│   │   │   ├── SettingsManager.ps1              # LoadSettings, SaveSettings
│   │   │   └── FeatureManager.ps1               # IsEnabled, SetEnabled, GetAllFeatures, NotifyFeatureStateChanged
│   │   └── WindowsTheme/WindowsThemeManager.ps1 # ApplyWindowsTheme, GetCurrentWindowsTheme (system personalization)
│   │
│   ├── Utilities/
│   │   ├── ColorUtilities.ps1        # Convert-HexToColor, Get-ContrastColor
│   │   ├── ControlUtilities.ps1      # Set-ControlEnabled, Clear-ControlChildren
│   │   └── ValidationUtilities.ps1   # Test-NotEmpty, Test-ValidHexColor
│   │
│   ├── Components/
│   │   ├── ApplicationToolbar/ApplicationToolbar.ps1   # Full-width bar: nav toggle + search bar
│   │   ├── Buttons/                  # ActionButton, IconButton, StyledButton
│   │   ├── Cards/                    # ApplicationCard, BaseCard, SourceCard
│   │   ├── Dialogs/                  # ConfirmationDialog, MessageDialog, SourceDialog
│   │   ├── GlobalSearch/GlobalSearchDropdown.ps1
│   │   ├── Icons/DrawnIcons.ps1
│   │   ├── Inputs/TextField.ps1
│   │   ├── NavigationRail/           # NavigationRail.ps1, NavRailItem.ps1 (collapsible rail, 7 nav items + Settings)
│   │   ├── Notifications/ToastNotification.ps1
│   │   ├── SecondaryToolbar/SecondaryToolbar.ps1
│   │   ├── SettingsNavigation/SettingsNavigationControl.ps1
│   │   ├── Sidebar/                  # SidebarControl.ps1, SidebarItem.ps1
│   │   └── Toolbar/                  # ToolbarButton.ps1, ToolbarControl.ps1
│   │
│   ├── Views/
│   │   ├── MainWindow/               # Main shell form + panels
│   │   ├── Home/                     # Home dashboard ("Welcome to Strawberry Windows")
│   │   ├── Apps/
│   │   ├── AddYourLinks/
│   │   ├── Profiles/
│   │   ├── Wallpapers/
│   │   ├── Updates/
│   │   ├── Logs/
│   │   ├── Appearance/
│   │   ├── Settings/
│   │   └── WindowsTheme/
│   │
│   ├── Helpers/
│   │   └── SystemInformationFormatter.ps1 # Format-SystemInformation
│   │
│   ├── Models/                       # Legacy MVC models
│   │   ├── MainMenuModel.ps1         # Get-SystemInformation (OS, CPU, GPU, RAM, disk, uptime, admin, model)
│   │   └── ProfileModel.ps1          # JSON persistence for custom profiles (DATA/Profiles/CustomProfiles.json)
│   │
│   ├── Views/ (legacy MVC)
│   │   ├── MainMenuView.ps1          # Creates main form, adds MainMenuPanel + SystemInformationPanel
│   │   ├── MainMenuPanel.ps1         # Buttons: Profile Installer, Apps Installer, Theme Manager, Wallpaper Manager, Log Viewer, About, Exit
│   │   └── SystemInformationPanel.ps1 # System info display panel
│   │
│   ├── Controllers/ (legacy MVC)
│   │   ├── MainMenuController.ps1    # Initialize-MainMenuController (button clicks -> OtherWindows)
│   │   └── ProfileController.ps1     # CRUD + validation for custom profiles
│   │
│   └── OtherWindows/ (legacy MVC windows)
│       ├── About.ps1                 # About dialog
│       ├── AppsInstaller.ps1         # Dual-mode (Install/Uninstall)
│       ├── LoadInstallerBackend.ps1  # Loads Core logging/database/helpers + Programs.ps1 + ThemeManager.ps1; sets $Global:AutoMode=$true
│       ├── LogViewer.ps1             # Load-Log; combobox for log files
│       ├── ProfileInstaller.ps1      # Installation Manager: Create/Edit/Delete/Install custom profiles
│       ├── ThemeManager.ps1          # Shows themes from Get-ThemeCatalog, applies via Invoke-Theme
│       ├── WallpaperManager.ps1      # Lists JPG wallpapers from DATA/Photos
│       └── LogsView.ps1              # Logs view
│
├── Windows10/                        # Windows 10 specific
│   ├── Config.ps1                    # $Global:PinkRoot/Work/Config/WindowsConfig/Environment (EnableWidgets=$false)
│   ├── install.ps1                   # Entry (elevation, Core modules, Run-Installation)
│   └── Themes/
│       ├── BlueTheme.ps1
│       ├── GreenTheme.ps1
│       ├── PinkTheme.ps1
│       └── YellowTheme.ps1
│
├── Windows11/                        # Windows 11 specific
│   ├── Config.ps1                    # $Global:PinkRoot/Work/Config/WindowsConfig/Environment (EnableWidgets=$true)
│   ├── install.ps1                   # Entry (elevation, Core modules, Run-Installation)
│   └── Themes/
│       ├── BlueTheme.ps1
│       ├── GreenTheme.ps1
│       ├── PinkTheme.ps1
│       └── YellowTheme.ps1
│
├── DATA/
│   ├── Photos/                       # Wallpaper images (.jpg)
│   ├── OBZ/
│   │   └── Downloads/                # OBZ installer downloads (created at runtime)
│   ├── CustomLinkSources/            # Custom link source store
│   │   ├── CustomLinks.json          # { Version, Sources: [ { Id, Name, Url, Enabled } ] }
│   │   └── Downloads/                # Custom link installer cache (created at runtime; e.g. cached.exe, valid.exe)
│   ├── Profiles/
│   │   └── CustomProfiles.json       # Custom user profiles (JSON, auto-created)
│   ├── Koncepti/                     # Concept documents (Prvi/Drugi/Treći/Četvrti/Peti Koncept.txt)
│   └── StrawberrySetupIcon/
│       └── StrawberrySetupIcon.png   # Application icon (used by new GUI window)
│
├── Logs/                             # Runtime logs (main.log, Activity.log, Errors.log, Installation.log, InstallationHistory.log, Uninstall.log, ManagedPrograms.json, per-app logs e.g. Google_Chrome.log, CustomLinkSourceInstallation.log)
├── logs/                             # Lowercase logs mirror
│   ├── Activity.log
│   ├── CustomLinkSourceInstallation.log
│   ├── main.log
│   ├── ManagedPrograms.json
│   ├── LogsForApp/
│   │   └── ManagedPrograms.json      # Duplicate managed store for uninstaller
│   └── LogsForWinget/
│       ├── InstallationHistory.log
│       └── VLC_Media_Player_Winget.log
│
├── Linux/
│   └── install.ps1                   # Empty placeholder
└── MacOS/
    └── install.ps1                   # Empty placeholder
│
└── TempOldGUI/                       # Legacy GUI backup
    └── GUI/                          # Controllers/, Helpers/, MainMenu.ps1, Models/, OtherWindows/, Views/
```

---

## Installation Engine (Shared — `Core/Installers/`)

**Single entry:** `Core/Installers/Programs.ps1` — validates all modules exist, loads `Core/InstallerHelpers.ps1` + `Core/UiHelpers.ps1`, then dot-sources modules **01–06** in order. Modules are loaded once; functions are not executed on load.

### Module 01 — Configuration (`01_Configuration.ps1`)
- Detects OS version (build >= 22000 → `Windows11`, else `Windows10`) into `$Global:OSVersion`
- Loads OS config (`Windows10/Config.ps1` or `Windows11/Config.ps1`) into `$Global:PinkConfig`
- Sets `$Global:DownloadFolder` (from config or `Downloads`), `$Global:LogFolder` (from config or `Logs`), creates both
- `$Global:InstallerSettings.InstallCooldownSeconds = 5` (default)
- Enforces TLS 1.2

### Module 02 — UI Helpers (`02_UiHelpers.ps1` + `Core/UiHelpers.ps1`)
- `Invoke-UiRefresh` — calls `[System.Windows.Forms.Application]::DoEvents()` if WinForms loaded
- `Wait-ProcessWithUiRefresh -Process -TimeoutMs` — polls process every 1s, calls `Invoke-UiRefresh`, kills on timeout (default 5 min)

### Module 03 — App Detection (`03_AppDetection.ps1`)
- `Find-InstalledApp -Pattern` — searches registry Uninstall (HKLM/HKCU, 64/32-bit) + AppX packages (`Get-AppxPackage`). Returns first match with `DisplayName`, `DisplayVersion`, `PackageFullName`.

### Module 04 — Download (`04_Download.ps1`)
- `Get-ProgramInstaller -App` — downloads via `System.Net.WebClient` with Chrome User-Agent
- 10-minute timeout (`DownloadFileTaskAsync` + `Wait(600000)`)
- Stages to `.partial` file, validates `MinBytes` before `Move-Item` to final name
- Returns full installer path

### Module 05 — Winget (`05_Winget.ps1`)
- `Test-Winget` — caches `winget --version` result
- `Install-WithWinget -App` — synchronous winget install:
  - Args: `install --id <WingetID> --exact --silent --accept-package-agreements --accept-source-agreements --disable-interactivity`
  - 15-minute timeout (900000 ms), polls with `Invoke-UiRefresh`
  - Logs to `<App>_Winget.log` in `$LogFolder`
  - Accepts exit codes 0, 3010, 1641
- **Used only on Windows 10 path** (`$Global:OSVersion -ne "Windows11"`) when winget is available; falls back to classic installer on failure.

### Module 06 — Application Installation (`06_InstallApplication.ps1`)
- `Install-OneApp -App -Index -Total` — single application install flow:
  1. Pre-check: `Find-InstalledApp $App.Match` — if installed and `$Global:AutoMode`, skip
  2. Try Winget (if `Test-Winget` and `$App.WingetID`): `Install-WithWinget`, then verify (10 retries × 3s)
  3. Fallback: classic installer — requires `$App.URL`
     - Mode selection: Interactive (1) or Automatic (2) — in `$Global:AutoMode` forces Automatic
     - Download: `Get-ProgramInstaller`
     - `Unblock-File`, auto-trust code-signing publisher to `TrustedPublisher` store
     - MSI: `msiexec /i <path> <SilentArguments> /L*v <log>`
     - EXE: `Start-Process <path> <SilentArguments|InteractiveArguments>` + `Wait-ProcessWithUiRefresh` (5 min)
     - Accepts exit codes: 0, 1641, 3010, 1, 2, 3
     - Verification: 6 retries × 3s `Find-InstalledApp`
     - Firewall auto-allow for installer
  4. Logs to `InstallationHistory.log` (SUCCESS/FAILED)
  5. **Cooldown:** `Invoke-InstallCooldown` in `finally` block (5s default, countdown + UI refresh)
- `Install-Programs` — interactive CLI menu:
  - Options: Install All, or individual apps (hardcoded numbers: 1=All, 2=Chrome, 4=VLC, 5=LibreOffice, 6=7-Zip, 7=Python 3.14)
  - Progress: `Progress: X of Y`, `INSTALL PROGRESS: Index/Total`

### Cooldown (`Core/InstallerHelpers.ps1`)
- `Get-InstallCooldownSeconds` — reads from `$Global:InstallerSettings.InstallCooldownSeconds` → `$Global:WindowsConfig.InstallCooldownSeconds` → `$Global:PinkConfig.InstallCooldownSeconds` → default 5
- `Invoke-InstallCooldown -AppName` — logs (via `Write-AppLog` if available), prints countdown with `Invoke-UiRefresh` each second, skips if 0

### Logging (`Core/Logging.ps1`)
- `Write-AppLog -Message -Level (INFO|SUCCESS|WARNING|ERROR) -LogType (ACTIVITY|INSTALLATION|ERROR)`
- Files: `Activity.log`, `Installation.log`, `Errors.log` in `$Global:StrawberryLogDirectory` (`Logs/`)
- ERROR level also written to `Errors.log` regardless of LogType

---

## Custom Link Sources (Shared — `Core/CustomLinkSources/`)

Generic, user-defined download-directory sources. Completely independent of OBZ. Reads/writes a JSON store at `DATA/CustomLinkSources/CustomLinks.json`, discovers installers from directory listings, downloads and executes them.

**Store:** `DATA/CustomLinkSources/CustomLinks.json` — `{ Version: 1, Sources: [ { Id, Name, Url, Enabled } ] }`  
**Downloads:** `DATA/CustomLinkSources/Downloads/` (created at runtime)  
**Log:** `Logs/CustomLinkSourceInstallation.log`

### Database (`CustomLinkSourceDatabase.ps1`)
- `Get-CustomLinkSourceStorePath -Path` — resolves `DATA/CustomLinkSources/CustomLinks.json`
- `New-EmptyCustomLinkSourceStore` — `{ Version=1, Sources=@() }`
- `Initialize-CustomLinkSourceDatabase -Path` — creates store file if missing
- `Read-CustomLinkSourceDatabase -Path` — parses JSON into `{ Version, Sources }` objects
- `ConvertTo-CustomLinkSourceObject -Raw` — validates Id/Name/Url (http/https absolute)
- `Save-CustomLinkSourceDatabase -Store -Path` — atomic write via `.tmp` + `Move-Item`
- `Get-CustomLinkSources -Path` — returns enabled/all sources
- `Get-CustomLinkSourceById -Id -Path`
- `Add-CustomLinkSource -Name -Url [-Enabled] [-Id] [-Path]` — GUID-generated Id, rejects duplicate URL
- `Update-CustomLinkSource -Id [-Name] [-Url] [-Enabled] [-Path]`
- `Remove-CustomLinkSource -Id -Path`
- `Set-CustomLinkSourceEnabled -Id -Enabled -Path`

### Provider (`CustomLinkSourceProvider.ps1`)
- `ConvertFrom-CustomLinkSourceDirectoryListing -Html -BaseUrl` — parses `<a href>` anchors, skips fragments/queries/parent dirs, accepts `.exe`/`.msi`, resolves absolute URLs, dedupes by URL
- `Get-CustomLinkSourceInstallerLinks -Source -TimeoutSeconds` — `Invoke-WebRequest` listing, parses, returns `{ Success, SourceId, SourceName, Installers, ErrorMessage }`
- `Get-CustomLinkSourcesInstallerLinks -Path -TimeoutSeconds` — iterates all sources

### Application Database (`CustomLinkSourceApplicationDatabase.ps1`)
- In-memory store `$Global:CustomLinkSourceApplicationDatabase` (hashtable keyed by stable Id)
- `Get-CustomLinkSourceApplicationStableId -SourceId -DownloadUrl` — MD5 of `SourceId|url`
- `ConvertTo-CustomLinkSourceApplicationName -FileName` — inserts spaces before capitals
- `New-CustomLinkSourceApplicationObject -SourceId -SourceName -FileName -DownloadUrl -InstallerType [-Name]`
- `Initialize-CustomLinkSourceApplicationDatabase`
- `Get-CustomLinkSourceApplications` / `Get-CustomLinkSourceApplicationById -Id` / `Get-CustomLinkSourceApplicationsBySource -SourceId`
- `Set-CustomLinkSourceApplicationDatabase -Applications` / `Add-CustomLinkSourceApplication -Application` / `Remove-CustomLinkSourceApplicationsBySource -SourceId`
- `Refresh-CustomLinkSourceApplications -Path -TimeoutSeconds` — discovers + adds/updates/removes per source, returns summary

### Installer (`CustomLinkSourceInstaller.ps1`)
- `Write-CustomLinkSourceLog -Message -Level (INFO|SUCCESS|WARNING|ERROR)` — appends to `Logs/CustomLinkSourceInstallation.log`
- `Resolve-CustomLinkSourceApplicationReference -Id -Application`
- `Test-CustomLinkSourceDownloadUrl -DownloadUrl`
- `Test-CustomLinkSourceInstallerFile -Path` — validates header: EXE (`MZ`), MSI (`D0 CF 11 E0`)
- `Get-CustomLinkSourceInstallerFile -Application` — `.partial` staging, retries (2×, 3s), header validation, `Unblock-File`
- `Get-CustomLinkSourceSilentArguments -InstallerPath` — scans binary for Inno Setup (`/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-`), NSIS (`/S`), InstallShield (`/s /v"/qn"`), Wise (`/s`), MSI-based (`/quiet /norestart`)
- `Test-CustomLinkSourceAppInstalled -Application` — registry + AppX detection by Name/FileName
- `Install-CustomLinkSourceApplication -Id -Application [-Arguments]` — full flow:
  1. Resolve reference
  2. Validate download URL
  3. Skip if already installed
  4. Download + validate installer file
  5. MSI: `msiexec /i <path> /qn /norestart`; EXE: detected silent args (or caller args), retry without args on non-zero exit
  6. Success codes: 0, 1641, 3010
  7. Returns `{ Status, ExitCode, InstallerPath, ApplicationId, Message }`

### GUI Integration
- `GUI/Integration/Backend/CustomLinkSources/CustomLinkSourcesIntegration.ps1` — bridges Core CustomLinkSources to the GUI (Add Your Links view).

---

## Global Search (Shared — `Core/GlobalSearch/`)

Search service coordinating providers for navigation sections. Models, registry, service, and a debounced suggestion manager.

### Models
- `GlobalSearchProvider` (class) — `Id`, `Section`, `Search([GlobalSearchQuery])`, `GetItemDetails([string])`
- `GlobalSearchQuery` (class) — `Text`, `Section`, `Filters`, `Timestamp`, `IsEmpty()`, `GetNormalizedText()`
- `GlobalSearchResult` (class) — `Section`, `ItemId`, `Title`, `Subtitle`, `Icon`, `Score`, `Action` (scriptblock), `Metadata`, `HasAction()`, `InvokeAction()`

### Registry (`GlobalSearchProviderRegistry.ps1`)
- `Register-GlobalSearchProvider -Provider` — stores by `Provider.Section`
- `Get-GlobalSearchProvider -Section`
- `Has-GlobalSearchProvider -Section`
- `Get-GlobalSearchProviders` / `Get-GlobalSearchProviderSections` / `Get-GlobalSearchProviderCount`
- `Unregister-GlobalSearchProvider -Section` / `Clear-GlobalSearchProviderRegistry`

### Service (`GlobalSearchService.ps1`)
- `Initialize-GlobalSearchService` — registers 5 providers: Apps, Profiles, Wallpapers, Logs, Settings
- `Search-GlobalSearch -Query` — lazy-initializes, dispatches to section provider, returns results
- `Is-GlobalSearchServiceInitialized`, `Get-GlobalSearchServiceProvider(-Count/-Sections)`, `Has-GlobalSearchServiceProvider`

### Suggestion Manager (`GlobalSearchSuggestionManager.ps1`)
- class `GlobalSearchSuggestionManager` — `DebounceInterval` (default 300ms), `ActiveSection`, `CurrentResults`, `HasPending`, `IsDisabledSection` (Home/Updates/Appearance disabled)
- `SetActiveSection`, `RequestSearch` (debounced), `TryExecutePending`, `ExecuteNow`, `GetResults`, `Clear`, `Dispose`
- Search executor calls `Search-GlobalSearch`

### Providers
- `AppsSearchProvider`, `ProfilesSearchProvider`, `WallpapersSearchProvider`, `LogsSearchProvider`, `SettingsSearchProvider` — each searches its section via the corresponding GUI integration backend.

---

## Uninstallation Engine (Shared — `Core/Uninstallers/`)

**Single entry:** `Core/Uninstallers/Uninstaller.ps1` — validates modules 01–07, loads `UiHelpers.ps1` + `InstallerHelpers.ps1`, dot-sources all modules, exports `Uninstall-OneApp` and `Uninstall-MultipleApps`.

### Module 01 — Configuration (`01_Configuration.ps1`)
- OS detection (same as installer)
- Loads OS config
- `$Global:UninstallLogFolder` (from config or `Logs`)
- `$Global:UninstallerSettings`: `UninstallTimeoutMs = 600000` (10 min), `VerificationRetries = 6`, `VerificationDelaySeconds = 3`, `EnableAppxUninstall = $true`, `EnableMsiUninstall = $true`, `EnableExeUninstall = $true`, `EnableWingetUninstall = $true`
- TLS 1.2

### Module 02 — Registry Detection (`02_RegistryDetection.ps1`)
- `Get-RegistryUninstallPaths` — 4 registry paths (HKLM/HKCU 64/32-bit)
- `Find-InstalledAppByRegistry -Pattern` — first match
- `Get-AllInstalledProgramsFromRegistry` — all entries with `DisplayName`
- `Get-InstalledProgramsFromRegistry -Pattern` — filtered

### Module 03 — AppX Detection (`03_AppXDetection.ps1`)
- `Find-InstalledAppByAppx -Pattern` — first match via `Get-AppxPackage`
- `Get-AllInstalledProgramsFromAppx` — all AppX packages
- `Get-InstalledProgramsFromAppx -Pattern` — filtered

### Module 04 — Uninstall Command Resolver (`04_UninstallCommandResolver.ps1`)
- `Resolve-UninstallCommand -ProgramName -InputProgram` — returns command object (`ProgramName`, `DisplayName`, `Command`, `Arguments`, `IsAppx`, `IsMsi`, `IsExe`, `IsWinget`, `PackageFullName`, `Source`, `ProductCode`)
- Resolution order: AppX → MSI → EXE → Winget
- `Resolve-WingetUninstallCommand -WingetId`
- `Find-InstalledProgram -Pattern` — combines registry + AppX
- `Find-InstalledProgramFromDbApp -DbApp` — multi-strategy match (WingetID → Match → Name → Publisher+Name)

### Module 05 — Uninstall Execution (`05_UninstallExecution.ps1`)
- `Execute-UninstallCommand` — runs command, waits with `Invoke-UiRefresh` (1s poll), 10-min timeout:
  - AppX: `Remove-AppxPackage` directly
  - Winget: `Execute-WingetUninstall`
  - MSI/EXE: `Start-Process` + `WaitForExit` + `Invoke-UiRefresh`
  - Success codes: 0, 1641, 3010, 1, 2, 3, **1605** (product not installed — safe for multi-component apps like Python)
- `Stop-RunningAppProcesses` — finds processes by name, tries `CloseMainWindow`, then `Kill` after 2s

### Module 06 — Uninstall Verification (`06_UninstallVerification.ps1`)
- `Verify-Uninstall -ProgramName` — 6 retries × 3s, checks `Find-InstalledProgram`
- `Verify-AppxUninstall -PackageFullName` — 6 retries × 3s, checks `Get-AppxPackage`
- `Verify-MsiUninstall -ProductCode` — 6 retries × 3s, checks registry `PSChildName == ProductCode`

### Module 07 — Uninstall Logging + Managed Store (`07_UninstallLogging.ps1`)
- `Get-UninstallStorePath` — `$Global:StrawberryLogDirectory/ManagedPrograms.json` (or `Logs/ManagedPrograms.json`)
- `Get-UninstallLogPath` — `Uninstall.log` in same folder
- `Read-ManagedStore` / `Write-ManagedStore` — JSON array of managed programs
- `Register-ManagedProgram` — upsert by `Name`
- `Unregister-ManagedProgram` — remove by `Name`
- `Write-UninstallLog` — structured entry: `[timestamp] [UNINSTALL] [STATUS] [computer] [user] ProgramName [ExitCode] [Command] [Message]`; also calls `Write-AppLog`
- `Get-ManagedPrograms` — cross-references store with currently installed programs (registry + AppX), returns `Installed` + `CurrentVersion`
- `Get-AllInstalledPrograms` — registry + AppX combined
- `Get-InstalledPrograms -Pattern` — filtered

### Public Functions (`Uninstaller.ps1`)
- `Uninstall-OneApp -ProgramName -InputProgram -Silent` — full flow: resolve → stop processes → execute → verify → unregister managed program → write log; returns result object
- `Uninstall-MultipleApps -Programs -Silent` — expands apps with `InstalledPrograms` property, runs `Uninstall-OneApp` each, prints progress and summary

### GUI Access
- `GUI/OtherWindows/AppsInstaller.ps1` — **Uninstall mode** (button "Switch to Uninstall Mode"); loads `Core/Uninstallers/Uninstaller.ps1`, calls `Uninstall-MultipleApps -Silent`

---

## Theme System (Shared — `Core/ThemeCatalog/`)

### ThemeEngine.ps1 (Low-level)
- `Set-ThemeDword -Path -Name -Value` — creates key if missing, writes DWORD
- `ConvertTo-WindowsColor -Color` — `#RRGGBB` → signed 32-bit ABGR (0xFFBBGGRR)
- `New-AccentPalette -Color` — 8-factor palette (0.75–1.20) → byte[32] for `AccentPalette` registry value
- `Invoke-ThemeRefresh -OS` — `SendMessageTimeout` (WM_SETTINGCHANGE, "ImmersiveColorSet") + `Stop-Process explorer` + restart
- `Set-WindowsAccentTheme -Name -Color -DisplayColor -OS` — writes to Personalize/DWM/Explorer Accent registry keys + calls `Invoke-ThemeRefresh`

### ThemeManager.ps1 (Catalog + Dispatch)
- `Get-ThemeCatalog` — returns 4 themes: Pink (`#FF69B4`), Blue (`#1E90FF`), Yellow (`#FFD700`), Green (`#32CD32`)
- `Get-TargetThemeOS` — uses `Get-WindowsVersion` or build check
- `Initialize-ThemeBackend -OS` — loads `ThemeEngine.ps1`
- `Get-ThemeDefinition -ThemeId` — validates theme exists
- `Invoke-Theme -ThemeId -OS` — dispatches to OS wrapper or fallback to `Set-WindowsAccentTheme` directly
- Backward-compatible aliases: `Install-PinkTheme`, `Install-BlueTheme`, `Install-YellowTheme`, `Install-GreenTheme`

### OS Theme Wrappers (`Windows10/Themes/*.ps1`, `Windows11/Themes/*.ps1`)
- Thin wrappers: define `Invoke-<Color>Theme -OS` that calls `Invoke-Theme -ThemeId <Color> -OS $OS`

---

## Wallpaper System (`Core/Wallpapers/Wallpaper.ps1`)
- `WALLPAPERS` — uses `SystemParametersInfo` (SPI_SETDESKWALLPAPER = 0x0014, SPIF_UPDATEINIFILE | SPIF_SENDCHANGE = 0x01 | 0x02)
- GUI: `GUI/OtherWindows/WallpaperManager.ps1` — lists JPG files from `DATA/Photos`

---

## System Information (`Core/SystemTools/Get-SystemSpecs.ps1`, `GUI/Models/MainMenuModel.ps1`)
- `Get-SystemSpecs` — returns hashtable: OS, Platform, IsWindows, ComputerName, UserName, Is64Bit, PowerShell
- `Get-SystemInformation` (GUI Model) — detailed: OS Caption/Version/Build, ComputerName/Model, Username, CPU Name, GPU Name, RAM (GB), Disk Free/Size (GB), Architecture, PowerShellVersion, Uptime (days/hours/min), Administrator (Yes/No)
- `Format-SystemInformation` (GUI Helper) — formats for display

---

## Redesigned GUI (`GUI/`)

The new GUI uses a service-oriented architecture alongside the legacy MVC GUI (`GUI/MainMenu.ps1`, `GUI/Controllers/*`, `GUI/Models/*`, `GUI/Views/*`, `GUI/OtherWindows/*`).

### Application Entry (`GUI/Core/Application/`)
- `GUIApplication.ps1` — `Initialize-GUIApplication` (initializes services, loads resources/settings), `Initialize-MainWindow` (builds form, sets icon from `DATA/StrawberrySetupIcon/StrawberrySetupIcon.png`, builds navigation rail + toolbar + content panels, navigates to Home), `Run-GUIApplication` (runs the app), `Resize-ImageForIcon`
- `GUIInitializer.ps1` — `Initialize-Services` (loads Navigation, ApplicationTheme, WindowsTheme, Localization, Animation, Settings, FeatureManager, Notifications services), `Load-Resources` (theme palettes, accent colors, Windows themes, languages, resource dirs), `Load-UserSettings` (reads `GUI/Configuration/DefaultGUISettings.json`)
- `Core/Dependency/ServiceRegistry.ps1` — `RegisterService`, `GetService`

### Controllers
- `AppsController.ps1`, `FeatureController.ps1`, `LogsSettingsController.ps1`, `MainController.ps1`, `NavigationController.ps1`, `ProfilesController.ps1`, `SettingsController.ps1`, `UpdatesController.ps1`

### Integration (`GUI/Integration/`)
- `Backend/BackendLoader.ps1` — `Load-Backend` (loads Core + DATABASE backend scripts)
- `Backend/GUIBackendLoader.ps1` — `Initialize-GUIBackend` (loads CustomLinkSources backend, initializes DBs)
- `Backend/*/` — integration modules: Apps (`AppsIntegration.ps1`, `InstallationProgressIntegration.ps1`), CustomLinkSources, Logs, OBZ, Profiles, System (`SystemInformationIntegration.ps1`), Updates, Wallpapers, WindowsTheme
- `Adapters/BackendResultAdapter.ps1` — `Convert-InstallResult`, `Convert-UpdateStatus`

### Repositories
- `FeatureSettingsRepository.ps1`, `SettingsRepository.ps1`

### Services
- `Animation/AnimationManager.ps1`
- `ApplicationTheme/` — `ApplicationThemeManager.ps1` (`ApplyApplicationTheme`, `GetCurrentApplicationTheme` — app UI only), `ApplicationThemeAccentColorManager.ps1`, `ApplicationThemeColors.ps1`
- `IconManager.ps1` — `Initialize-IconManager`, `Get-Icon`, `Resize-Image`, `Preload-NavigationIcons`, `Clear-IconCache`, `Get-CachedIcons` (PNG 24×24, `Resources\Icons\Libraries\LetsIcons`, never substitutes letters)
- `Localization/LocalizationManager.ps1`
- `Navigation/NavigationService.ps1` — `Register-View`, `Set/Get-ContentPanel`, `Navigate-ToView`, `Navigate-Back`, `Get-ActiveView`, `Get-/Clear-NavigationHistory`, view instance caching
- `Notifications/NotificationService.ps1` — `ShowNotification`, `ShowWarning`, `ShowSuccess`
- `Settings/` — `SettingsManager.ps1` (`LoadSettings`, `SaveSettings`), `FeatureManager.ps1` (`IsEnabled`, `SetEnabled`, `GetAllFeatures`, `NotifyFeatureStateChanged`)
- `WindowsTheme/WindowsThemeManager.ps1` — `ApplyWindowsTheme`, `GetCurrentWindowsTheme` (system personalization, separate from app theme)

### Utilities
- `ColorUtilities.ps1` — `Convert-HexToColor`, `Get-ContrastColor`
- `ControlUtilities.ps1` — `Set-ControlEnabled`, `Clear-ControlChildren`
- `ValidationUtilities.ps1` — `Test-NotEmpty`, `Test-ValidHexColor`

### Components
- `ApplicationToolbar/ApplicationToolbar.ps1` — full-width bar: navigation toggle (square 48×48) + global search bar (upper-right, 280×32, pinned)
- `Buttons/` — `ActionButton`, `IconButton`, `StyledButton`
- `Cards/` — `ApplicationCard`, `BaseCard`, `SourceCard`
- `Dialogs/` — `ConfirmationDialog`, `MessageDialog`, `SourceDialog`
- `GlobalSearch/GlobalSearchDropdown.ps1`
- `Icons/DrawnIcons.ps1`
- `Inputs/TextField.ps1`
- `NavigationRail/` — `NavigationRail.ps1`, `NavRailItem.ps1` (collapsed-by-default rail, 7 nav items + Settings anchored bottom, expand/collapse to 64↔240 width)
- `Notifications/ToastNotification.ps1`
- `SecondaryToolbar/SecondaryToolbar.ps1`
- `SettingsNavigation/SettingsNavigationControl.ps1`
- `Sidebar/` — `SidebarControl.ps1`, `SidebarItem.ps1`
- `Toolbar/` — `ToolbarButton.ps1`, `ToolbarControl.ps1`

### Views (`GUI/Views/`)
- `MainWindow/` — main shell form + panels
- `Home/` — dashboard ("Welcome to Strawberry Windows")
- `Apps/`, `AddYourLinks/`, `Profiles/`, `Wallpapers/`, `Updates/`, `Logs/`, `Appearance/`, `Settings/`, `WindowsTheme/`

### Configuration
- `GUI/Configuration/DefaultGUISettings.json` — `language`, `baseTheme` (Light), `accentColor` (#FF69B4), `enableAnimations`, `enableNotifications`, `features` (Updates, Profiles, Apps, Wallpapers, Logs, Appearance)

### Theme Resources
- `GUI/ApplicationThemeResources/` — Accent, Dark, Light
- `GUI/WindowsThemeResources/` — Accent, Dark, Light

---

## Program Database (`DATABASE/`)

### `DATABASE/ProgramDatabase.ps1`
- Scans `DATABASE/Installers/*.ps1` (sorted by name)
- Each file returns array of hashtables/objects with properties: `Name`, `Number`, `Match`, `URL`, `File`, `Type` (MSI/EXE), `SilentArguments`, `InteractiveArguments`, `MinBytes`, `WingetID`, `Publisher`, etc.
- Aggregates into `$Global:Apps`

### Categories (`DATABASE/Installers/`)
- `Compression.ps1` — 7-Zip, etc.
- `Development.ps1` — Python, Git, etc.
- `Media.ps1` — VLC, etc.
- `Messaging.ps1` — Discord, Telegram, etc.
- `Office.ps1` — LibreOffice, etc.
- `Utilities.ps1` — various tools
- `WebBrowsers.ps1` — Chrome, Firefox, Edge, etc.
- `Programs.ps1` — additional entries

**App object properties used by engine:**
| Property | Purpose |
|----------|---------|
| `Name` | Display name |
| `Number` | Menu selection number |
| `Match` | Pattern for `Find-InstalledApp` (registry/AppX) |
| `URL` | Direct download URL |
| `File` | Local filename (saved in DownloadFolder) |
| `Type` | "MSI" or "EXE" |
| `SilentArguments` | Arguments for silent install |
| `InteractiveArguments` | Arguments for interactive install |
| `MinBytes` | Minimum file size validation |
| `WingetID` | Winget package ID (e.g., `Google.Chrome`) |
| `Publisher` | Publisher name (used for OBZ matching) |

---

## Custom Profiles (`GUI/Models/ProfileModel.ps1`, `GUI/Controllers/ProfileController.ps1`, `GUI/OtherWindows/ProfileInstaller.ps1`)

- **Storage:** `DATA/Profiles/CustomProfiles.json` (auto-created)
- **Profile structure:** `{ Name, Apps: [ { AppId, Source="Standard"|"OBZ", Name }, ... ] }`
- **Features:**
  - Create Profile: name + checkbox list (all apps from database, grouped by category, search, Select/Deselect All)
  - Edit Profile: rename + modify app selection
  - Delete Profile: confirmation dialog
  - Install Profile: validates references via `Resolve-ProfileApplications` (Standard → `$Global:Apps` by Number; OBZ → `Get-OBZApplicationById`), then runs `Install-OneApp` (Standard) or `Install-OBZApplication` (OBZ) with progress `X of Y`
  - Validation: unique names, min 1 app, no duplicate AppIds, all apps exist in source

---

## OBZ Addon (Independent — `Core/OBZ/`)

**Completely separate from standard installer.** Does not modify standard config. Discovers/installs from `http://192.168.254.22/instalacije/`.

### Configuration (`OBZConfiguration.ps1`)
- `$Global:OBZSettings`:
  - `ApplicationDirectoryUrl = "http://192.168.254.22/instalacije/"`
  - `DisplayNameOverrides`: `OBZ32OcsPackage`/`OBZ64OcsPackage` → `"OCS Inventory NG Agent"`
  - `WingetIdOverrides`: (empty by default, commented examples)
  - Messages: `LoadingApplications`, `NoApplicationsAvailable`, `ServerUnavailable`, `FailedToRetrieveApplicationList`, `InstallationError`
  - `DownloadFolder = "DATA/OBZ/Downloads"`
  - `DownloadTimeoutSeconds = 60`, `DownloadRetries = 2`, `RetryDelaySeconds = 3`
  - `ServerTimeoutSeconds = 30`, `RequestTimeoutSeconds = 60`
  - TLS 1.2

### Application Provider (`OBZApplicationProvider.ps1`)
- `Get-OBZInstallerLinks -Html -BaseUrl` — parses HTML directory listing:
  - Matches `<a href="...">`, ignores `?`, `#`, `/`, `..`, absolute URLs
  - Decodes URL-encoded filenames
  - Accepts `.exe` and `.msi`
  - Returns objects: `FileName`, `DownloadUrl`, `InstallerType`
- `Update-OBZApplicationDatabase` — `Invoke-WebRequest` (30s timeout), validates HTML has anchors, parses, calls `Set-OBZApplicationDatabase`
  - Returns: `Status` (Success/ServerUnavailable/ParseFailure), `Count`, `Message`, `Applications`
  - On failure: preserves previous valid list

### Application Database (`OBZApplicationDatabase.ps1`)
- `Set-OBZApplicationDatabase -Applications` — stores in `$script:OBZApplicationDatabase`
- `Get-OBZApplicationDatabase` — returns stored array
- `Get-OBZApplication -Index` — by array index
- `Get-OBZApplicationById -Id` — by `Id` property (filename without extension)

### Installer Backend (`OBZInstaller.ps1`)
- **Separate logging:** `Logs/OBZInstallation.log` + console output (`Write-OBZLog`)
- `Resolve-OBZApplicationReference -Id -Application` — validates against current database only
- `Test-OBZDownloadUrl` — ensures URL is absolute HTTP(S) and starts with configured base URL
- `Test-OBZInstallerFile` — validates file header: EXE (`MZ`), MSI (`D0 CF 11 E0`)
- `Test-OBZAppInstalled` — uses uninstaller registry + AppX detection; matches by Name, DisplayName, filename, or `DisplayNameOverrides`
- `Get-OBZInstallerFile` — downloads to OBZ DownloadFolder, `.partial` staging, retries (2×, 3s delay), validates header, caches valid files
- `Get-OBZSilentArguments` — scans installer binary for signatures:
  - Inno Setup → `/VERYSILENT /SUPPRESSMSGBOXES /NORESTART /SP-`
  - NSIS (Nullsoft) → `/S`
  - InstallShield → `/s /v"/qn"`
  - Wise → `/s`
  - Windows Installer/MSI-based → `/quiet /norestart`
  - Unknown → empty (launches normally)
- `Install-OBZApplication -Id -Application -Arguments` — full flow:
  1. Resolve reference from database
  2. Pre-install check: `Test-OBZAppInstalled` → returns `Skipped`
  3. **Try Winget first** (if `winget.exe` exists and app has `WingetID` from `WingetIdOverrides` or database)
  4. Download: `Get-OBZInstallerFile`
  5. Auto-trust publisher → `TrustedPublisher` store
  6. Auto-allow firewall for installer
  7. Execute:
     - MSI: `msiexec /i <path> /qn /norestart`
     - EXE: detected silent args (or caller-provided) → `Start-Process -Wait`; if silent fails (non-zero), retries without args
  8. Post-install: auto-allow firewall for `C:\Program Files\AKD\*.exe` (Certilia Signer)
  9. Success codes: 0, 1641, 3010
  10. Returns result: `Status` (Success/Error/Skipped), `ExitCode`, `InstallerPath`, `Message`

### Silent Installer (`OBZSilentInstaller.ps1`)
- `Get-OBZSilentArguments -InstallerPath` → string[] (same as OBZInstaller)

### Winget Support (`OBZWinget.ps1`)
- `Test-WingetAvailability` — checks `winget --version`
- `Install-WingetPublicApp -AppId` — public repo install (e.g., `Google.Chrome`)
- `New-WingetManifest -AppId -Name -Version -Publisher -InstallerUrl -Sha256` — generates YAML manifest for private apps
- `Install-WingetPrivateApp -ManifestPath` — installs via manifest
- **Optional:** WinGet not required; OBZ continues without it

### GUI Integration (`GUI/OtherWindows/AppsInstaller.ps1`, `ProfileInstaller.ps1`)
- Loads OBZ backend in `try/catch` (non-fatal if server unavailable)
- OBZ apps shown in separate "OBZ APPLICATIONS" section with "Refresh OBZ" button
- If no apps: shows `NoApplicationsAvailable` message
- Profiles reference OBZ apps as `{ AppId, Source="OBZ", Name }`
- `ProfileController.Resolve-ProfileApplications` resolves OBZ refs via `Get-OBZApplicationById` at load/install time; unavailable apps flagged as `UnavailableOBZ`
- Profile install: OBZ apps via `Install-OBZApplication -Id`, Standard via `Install-OneApp`

---

## Data & Logs

| Path | Content |
|------|---------|
| `DATA/Photos/` | Wallpaper images (.jpg) |
| `DATA/Profiles/CustomProfiles.json` | User custom profiles (auto-created) |
| `DATA/Koncepti/` | Concept documents (Prvi–Peti Koncept.txt) |
| `DATA/OBZ/Downloads/` | OBZ installer cache (runtime) |
| `DATA/CustomLinkSources/CustomLinks.json` | Custom link sources store (Version, Sources) |
| `DATA/CustomLinkSources/Downloads/` | Custom link installer cache (runtime) |
| `DATA/StrawberrySetupIcon/StrawberrySetupIcon.png` | Application icon (new GUI) |
| `Logs/` | `main.log`, `Activity.log`, `Errors.log`, `Installation.log`, `InstallationHistory.log`, `Uninstall.log`, `ManagedPrograms.json`, `CustomLinkSourceInstallation.log`, per-app logs (e.g., `Google_Chrome.log`) |
| `logs/LogsForApp/ManagedPrograms.json` | Duplicate managed store for uninstaller |
| `logs/CustomLinkSourceInstallation.log` | Custom link source installation log (lowercase mirror) |
| `logs/LogsForWinget/` | Winget install logs (`InstallationHistory.log`, `VLC_Media_Player_Winget.log`) |
| `START/Logs/` | START launcher logs |

---

## Windows 10 vs Windows 11 Differences

| Aspect | Windows 10 | Windows 11 |
|--------|------------|------------|
| Config `EnableWidgets` | `$false` | `$true` |
| Winget usage | **Enabled** (primary path if available) | **Disabled** (classic installer only) |
| Theme wrapper | Delegates to Core backend | Delegates to Core backend |
| OS detection | Build < 22000 | Build >= 22000 |

**Why Winget only on Windows 10:** The installer explicitly checks `$Global:OSVersion -ne "Windows11"` before attempting Winget. On Windows 11 it goes directly to classic MSI/EXE download.

---

## Key Global Variables

| Variable | Set By | Purpose |
|----------|--------|---------|
| `$Global:OSVersion` | `01_Configuration.ps1`, `Uninstallers/01_Configuration.ps1`, `OBZConfiguration.ps1` | "Windows10" or "Windows11" |
| `$Global:PinkConfig` | OS Config.ps1 | Paths (DownloadFolder, LogFolder, etc.), Version, Name |
| `$Global:WindowsConfig` | OS Config.ps1 | OS, Theme, EnableDarkMode, InstallWinget, EnableWidgets, InstallCooldownSeconds |
| `$Global:DownloadFolder` | `01_Configuration.ps1` | Installer download directory |
| `$Global:LogFolder` | `01_Configuration.ps1` | Installation log directory |
| `$Global:InstallerSettings` | `01_Configuration.ps1` | `InstallCooldownSeconds` |
| `$Global:UninstallerSettings` | `Uninstallers/01_Configuration.ps1` | Timeouts, enable flags |
| `$Global:OBZSettings` | `OBZConfiguration.ps1` | OBZ URL, overrides, timeouts, messages |
| `$Global:Apps` | `DATABASE/ProgramDatabase.ps1` | All program definitions |
| `$Global:ProjectRoot` | `Paths.ps1` | Repository root (found via main.ps1) |
| `$Global:DataFolder/PhotosFolder/LogsFolder` | `Paths.ps1` | Standard data paths |
| `$Global:StrawberryRoot/StrawberryLogDirectory` | `Logging.ps1` | Log root (`Logs/`) |
| `$Global:AutoMode` | `LoadInstallerBackend.ps1`, `Install-Programs` | Forces automatic mode (no prompts) |
| `$Global:CustomLinkSourceApplicationDatabase` | `CustomLinkSourceApplicationDatabase.ps1` | In-memory custom link app store |
| `$Global:CustomLinkSourceInstallationLog` | `CustomLinkSourceInstaller.ps1` | Path to `Logs/CustomLinkSourceInstallation.log` |

---

## Functions Reference (Complete)

### `main.ps1`
- `Write-Log` — writes to `Logs/main.log`

### `Core/Model.ps1`
- `Get-WindowsVersion` → "Windows10" \| "Windows11"
- `Get-OSConfig` → loads OS Config.ps1, returns `$Global:WindowsConfig`

### `Core/Controller.ps1`
- `Get-SelectedApps -ids` → filters `$Global:Apps` by `Number`
- `Show-MainMenu` — CLI loop: Install Programs / Apply Theme / Set Wallpaper / OS Specs / Exit
- `Show-OSSpecs` — calls `Get-SystemSpecs`, displays formatted
- `Run-Installation` → `Show-MainMenu`

### `Core/Paths.ps1`
- `Get-ProjectRoot -StartPath` → walks up to `main.ps1`
- Sets `$Global:ProjectRoot`, `$Global:DataFolder`, `$Global:PhotosFolder`, `$Global:LogsFolder`

### `Core/InstallerHelpers.ps1`
- `Get-InstallCooldownSeconds` → int (default 5)
- `Invoke-InstallCooldown -AppName` — logs, prints countdown, `Start-Sleep`

### `Core/Logging.ps1`
- `Write-AppLog -Message -Level -LogType`

### `Core/ThemeCatalog/ThemeEngine.ps1`
- `Set-ThemeDword -Path -Name -Value`
- `ConvertTo-WindowsColor -Color` → int32
- `New-AccentPalette -Color` → byte[32]
- `Invoke-ThemeRefresh -OS` — WM_SETTINGCHANGE + explorer restart
- `Set-WindowsAccentTheme -Name -Color -DisplayColor -OS` — full registry apply + refresh

### `Core/ThemeCatalog/ThemeManager.ps1`
- `Get-ThemeCatalog` → 4 theme objects
- `Get-TargetThemeOS` → "Windows10" \| "Windows11"
- `Initialize-ThemeBackend -OS` → loads ThemeEngine
- `Get-ThemeDefinition -ThemeId` → theme object
- `Invoke-Theme -ThemeId -OS` → dispatches to OS wrapper or fallback
- Aliases: `Install-PinkTheme`, `Install-BlueTheme`, `Install-YellowTheme`, `Install-GreenTheme`

### `Core/Wallpapers/Wallpaper.ps1`
- `WALLPAPERS` — `SystemParametersInfo` wallpaper set

### `Core/SystemTools/Get-SystemSpecs.ps1`
- `Get-SystemSpecs -OutputFolder` → hashtable
- `Test-IsWindows` → bool

### `Core/CustomLinkSources/CustomLinkSourceDatabase.ps1`
- `Get-CustomLinkSourceStorePath -Path`
- `New-EmptyCustomLinkSourceStore`
- `Initialize-CustomLinkSourceDatabase -Path`
- `Read-CustomLinkSourceDatabase -Path`
- `ConvertTo-CustomLinkSourceObject -Raw`
- `Save-CustomLinkSourceDatabase -Store -Path`
- `Get-CustomLinkSources -Path`
- `Get-CustomLinkSourceById -Id -Path`
- `Add-CustomLinkSource -Name -Url [-Enabled] [-Id] [-Path]`
- `Update-CustomLinkSource -Id [-Name] [-Url] [-Enabled] [-Path]`
- `Remove-CustomLinkSource -Id -Path`
- `Set-CustomLinkSourceEnabled -Id -Enabled -Path`

### `Core/CustomLinkSources/CustomLinkSourceProvider.ps1`
- `ConvertFrom-CustomLinkSourceDirectoryListing -Html -BaseUrl`
- `Get-CustomLinkSourceInstallerLinks -Source -TimeoutSeconds`
- `Get-CustomLinkSourcesInstallerLinks -Path -TimeoutSeconds`

### `Core/CustomLinkSources/CustomLinkSourceApplicationDatabase.ps1`
- `Get-CustomLinkSourceApplicationStableId -SourceId -DownloadUrl`
- `ConvertTo-CustomLinkSourceApplicationName -FileName`
- `New-CustomLinkSourceApplicationObject -SourceId -SourceName -FileName -DownloadUrl -InstallerType [-Name]`
- `Initialize-CustomLinkSourceApplicationDatabase`
- `Get-CustomLinkSourceApplications`
- `Get-CustomLinkSourceApplicationById -Id`
- `Get-CustomLinkSourceApplicationsBySource -SourceId`
- `Set-CustomLinkSourceApplicationDatabase -Applications`
- `Add-CustomLinkSourceApplication -Application`
- `Remove-CustomLinkSourceApplicationsBySource -SourceId`
- `Refresh-CustomLinkSourceApplications -Path -TimeoutSeconds`

### `Core/CustomLinkSources/CustomLinkSourceInstaller.ps1`
- `Write-CustomLinkSourceLog -Message -Level`
- `Resolve-CustomLinkSourceApplicationReference -Id -Application`
- `Test-CustomLinkSourceDownloadUrl -DownloadUrl`
- `Test-CustomLinkSourceInstallerFile -Path`
- `Get-CustomLinkSourceInstallerFile -Application`
- `Get-CustomLinkSourceSilentArguments -InstallerPath`
- `Test-CustomLinkSourceAppInstalled -Application`
- `Install-CustomLinkSourceApplication -Id -Application [-Arguments]`

### `Core/GlobalSearch/GlobalSearchProviderRegistry.ps1`
- `Register-GlobalSearchProvider -Provider`
- `Get-GlobalSearchProvider -Section`
- `Has-GlobalSearchProvider -Section`
- `Get-GlobalSearchProviders` / `Get-GlobalSearchProviderSections` / `Get-GlobalSearchProviderCount`
- `Unregister-GlobalSearchProvider -Section` / `Clear-GlobalSearchProviderRegistry`

### `Core/GlobalSearch/GlobalSearchService.ps1`
- `Initialize-GlobalSearchService`
- `Search-GlobalSearch -Query`
- `Is-GlobalSearchServiceInitialized`
- `Get-GlobalSearchServiceProvider(-Count/-Sections)`, `Has-GlobalSearchServiceProvider`

### `Core/GlobalSearch/GlobalSearchSuggestionManager.ps1`
- class `GlobalSearchSuggestionManager` — `SetActiveSection`, `RequestSearch`, `TryExecutePending`, `ExecuteNow`, `GetResults`, `Clear`, `Dispose`

### `Core/Installers/01_Configuration.ps1`
- Sets `$Global:OSVersion`, `$Global:PinkConfig`, `$Global:DownloadFolder`, `$Global:LogFolder`, `$Global:InstallerSettings`

### `Core/Installers/02_UiHelpers.ps1` + `Core/UiHelpers.ps1`
- `Invoke-UiRefresh` — `Application.DoEvents()`
- `Wait-ProcessWithUiRefresh -Process -TimeoutMs` → bool

### `Core/Installers/03_AppDetection.ps1`
- `Find-InstalledApp -Pattern` → object with DisplayName/DisplayVersion/PackageFullName or `$null`

### `Core/Installers/04_Download.ps1`
- `Get-ProgramInstaller -App` → full installer path (or throws)

### `Core/Installers/05_Winget.ps1`
- `Test-Winget` → bool
- `Install-WithWinget -App` → bool (or throws)

### `Core/Installers/06_InstallApplication.ps1`
- `Install-OneApp -App -Index -Total` — full install flow (Winget → classic, verification, cooldown)
- `Install-Programs` — interactive CLI menu with progress

### `Core/Installers/Programs.ps1`
- Loader only (validates + dot-sources 01–06 + helpers)

### `Core/OBZ/OBZConfiguration.ps1`
- Sets `$Global:OBZSettings` (all config)

### `Core/OBZ/OBZApplicationDatabase.ps1`
- `Set-OBZApplicationDatabase -Applications`
- `Get-OBZApplicationDatabase`
- `Get-OBZApplication -Index`
- `Get-OBZApplicationById -Id`

### `Core/OBZ/OBZApplicationProvider.ps1`
- `Get-OBZInstallerLinks -Html -BaseUrl` → array of {FileName, DownloadUrl, InstallerType}
- `Update-OBZApplicationDatabase` → result object (Status, Count, Message, Applications)

### `Core/OBZ/OBZInstaller.ps1`
- `Write-OBZLog -Message -Level`
- `Resolve-OBZApplicationReference -Id -Application`
- `Test-OBZDownloadUrl -DownloadUrl` → bool
- `Test-OBZInstallerFile -Path` → bool
- `Test-OBZAppInstalled -Application` → bool
- `Get-OBZInstallerFile -Application` → installer path
- `Get-OBZSilentArguments -InstallerPath` → string[]
- `Install-OBZApplication -Id -Application -Arguments` → result object (Status, ExitCode, InstallerPath, Message)

### `Core/OBZ/OBZSilentInstaller.ps1`
- `Get-OBZSilentArguments -InstallerPath` → string[] (same as OBZInstaller)

### `Core/OBZ/OBZWinget.ps1`
- `Test-WingetAvailability` → bool
- `Install-WingetPublicApp -AppId`
- `New-WingetManifest -AppId -Name -Version -Publisher -InstallerUrl -Sha256`
- `Install-WingetPrivateApp -ManifestPath`

### `Core/Uninstallers/01_Configuration.ps1`
- Sets `$Global:UninstallLogFolder`, `$Global:UninstallerSettings`

### `Core/Uninstallers/02_RegistryDetection.ps1`
- `Get-RegistryUninstallPaths` → 4 paths
- `Find-InstalledAppByRegistry -Pattern`
- `Get-AllInstalledProgramsFromRegistry`
- `Get-InstalledProgramsFromRegistry -Pattern`

### `Core/Uninstallers/03_AppXDetection.ps1`
- `Find-InstalledAppByAppx -Pattern`
- `Get-AllInstalledProgramsFromAppx`
- `Get-InstalledProgramsFromAppx -Pattern`

### `Core/Uninstallers/04_UninstallCommandResolver.ps1`
- `Resolve-UninstallCommand -ProgramName -InputProgram` → command object
- `Resolve-WingetUninstallCommand -WingetId` → command object
- `Find-InstalledProgram -Pattern` → registry + AppX
- `Find-InstalledProgramFromDbApp -DbApp` → multi-strategy match

### `Core/Uninstallers/05_UninstallExecution.ps1`
- `Execute-UninstallCommand` → {ExitCode, Success, Error?}
- `Stop-RunningAppProcesses -ProgramName -InputProgram -Silent` → bool
- `Execute-WingetUninstall -Command -Arguments -TimeoutMs` → {ExitCode, Success}

### `Core/Uninstallers/06_UninstallVerification.ps1`
- `Verify-Uninstall -ProgramName -Retries -DelaySeconds` → bool
- `Verify-AppxUninstall -PackageFullName -Retries -DelaySeconds` → bool
- `Verify-MsiUninstall -ProductCode -Retries -DelaySeconds` → bool

### `Core/Uninstallers/07_UninstallLogging.ps1`
- `Get-UninstallStorePath` → path
- `Get-UninstallLogPath` → path
- `Read-ManagedStore` → array
- `Write-ManagedStore -Programs`
- `Register-ManagedProgram -Name -DisplayName -Version -Publisher -UninstallString -InstallDate -Source`
- `Unregister-ManagedProgram -Name`
- `Write-UninstallLog -ProgramName -Status -Message -ExitCode -UninstallCommand`
- `Get-ManagedPrograms` → array with Installed/CurrentVersion
- `Get-AllInstalledPrograms` → registry + AppX
- `Get-InstalledPrograms -Pattern` → filtered

### `Core/Uninstallers/Uninstaller.ps1`
- `Uninstall-OneApp -ProgramName -InputProgram -Silent` → result object
- `Uninstall-MultipleApps -Programs -Silent` → array of results

### `GUI/Core/Application/GUIApplication.ps1`
- `Initialize-GUIApplication` — initializes services, loads resources/settings
- `Initialize-MainWindow` — builds form, icon, navigation rail, toolbar, panels; navigates to Home
- `Run-GUIApplication` — runs the GUI application
- `Resize-ImageForIcon -Image -Size`

### `GUI/Core/Application/GUIInitializer.ps1`
- `Initialize-Services -GuiRoot`
- `Load-Resources -GuiRoot`
- `Load-UserSettings -GuiRoot`

### `GUI/Core/Dependency/ServiceRegistry.ps1`
- `RegisterService -Name -Instance`
- `GetService -Name`

### `GUI/Integration/Backend/BackendLoader.ps1`
- `Load-Backend`

### `GUI/Integration/Backend/GUIBackendLoader.ps1`
- `Initialize-GUIBackend`

### `GUI/Integration/Adapters/BackendResultAdapter.ps1`
- `Convert-InstallResult -BackendResult`
- `Convert-UpdateStatus -BackendResult`

### `GUI/Services/Navigation/NavigationService.ps1`
- `Register-View -ViewName -Loader`
- `Set-ContentPanel -Panel` / `Get-ContentPanel`
- `Navigate-ToView -ViewName [-AddToHistory]`
- `Navigate-Back`
- `Get-ActiveView` / `Get-NavigationHistory` / `Clear-NavigationHistory`
- `Is-ViewRegistered -ViewName` / `Get-RegisteredViews`

### `GUI/Services/ApplicationTheme/ApplicationThemeManager.ps1`
- `ApplyApplicationTheme -ThemeName`
- `GetCurrentApplicationTheme`

### `GUI/Services/WindowsTheme/WindowsThemeManager.ps1`
- `ApplyWindowsTheme -ThemeId`
- `GetCurrentWindowsTheme`

### `GUI/Services/Notifications/NotificationService.ps1`
- `ShowNotification -Message`
- `ShowWarning -Message`
- `ShowSuccess -Message`

### `GUI/Services/Settings/SettingsManager.ps1`
- `LoadSettings`
- `SaveSettings -Settings`

### `GUI/Services/Settings/FeatureManager.ps1`
- `IsEnabled -Feature`
- `SetEnabled -Feature -Enabled`
- `GetAllFeatures`
- `NotifyFeatureStateChanged -Feature`

### `GUI/Services/IconManager.ps1`
- `Initialize-IconManager -IconBasePath`
- `Get-Icon -IconName [-Size] [-LibraryName]`
- `Resize-Image -Image -Width -Height`
- `Preload-NavigationIcons [-Size]`
- `Clear-IconCache`
- `Get-CachedIcons`

### `GUI/Utilities/ColorUtilities.ps1`
- `Convert-HexToColor -Hex`
- `Get-ContrastColor -Hex`

### `GUI/Utilities/ControlUtilities.ps1`
- `Set-ControlEnabled -Control -Enabled`
- `Clear-ControlChildren -Control`

### `GUI/Utilities/ValidationUtilities.ps1`
- `Test-NotEmpty -Value`
- `Test-ValidHexColor -Value`

### `DATABASE/ProgramDatabase.ps1`
- Loads all `DATABASE/Installers/*.ps1` → `$Global:Apps`

### `START/START.ps1`
- Elevation check, Windows/PowerShell validation, file checks, write-test, loads Config.ps1, launches `GUI/MainMenu.ps1`

### `START/PinkSetup.ps1`
- CLI menu (not fully documented here — see source)

### `TestRedesign.ps1`
- Layout/navigation rail test; exits nonzero if any critical check fails

### `GUI/Models/MainMenuModel.ps1`
- `Get-SystemInformation` → detailed PSCustomObject

### `GUI/Helpers/SystemInformationFormatter.ps1`
- `Format-SystemInformation -SystemInfo` → formatted string

### `GUI/Views/MainMenuView.ps1`
- Creates `$script:Form`, loads panels

### `GUI/Views/MainMenuPanel.ps1`
- Creates buttons: Profile Installer, Apps Installer, Theme Manager, Wallpaper Manager, Log Viewer, About, Exit

### `GUI/Views/SystemInformationPanel.ps1`
- System info display panel

### `GUI/Controllers/MainMenuController.ps1`
- `Initialize-MainMenuController` — maps buttons to `OtherWindows`

### `GUI/Controllers/ProfileController.ps1`
- CRUD + validation for profiles

### `GUI/Models/ProfileModel.ps1`
- JSON persistence for `DATA/Profiles/CustomProfiles.json`

### `GUI/OtherWindows/LoadInstallerBackend.ps1`
- Loads Core logging/database/helpers + `Programs.ps1` + `ThemeManager.ps1`; sets `$Global:AutoMode=$true`

### `GUI/OtherWindows/AppsInstaller.ps1`
- Dual-mode GUI (Install/Uninstall)
- Install: checkbox list, Select/Deselect All, profiles → `Install-OneApp` with progress
- Uninstall: loads `Uninstaller.ps1`, shows installed apps from database → `Uninstall-MultipleApps -Silent`

### `GUI/OtherWindows/ProfileInstaller.ps1`
- Installation Manager: Create/Edit/Delete/Install profiles
- Install: `Resolve-ProfileApplications` + `Install-OneApp` / `Install-OBZApplication`

### `GUI/OtherWindows/ThemeManager.ps1`
- Lists `Get-ThemeCatalog`, applies via `Invoke-Theme`

### `GUI/OtherWindows/WallpaperManager.ps1`
- Lists JPGs from `DATA/Photos`

### `GUI/OtherWindows/LogViewer.ps1`
- `Load-Log` — combobox: InstallationHistory.log (default), Activity.log, Errors.log, Installation.log, Google_Chrome.log

### `GUI/OtherWindows/About.ps1`
- About dialog

### `Windows10/Config.ps1` / `Windows11/Config.ps1`
- Sets `$Global:PinkRoot`, `$Global:PinkWork`, `$Global:PinkConfig`, `$Global:WindowsConfig`, `$Global:PinkEnvironment`
- Creates folders

### `Windows10/install.ps1` / `Windows11/install.ps1`
- Elevation, loads Core modules + OS Config + `Get-SystemSpecs`, calls `Run-Installation`

### `Windows10/Themes/*.ps1` / `Windows11/Themes/*.ps1`
- `Invoke-<Color>Theme -OS` → `Invoke-Theme -ThemeId <Color> -OS $OS`

### `Core/Installer.ps1`
- Shim → `Core/Installers/Programs.ps1`

---

## Known Issues / Notes

1. **`START/PinkSetup.ps1` option 5 ("Complete Installation")** calls `GUI/ProgramInstaller.ps1` which **does not exist** in the repository.
2. **`Core/Installers/02_UiHelpers.ps1`** is a 4-line shim pointing to `Core/UiHelpers.ps1` — the actual functions live in `Core/UiHelpers.ps1`.
3. **Duplicate managed store:** `Logs/ManagedPrograms.json` and `logs/LogsForApp/ManagedPrograms.json` both exist; uninstaller uses `Get-UninstallStorePath` which prefers `$Global:StrawberryLogDirectory` (`Logs/`).
4. **Hardcoded app numbers in `Install-Programs`** (2=Chrome, 4=VLC, 5=LibreOffice, 6=7-Zip, 7=Python 3.14) — not dynamic from `$Global:Apps`.
5. **Linux/MacOS installers** are empty placeholders (`Linux/install.ps1`, `MacOS/install.ps1`).
6. **OBZ server URL** is hardcoded to `http://192.168.254.22/instalacije/` — local network only.
7. **Winget disabled on Windows 11** by design (explicit OS version check in `06_InstallApplication.ps1`).
8. **Two GUI architectures coexist:** legacy MVC (`GUI/MainMenu.ps1` + `GUI/Controllers`/`Models`/`Views`/`OtherWindows`) and the redesigned service-oriented GUI (`GUI/Core/Application/GUIApplication.ps1` + `GUI/Components`/`Services`/`Integration`/`Repositories`/`Views`). `START.ps1` launches the legacy GUI by default.
9. **Duplicate logs:** `Logs/` and lowercase `logs/` both exist with overlapping content (e.g., `CustomLinkSourceInstallation.log`, `main.log`, `ManagedPrograms.json`).
10. **`TempOldGUI/`** is a legacy GUI backup and is not part of the active codebase.
11. **`START/service.conf.lock` and `START/system.conf.lock`** are empty lock files present in the repository.

---

## Requirements

- **Windows 10** (build 19041+) or **Windows 11** (build 22000+)
- **PowerShell 5.1+** (built into Windows)
- **Administrator privileges** (required for MSI/EXE install, uninstall, theme registry, firewall rules)
- **.NET Framework** (for WinForms GUI — built into Windows)
- **Internet access** (for downloads, Winget, OBZ server, custom link sources)
- **Execution Policy:** `Bypass` or `RemoteSigned` (launcher uses `-ExecutionPolicy Bypass`)

---

## Usage

### GUI (Recommended — Legacy MVC)
```powershell
# From repository root:
.\START\START.ps1
# Or double-click START\START.bat
```

### New GUI (Redesigned)
```powershell
. "GUI\Core\Application\GUIApplication.ps1"
Run-GUIApplication
```

### CLI Router
```powershell
.\main.ps1
```

### Direct OS Install
```powershell
# Windows 10
.\Windows10\install.ps1

# Windows 11
.\Windows11\install.ps1
```

### CLI Menu (PinkSetup)
```powershell
.\START\PinkSetup.ps1
```

### Run the Redesign Layout Test
```powershell
.\TestRedesign.ps1
```

---

## License

Internal project — no license file present.

---

*This README is generated from source code analysis. All paths, functions, and behaviors reflect the actual repository state as of the last read.*
