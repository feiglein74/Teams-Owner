# Voraussetzung: MicrosoftTeams-Modul (Install-Module MicrosoftTeams)
# Optional: ExchangeOnlineManagement-Modul für erweiterte Group-Informationen
param(
    [Parameter(Mandatory)]
    [string]$UserUpn = "sascha.feig@acp.de",

    [Parameter()]
    [int]$ExpirationWarningDays = 30
)

function Get-TeamsWhereUserIsOwner {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Upn,
        [Parameter()][int]$WarningDays = 30
    )

    Connect-MicrosoftTeams | Out-Null

    # Alle Teams holen und pro Team Owner prüfen
    Get-Team -ErrorAction SilentlyContinue |
        Where-Object { $_.GroupId } |
        ForEach-Object {
            $team = $_
            $owners = Get-TeamUser -GroupId $team.GroupId -Role Owner -ErrorAction SilentlyContinue
            if ($owners.User -contains $Upn) {

                # Alle Team-Mitglieder mit Rollen abrufen
                $allOwners = Get-TeamUser -GroupId $team.GroupId -Role Owner -ErrorAction SilentlyContinue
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
