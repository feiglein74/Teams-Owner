#Requires -Modules MicrosoftTeams

<#
.SYNOPSIS
    Findet alle Microsoft Teams, in denen ein Benutzer Besitzer ist.

.DESCRIPTION
    Das Skript verbindet sich mit Microsoft Teams und listet alle Teams auf,
    in denen der angegebene Benutzer als Owner eingetragen ist.
    Zusätzlich werden Mitglieder-Statistiken und Ablaufdaten angezeigt.

.PARAMETER UserUpn
    Der User Principal Name (UPN) des Benutzers, dessen Teams gesucht werden.
    Dieser Parameter ist erforderlich.

.PARAMETER ExpirationWarningDays
    Anzahl der Tage, ab der eine Warnung für bald ablaufende Teams angezeigt wird.
    Standard: 30

.EXAMPLE
    .\Teams-Owner.ps1 -UserUpn "max.mustermann@firma.de"
    Sucht alle Teams, in denen der angegebene Benutzer Owner ist.

.EXAMPLE
    .\Teams-Owner.ps1 -UserUpn "max.mustermann@firma.de" -ExpirationWarningDays 14
    Sucht Teams und warnt bei Ablauf innerhalb von 14 Tagen.

.EXAMPLE
    .\Teams-Owner.ps1 -UserUpn "max.mustermann@firma.de" -Verbose
    Sucht Teams mit detaillierter Ausgabe während der Ausführung.

.NOTES
    Benötigt: MicrosoftTeams-Modul (Install-Module MicrosoftTeams)
    Optional: ExchangeOnlineManagement-Modul für Ablaufdatum-Abfrage
#>
param(
    [Parameter(Mandatory)]
    [ValidateNotNullOrEmpty()]
    [string]$UserUpn,

    [Parameter()]
    [ValidateRange(1, 365)]
    [int]$ExpirationWarningDays = 30
)

function Get-TeamsWhereUserIsOwner {
    [CmdletBinding()]
    [OutputType([PSCustomObject])]
    param(
        [Parameter(Mandatory)]
        [ValidateNotNullOrEmpty()]
        [string]$Upn,

        [Parameter()]
        [int]$WarningDays = 30
    )

    # Prüfe ob bereits verbunden, sonst verbinden
    Write-Verbose "Prüfe Microsoft Teams Verbindung..."
    try {
        $null = Get-CsOnlineUser -ResultSize 1 -ErrorAction Stop
        Write-Verbose "Bereits mit Microsoft Teams verbunden."
    }
    catch {
        Write-Verbose "Verbinde mit Microsoft Teams..."
        Connect-MicrosoftTeams | Out-Null
    }

    Write-Verbose "Lade alle Teams..."
    # Alle Teams holen und pro Team Owner prüfen
    Get-Team -ErrorAction SilentlyContinue |
        Where-Object { $_.GroupId } |
        ForEach-Object {
            $team = $_
            $owners = Get-TeamUser -GroupId $team.GroupId -Role Owner -ErrorAction SilentlyContinue
            if ($owners.User -contains $Upn) {
                Write-Verbose "Gefunden: $($team.DisplayName)"

                # Alle Team-Mitglieder mit Rollen abrufen (Owner bereits vorhanden)
                $allOwners = $owners
                $allMembers = Get-TeamUser -GroupId $team.GroupId -Role Member -ErrorAction SilentlyContinue
                $allGuests = Get-TeamUser -GroupId $team.GroupId -Role Guest -ErrorAction SilentlyContinue

                # Mitglieder-Zusammenfassung erstellen
                $ownerCount = ($allOwners | Measure-Object).Count
                $memberCount = ($allMembers | Measure-Object).Count
                $guestCount = ($allGuests | Measure-Object).Count
                $totalCount = $ownerCount + $memberCount + $guestCount

                $memberSummary = "$totalCount gesamt (Owner: $ownerCount, Member: $memberCount, Guest: $guestCount)"

                # Ablaufdatum abrufen (falls verfügbar)
                $expirationDate = $null
                $expirationWarning = ""
                try {
                    # Versuche Group-Informationen über Microsoft Graph zu holen
                    $group = Get-UnifiedGroup -Identity $team.GroupId -ErrorAction SilentlyContinue
                    if ($group -and $group.ExpirationTime) {
                        $expirationDate = $group.ExpirationTime
                        $daysUntilExpiration = ($expirationDate - (Get-Date)).Days
                        if ($daysUntilExpiration -le $WarningDays -and $daysUntilExpiration -gt 0) {
                            $expirationWarning = " [WARNUNG: Läuft in $daysUntilExpiration Tagen ab!]"
                        } elseif ($daysUntilExpiration -le 0) {
                            $expirationWarning = " [KRITISCH: Bereits abgelaufen!]"
                        }
                    }
                } catch {
                    # Falls Get-UnifiedGroup nicht verfügbar ist, ignorieren
                }

                # Detaillierte Mitgliederlisten (optional für erweiterte Ausgabe)
                $ownerList = ($allOwners | ForEach-Object { $_.User }) -join ", "
                $memberList = ($allMembers | ForEach-Object { $_.User }) -join ", "
                $guestList = ($allGuests | ForEach-Object { $_.User }) -join ", "

                # Saubere, weiterverarbeitbare Ausgabe
                [pscustomobject]@{
                    DisplayName        = $team.DisplayName
                    GroupId            = $team.GroupId
                    Mitglieder         = $memberSummary
                    Ablaufdatum        = if ($expirationDate) { "$expirationDate$expirationWarning" } else { "Nicht gesetzt" }
                    Owner              = $ownerList
                    Member             = $memberList
                    Guests             = $guestList
                }
            }
        }
}

Get-TeamsWhereUserIsOwner -Upn $UserUpn -WarningDays $ExpirationWarningDays |
    Sort-Object DisplayName |
    Format-List DisplayName, GroupId, Mitglieder, Ablaufdatum, Owner, Member, Guests
