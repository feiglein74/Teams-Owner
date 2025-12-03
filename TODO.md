# TODO

## Erledigte Erweiterungen für Teams-Owner.ps1

### ✓ 1. Member pro Team anzeigen (implementiert)
- Alle Mitglieder für jedes Team werden ausgegeben
- Zusammenfassung: Gesamtzahl und Aufschlüsselung nach Rollen (Owner, Member, Guest)
- Detaillierte Listen mit allen UPNs für Owner, Member und Guests

### ✓ 2. Ablaufdatum anzeigen (implementiert)
- Ablaufdatum der Teams wird über Get-UnifiedGroup abgerufen
- Warnungen für Teams, die bald ablaufen (konfigurierbar über Parameter -ExpirationWarningDays, Standard: 30 Tage)
- Kritischer Hinweis für bereits abgelaufene Teams

## PowerShell Best Practice Verbesserungen

### ✓ 5. Redundanten API-Call entfernen (implementiert)
- [x] Zeile 25 und 29 holten beide Owner ab - doppelter Call entfernt
- Variable `$owners` wird jetzt wiederverwendet

### ✓ 6. #Requires Statement hinzufügen (implementiert)
- [x] `#Requires -Modules MicrosoftTeams` am Skriptanfang
- Dokumentiert Abhängigkeit und bricht bei fehlendem Modul sauber ab

### ✓ 7. Comment-Based Help hinzufügen (implementiert)
- [x] `.SYNOPSIS` - Kurzbeschreibung
- [x] `.DESCRIPTION` - Ausführliche Beschreibung
- [x] `.PARAMETER` - Parameter dokumentiert
- [x] `.EXAMPLE` - Verwendungsbeispiele

### ✓ 8. Mandatory + Default Widerspruch beheben (implementiert)
- [x] `[Parameter(Mandatory)]` entfernt, Default-Wert beibehalten
- Parameter ist jetzt optional mit sinnvollem Default

### ✓ 9. Parameter-Validierung hinzufügen (implementiert)
- [x] `[ValidateNotNullOrEmpty()]` für $Upn Parameter
- [x] `[ValidateRange(1, 365)]` für $ExpirationWarningDays
- Verhindert ungültige Eingaben

### ✓ 10. OutputType hinzufügen (implementiert)
- [x] `[OutputType([PSCustomObject])]` zur Funktion
- Dokumentiert Rückgabetyp für Tooling und IntelliSense

### ✓ 11. Connect-Logik verbessern (implementiert)
- [x] Prüfung ob bereits verbunden via `Get-CsOnlineUser`
- [x] Verbindet nur wenn nötig
- Vermeidet mehrfache Verbindungsversuche

### ✓ 12. Verbose-Support hinzufügen (implementiert)
- [x] `Write-Verbose` Statements für Debugging
- Aktivierbar mit `-Verbose` Parameter

## Mögliche zukünftige Erweiterungen

### 13. Export-Funktion
- CSV- oder Excel-Export der Ergebnisse
- Ermöglicht weitere Analyse und Berichterstattung

### 14. Filter-Optionen
- Teams nach Ablaufdatum filtern
- Teams nach Mitgliederanzahl filtern
- Nur Teams mit/ohne Gäste anzeigen
