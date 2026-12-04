<#
.SYNOPSIS
    Strawberry Windows - Language Resource Model.
    Represents language resources and translation keys.
#>

class LanguageResource {
    [string]$LanguageCode
    [hashtable]$Translations = @{}

    LanguageResource([string]$LanguageCode) {
        $this.LanguageCode = $LanguageCode
    }

    [string]GetText([string]$Key) {
        if ($this.Translations.ContainsKey($Key)) {
            return $this.Translations[$Key]
        }
        return $Key
    }

    [void]SetText([string]$Key, [string]$Value) {
        $this.Translations[$Key] = $Value
    }
}
