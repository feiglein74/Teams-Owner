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

## Mögliche zukünftige Erweiterungen

### 3. Export-Funktion
- CSV- oder Excel-Export der Ergebnisse
- Ermöglicht weitere Analyse und Berichterstattung

### 4. Filter-Optionen
- Teams nach Ablaufdatum filtern
- Teams nach Mitgliederanzahl filtern
- Nur Teams mit/ohne Gäste anzeigen

---

## Versionsvergleich: Teams-Owner.ps1 vs. Teams-Owner-v2.ps1

### Übersicht

| Aspekt | Original (v1) | v2 |
|--------|---------------|-----|
| **Architektur** | Pipeline-basiert mit Funktion | Imperativer foreach-Loop |
| **Logging** | Keine Ausgabe | Timestamped Write-Log mit Farben |
| **CSV-Export** | Nicht vorhanden | Automatisch generiert |
| **Hilfe-Dokumentation** | Kommentare | .SYNOPSIS Block |
| **Standardwert UserUpn** | `sascha.feig@acp.de` | Keiner (zwingend erforderlich) |
| **ExpirationWarningDays** | Konfigurierbar (Parameter) | Hardcoded 30 Tage |
| **Ausgabeformat** | Format-List (detailliert) | Format-Table (kompakt) |

---

### Detailanalyse

#### Original (Teams-Owner.ps1) - Stärken

1. **Effizienter API-Aufruf**
   - Owner werden vorab geprüft, Detailabfragen nur bei Treffern
   - Minimiert API-Calls durch frühe Filterung

2. **Pipeline-Design**
   - Eleganter, PowerShell-idiomatischer Code
   - Nutzt `ForEach-Object` in der Pipeline

3. **Flexibilität**
   - `ExpirationWarningDays` als konfigurierbarer Parameter
   - Standardwert für UserUpn vorhanden

4. **Korrekte Ablaufdatum-Abfrage**
   - Nutzt `Get-UnifiedGroup` aus ExchangeOnlineManagement-Modul
   - Greift auf `ExpirationTime` Property zu (funktioniert!)

#### Original - Schwächen

1. Kein Logging während der Ausführung
2. Kein automatischer Export
3. Redundanter API-Call (Zeile 25 und 29 holen Owner zweimal)

---

#### v2 (Teams-Owner-v2.ps1) - Stärken

1. **Besseres Logging**
   - Farbige Timestamps für jeden Schritt
   - Fehler und Warnungen sind sichtbar

2. **CSV-Export**
   - Automatischer Report mit dynamischem Dateinamen
   - UTF8-Encoding

3. **Dokumentation**
   - .SYNOPSIS Block mit Beschreibung und Voraussetzungen

4. **Explizite Fehlerbehandlung**
   - try-catch um jeden Hauptschritt
   - Fehler führen zu sauberem Abbruch

#### v2 - Schwächen

1. **KRITISCHER BUG: Falsche Ablaufdatum-Abfrage**
   ```powershell
   # Zeile 79-80 in v2:
   $group = Get-Team -GroupId $team.GroupId
   $expiration = $group.GroupLifecyclePolicy | Select-Object -ExpandProperty GroupExpirationInDays
   ```
   - `Get-Team` hat KEINE `GroupLifecyclePolicy` Property
   - Diese Abfrage funktioniert nicht und liefert immer `$null`
   - Das Original nutzt korrekt `Get-UnifiedGroup` mit `ExpirationTime`

2. **Ineffizienz**
   - Holt alle Mitglieder pro Team 2x (erst zum Filtern, dann zur Analyse)
   - Array-Addition (`+=`) ist bei vielen Teams langsam

3. **Weniger flexibel**
   - Warnschwelle 30 Tage ist hardcoded
   - Kein Standardwert für UserUpn

4. **API-Overhead**
   - Holt alle Mitglieder ohne Role-Filter, filtert dann clientseitig
   - Original nutzt `-Role` Parameter direkt am Cmdlet

---

### Bewertungsmatrix

| Kriterium | Original | v2 | Gewinner |
|-----------|----------|-----|----------|
| Code-Qualität | ⭐⭐⭐⭐ | ⭐⭐⭐ | Original |
| Korrektheit | ⭐⭐⭐⭐⭐ | ⭐⭐ | **Original** |
| Benutzerfreundlichkeit | ⭐⭐⭐ | ⭐⭐⭐⭐ | v2 |
| Performance | ⭐⭐⭐⭐ | ⭐⭐ | Original |
| Wartbarkeit | ⭐⭐⭐⭐ | ⭐⭐⭐ | Original |
| Fehlerbehandlung | ⭐⭐⭐ | ⭐⭐⭐⭐ | v2 |
| Dokumentation | ⭐⭐ | ⭐⭐⭐⭐ | v2 |

---

### Empfehlung

**Das Original (Teams-Owner.ps1) ist die bessere Wahl.**

Gründe:
- Die Ablaufdatum-Abfrage funktioniert korrekt
- Bessere Performance durch effizientere API-Nutzung
- Sauberer Pipeline-Code

**Für eine optimale Version sollten folgende Features aus v2 ins Original übernommen werden:**
- Logging-Funktion (Write-Log)
- CSV-Export
- .SYNOPSIS Dokumentation
- Verbesserte Fehlerbehandlung mit try-catch

---

### Entscheidung

- [ ] v2 verwerfen, Original beibehalten
- [ ] Features aus v2 ins Original integrieren
- [ ] Beide Versionen behalten (unterschiedliche Anwendungsfälle)
