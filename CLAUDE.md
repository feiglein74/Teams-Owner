# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Überblick

Dies ist ein PowerShell-Skript, das Microsoft Teams abfragt, um alle Teams zu finden, in denen ein bestimmter Benutzer Besitzer ist. Das Skript verbindet sich mit Microsoft Teams über das MicrosoftTeams PowerShell-Modul und durchläuft alle zugänglichen Teams.

## Voraussetzungen

- Das MicrosoftTeams PowerShell-Modul muss installiert sein
- Installationsbefehl: `Install-Module -Name MicrosoftTeams`
- Benötigt entsprechende Microsoft 365-Berechtigungen zur Teams-Abfrage

## Skript ausführen

Das Skript kann mit oder ohne Parameter ausgeführt werden:

```powershell
# Mit Standard-UPN (sascha.feig@acp.de)
.\Teams-Owner.ps1

# Mit eigenem UPN
.\Teams-Owner.ps1 -UserUpn "andere.person@acp.de"
```

Das Skript wird:
1. Zur Microsoft Teams-Authentifizierung über `Connect-MicrosoftTeams` auffordern
2. Alle für den authentifizierten Benutzer zugänglichen Teams abfragen
3. Teams filtern und anzeigen, in denen der angegebene UPN Besitzer ist
4. Ergebnisse alphabetisch nach DisplayName sortieren
5. Ausgabe als formatierte Tabelle mit `GroupId` und `DisplayName`

## Konfiguration

Der Standard-Benutzer-UPN ist als Parameter-Standardwert in Zeile 4 definiert:
```powershell
[string]$UserUpn = "sascha.feig@acp.de"
```

Entweder den Standardwert im Skript ändern oder den Parameter `-UserUpn` beim Aufruf verwenden.

## Architektur

Das Skript ist strukturiert mit:

### Parameter
- `$UserUpn`: Mandatory-Parameter mit Standardwert "sascha.feig@acp.de"

### Funktion: Get-TeamsWhereUserIsOwner
Pipeline-basierte Funktion mit folgendem Ablauf:
1. **Authentifizierung**: Stellt Microsoft Teams-Verbindung her (`Connect-MicrosoftTeams`)
2. **Team-Auflistung**: Verwendet `Get-Team` zum Abrufen aller Teams (mit `-ErrorAction SilentlyContinue`)
3. **Filterung**: `Where-Object { $_.GroupId }` entfernt Teams ohne gültige GroupId
4. **Besitzer-Prüfung**: Für jedes Team werden Owner mit `Get-TeamUser -Role Owner` abgerufen
5. **Treffer-Erkennung**: Prüft, ob der angegebene UPN in der Besitzerliste enthalten ist
6. **Rückgabe**: PSCustomObject mit GroupId und DisplayName

### Hauptausführung
- Ruft `Get-TeamsWhereUserIsOwner` auf
- Sortiert Ergebnisse nach DisplayName
- Formatiert Ausgabe als Tabelle mit `Format-Table -AutoSize`

## Fehlerbehandlung

- `Get-Team` verwendet `-ErrorAction SilentlyContinue` um Fehler bei nicht zugänglichen Teams zu unterdrücken
- `Get-TeamUser` verwendet ebenfalls `-ErrorAction SilentlyContinue` für robuste Ausführung
- `Where-Object { $_.GroupId }` filtert Teams ohne gültige GroupId heraus
- `Connect-MicrosoftTeams | Out-Null` unterdrückt Verbindungsausgabe
