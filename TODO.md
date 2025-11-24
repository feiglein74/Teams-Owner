# TODO

## Geplante Erweiterungen für Teams-Owner.ps1

### 1. Member pro Team anzeigen
- Alle Mitglieder (Member) für jedes Team ausgeben, in dem der Benutzer Besitzer ist
- Zusätzlich zu GroupId und DisplayName auch die Mitgliederliste anzeigen
- Mögliche Ausgabeformate:
  - Anzahl der Mitglieder
  - Liste aller Mitglieder-UPNs
  - Aufschlüsselung nach Rollen (Owner, Member, Guest)

### 2. Ablaufdatum anzeigen
- Ablaufdatum der Teams ausgeben, falls eines gesetzt ist
- Hinweis: Nicht alle Teams haben ein Ablaufdatum (Microsoft 365 Group Expiration Policy)
- Warnung anzeigen für Teams, die bald ablaufen
