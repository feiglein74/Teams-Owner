# Teams-Owner

PowerShell-Skript zur Abfrage aller Microsoft Teams, in denen ein bestimmter Benutzer Besitzer ist.

## Features

- Listet alle Teams auf, in denen der angegebene Benutzer Owner ist
- Zeigt Mitglieder-Zusammenfassung pro Team (Owner, Member, Guests)
- Zeigt Ablaufdatum mit Warnungen (falls Group Expiration Policy aktiv)
- Detaillierte Auflistung aller Mitglieder-UPNs

## Voraussetzungen

```powershell
# Erforderlich
Install-Module -Name MicrosoftTeams

# Optional (für Ablaufdatum-Abfrage)
Install-Module -Name ExchangeOnlineManagement
```

## Verwendung

```powershell
# Standard-Aufruf (UPN ist Pflicht)
.\Teams-Owner.ps1 -UserUpn "benutzer@domain.de"

# Mit angepasster Warnschwelle für Ablaufdatum
.\Teams-Owner.ps1 -UserUpn "benutzer@domain.de" -ExpirationWarningDays 14

# Mit Verbose-Ausgabe für Debugging
.\Teams-Owner.ps1 -UserUpn "benutzer@domain.de" -Verbose
```

## Parameter

| Parameter | Pflicht | Beschreibung | Standard |
|-----------|---------|--------------|----------|
| `-UserUpn` | Ja | UPN des Benutzers | - |
| `-ExpirationWarningDays` | Nein | Warnschwelle in Tagen | `30` |
| `-Verbose` | Nein | Detaillierte Ausgabe | - |

## Ausgabe

Für jedes gefundene Team werden folgende Informationen ausgegeben:

- **DisplayName**: Name des Teams
- **GroupId**: Eindeutige GUID
- **Mitglieder**: Zusammenfassung (z.B. "15 gesamt (Owner: 2, Member: 12, Guest: 1)")
- **Ablaufdatum**: Datum mit Warnung oder "Nicht gesetzt"
- **Owner/Member/Guests**: Kommaseparierte UPN-Listen

## Lizenz

MIT License - siehe [LICENSE](LICENSE)
