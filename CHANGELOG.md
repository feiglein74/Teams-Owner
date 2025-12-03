# Changelog

Alle wichtigen Änderungen an diesem Projekt werden in dieser Datei dokumentiert.

Das Format basiert auf [Keep a Changelog](https://keepachangelog.com/de/1.0.0/),
und dieses Projekt folgt [Semantic Versioning](https://semver.org/lang/de/).

## [1.2.0] - 2025-12-03

### Hinzugefügt
- `#Requires -Modules MicrosoftTeams` Statement
- Comment-Based Help (`.SYNOPSIS`, `.DESCRIPTION`, `.PARAMETER`, `.EXAMPLE`)
- Parameter-Validierung (`[ValidateNotNullOrEmpty()]`, `[ValidateRange()]`)
- `[OutputType([PSCustomObject])]` zur Funktion
- Verbose-Support mit `Write-Verbose` Statements
- Intelligente Connect-Prüfung (verbindet nur wenn nötig)

### Geändert
- `[Parameter(Mandatory)]` entfernt - Parameter ist jetzt optional mit Default
- Redundanter API-Call für Owner entfernt (Performance-Verbesserung)

## [1.1.0] - 2025-12-01

### Hinzugefügt
- Mitglieder-Zusammenfassung pro Team (Owner, Member, Guest mit Anzahl)
- Detaillierte Listen aller Mitglieder-UPNs
- Ablaufdatum-Anzeige über Get-UnifiedGroup (ExchangeOnlineManagement-Modul)
- Warnungen für bald ablaufende Teams (konfigurierbar)
- Kritische Hinweise für bereits abgelaufene Teams
- Parameter `-ExpirationWarningDays` für Warnschwelle

### Geändert
- Ausgabeformat von Format-Table zu Format-List für bessere Lesbarkeit
- Erweiterte PSCustomObject-Ausgabe mit allen neuen Feldern

## [1.0.0] - 2025-12-01

### Hinzugefügt
- Initiales PowerShell-Skript
- Funktion `Get-TeamsWhereUserIsOwner` mit Pipeline-Design
- Parameter `-UserUpn` mit Standardwert
- Verbindung über MicrosoftTeams-Modul
- Fehlerbehandlung mit SilentlyContinue
- Sortierte Ausgabe nach DisplayName
