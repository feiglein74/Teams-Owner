# Voraussetzung: MicrosoftTeams-Modul (Install-Module MicrosoftTeams)
param(
    [Parameter(Mandatory)]
    [string]$UserUpn = "sascha.feig@acp.de"
)

function Get-TeamsWhereUserIsOwner {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)][string]$Upn
    )

    Connect-MicrosoftTeams | Out-Null

    # Alle Teams holen und pro Team Owner prüfen
    Get-Team -ErrorAction SilentlyContinue |
        Where-Object { $_.GroupId } |
        ForEach-Object {
            $team = $_
            $owners = Get-TeamUser -GroupId $team.GroupId -Role Owner -ErrorAction SilentlyContinue
            if ($owners.User -contains $Upn) {
                # Saubere, weiterverarbeitbare Ausgabe
                [pscustomobject]@{
                    GroupId     = $team.GroupId
                    DisplayName = $team.DisplayName
                }
            }
        }
}

Get-TeamsWhereUserIsOwner -Upn $UserUpn |
    Sort-Object DisplayName |
    Format-Table -AutoSize
