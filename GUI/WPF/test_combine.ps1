Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName PresentationCore
Add-Type -AssemblyName WindowsBase
Add-Type -AssemblyName System.Xaml

$files = @(
    "Resources\Themes\LightTheme.xaml"
    "Resources\Tokens\Typography.xaml"
    "Resources\Tokens\Spacing.xaml"
    "Resources\Controls\ButtonStyles.xaml"
    "Resources\Controls\TextBoxStyles.xaml"
    "Resources\Controls\CardStyles.xaml"
    "Resources\Templates\DataTemplates.xaml"
    "Resources\Converters.xaml"
    "Resources\Icons.xaml"
)

$parts = @()
foreach ($f in $files) {
    $raw = Get-Content -LiteralPath $f -Raw
    $s = $raw.IndexOf('>')
    $e = $raw.LastIndexOf('<')
    $inner = $raw.Substring($s + 1, $e - $s - 1)
    $parts += $inner

    $x = "<ResourceDictionary xmlns='http://schemas.microsoft.com/winfx/2006/xaml/presentation' xmlns:x='http://schemas.microsoft.com/winfx/2006/xaml' xmlns:sys='clr-namespace:System;assembly=mscorlib'>"
    $x += ($parts -join "`n")
    $x += "</ResourceDictionary>"

    try {
        $r = [System.Xml.XmlReader]::Create([System.IO.StringReader]::new($x))
        $d = [System.Windows.Markup.XamlReader]::Load($r)
        Write-Host ("OK  + {0} ({1} entries)" -f $f, $d.Count) -ForegroundColor Green
    } catch {
        Write-Host ("FAIL + {0}: {1}" -f $f, $_.Exception.Message) -ForegroundColor Red
        break
    }
}