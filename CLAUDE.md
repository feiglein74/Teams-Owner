# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Überblick

Dies ist ein PowerShell-Skript, das Microsoft Teams abfragt, um alle Teams zu finden, in denen ein bestimmter Benutzer Besitzer ist. Das Skript verbindet sich mit Microsoft Teams über das MicrosoftTeams PowerShell-Modul und durchläuft alle zugänglichen Teams.

## Voraussetzungen

- **Erforderlich**: Das MicrosoftTeams PowerShell-Modul muss installiert sein
  - Installationsbefehl: `Install-Module -Name MicrosoftTeams`
- **Optional**: ExchangeOnlineManagement-Modul für Ablaufdatum-Abfrage
  - Installationsbefehl: `Install-Module -Name ExchangeOnlineManagement`
  - Wird für `Get-UnifiedGroup` Cmdlet benötigt
  - Skript funktioniert auch ohne dieses Modul, zeigt dann "Nicht gesetzt" für Ablaufdatum
- Benötigt entsprechende Microsoft 365-Berechtigungen zur Teams-Abfrage

## Skript ausführen

Das Skript erfordert die Angabe eines UPN:

```powershell
# Standard-Aufruf mit UPN
.\Teams-Owner.ps1 -UserUpn "benutzer@domain.de"

# Mit angepasstem Ablaufdatum-Warnschwellwert (Standard: 30 Tage)
.\Teams-Owner.ps1 -UserUpn "benutzer@domain.de" -ExpirationWarningDays 14

# Mit Verbose-Ausgabe für Debugging
.\Teams-Owner.ps1 -UserUpn "benutzer@domain.de" -Verbose
```

Das Skript wird:
1. Zur Microsoft Teams-Authentifizierung über `Connect-MicrosoftTeams` auffordern
2. Alle für den authentifizierten Benutzer zugänglichen Teams abfragen
3. Teams filtern und anzeigen, in denen der angegebene UPN Besitzer ist
4. Für jedes Team detaillierte Informationen sammeln:
   - Mitglieder-Zusammenfassung nach Rollen (Owner, Member, Guest)
   - Ablaufdatum (falls gesetzt) mit Warnungen
   - Komplette Listen aller Owner, Member und Guests mit UPNs
5. Ergebnisse alphabetisch nach DisplayName sortieren
6. Ausgabe als formatierte Liste mit allen Details

## Konfiguration

Das Skript bietet folgende Parameter:

| Parameter | Pflicht | Standard | Beschreibung |
|-----------|---------|----------|--------------|
| `-UserUpn` | Ja | - | UPN des Benutzers |
| `-ExpirationWarningDays` | Nein | 30 | Warnschwelle in Tagen |
| `-Verbose` | Nein | - | Detaillierte Ausgabe |

## Architektur

Das Skript ist strukturiert mit:

### Parameter
- `$UserUpn`: Pflichtparameter - UPN des zu prüfenden Benutzers
- `$ExpirationWarningDays`: Optional, Standard 30 Tage - Schwellwert für Ablaufdatum-Warnungen

### Funktion: Get-TeamsWhereUserIsOwner
Erweiterte Pipeline-basierte Funktion mit folgendem Ablauf:

1. **Authentifizierung**: Stellt Microsoft Teams-Verbindung her (`Connect-MicrosoftTeams`)
2. **Team-Auflistung**: Verwendet `Get-Team` zum Abrufen aller Teams (mit `-ErrorAction SilentlyContinue`)
3. **Filterung**: `Where-Object { $_.GroupId }` entfernt Teams ohne gültige GroupId
4. **Besitzer-Prüfung**: Für jedes Team werden Owner mit `Get-TeamUser -Role Owner` abgerufen
5. **Treffer-Erkennung**: Prüft, ob der angegebene UPN in der Besitzerliste enthalten ist
6. **Mitglieder-Analyse** (neu): Ruft für jedes gefundene Team alle Mitglieder ab:
   - Owner mit `Get-TeamUser -Role Owner`
   - Member mit `Get-TeamUser -Role Member`
   - Guests mit `Get-TeamUser -Role Guest`
   - Erstellt Zusammenfassung mit Gesamtzahl und Aufschlüsselung
7. **Ablaufdatum-Abfrage** (neu): Versucht über `Get-UnifiedGroup` das Ablaufdatum abzurufen
   - Berechnet Tage bis zum Ablauf
   - Fügt Warnungen hinzu wenn Schwellwert unterschritten
   - Markiert kritische Teams (bereits abgelaufen)
8. **Rückgabe**: Erweitertes PSCustomObject mit:
   - DisplayName, GroupId
   - Mitglieder-Zusammenfassung
   - Ablaufdatum mit Warnung
   - Detaillierte Listen für Owner, Member, Guests

### Hauptausführung
- Ruft `Get-TeamsWhereUserIsOwner` auf
- Sortiert Ergebnisse nach DisplayName
- Formatiert Ausgabe als Liste mit `Format-List` für bessere Lesbarkeit der erweiterten Informationen

## Tests

Pester Tests sind in `Teams-Owner.Tests.ps1` vorhanden:

```powershell
# Tests ausführen
Invoke-Pester -Path .\Teams-Owner.Tests.ps1

# Mit detaillierter Ausgabe
Invoke-Pester -Path .\Teams-Owner.Tests.ps1 -Output Detailed
```

Getestete Bereiche:
- Parameter-Validierung (Mandatory, ValidateNotNullOrEmpty, ValidateRange)
- Funktion Get-TeamsWhereUserIsOwner mit gemockten Teams-Cmdlets
- Ablaufdatum-Warnungen (normal, Warnung, kritisch)
- Verbindungsprüfung (bereits verbunden vs. neu verbinden)
- Skript-Metadaten (#Requires, Comment-Based Help)

## Fehlerbehandlung

- `Get-Team` verwendet `-ErrorAction SilentlyContinue` um Fehler bei nicht zugänglichen Teams zu unterdrücken
- `Get-TeamUser` verwendet ebenfalls `-ErrorAction SilentlyContinue` für robuste Ausführung
- `Get-UnifiedGroup` wird in try-catch Block ausgeführt um Fehler bei fehlenden Berechtigungen/Modul abzufangen
- `Where-Object { $_.GroupId }` filtert Teams ohne gültige GroupId heraus
- `Connect-MicrosoftTeams | Out-Null` unterdrückt Verbindungsausgabe

## Ausgabeformat

Das Skript gibt für jedes gefundene Team folgende Informationen aus:

- **DisplayName**: Name des Teams
- **GroupId**: Eindeutige GUID des Teams
- **Mitglieder**: Zusammenfassung (z.B. "15 gesamt (Owner: 2, Member: 12, Guest: 1)")
- **Ablaufdatum**: Datum mit optionaler Warnung oder "Nicht gesetzt"
- **Owner**: Kommaseparierte Liste aller Owner-UPNs
- **Member**: Kommaseparierte Liste aller Member-UPNs
- **Guests**: Kommaseparierte Liste aller Guest-UPNs
