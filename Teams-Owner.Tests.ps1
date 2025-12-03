#Requires -Modules Pester

<#
.SYNOPSIS
    Pester Tests für Teams-Owner.ps1
.DESCRIPTION
    Unit Tests für das Teams-Owner Skript.
    Testet Parameter-Validierung und Funktion Get-TeamsWhereUserIsOwner.
#>

BeforeAll {
    # Skript-Pfad ermitteln
    $script:ScriptPath = Join-Path $PSScriptRoot 'Teams-Owner.ps1'

    # Mock-Funktionen für Microsoft Teams Cmdlets
    function Get-Team { }
    function Get-TeamUser { }
    function Connect-MicrosoftTeams { }
    function Get-CsOnlineUser { }
    function Get-UnifiedGroup { }

    # Funktion aus dem Skript extrahieren (ohne Ausführung)
    $scriptContent = Get-Content $script:ScriptPath -Raw
    $functionMatch = [regex]::Match($scriptContent, '(?s)(function Get-TeamsWhereUserIsOwner \{.*?\n\})')
    if ($functionMatch.Success) {
        Invoke-Expression $functionMatch.Groups[1].Value
    }
}

Describe 'Teams-Owner.ps1 Parameter-Validierung' {

    Context 'UserUpn Parameter' {

        It 'Sollte Pflichtparameter sein' {
            $command = Get-Command $script:ScriptPath
            $param = $command.Parameters['UserUpn']
            $param.Attributes | Where-Object { $_ -is [System.Management.Automation.ParameterAttribute] } |
                ForEach-Object { $_.Mandatory | Should -BeTrue }
        }

        It 'Sollte ValidateNotNullOrEmpty haben' {
            $command = Get-Command $script:ScriptPath
            $param = $command.Parameters['UserUpn']
            $param.Attributes | Where-Object { $_ -is [System.Management.Automation.ValidateNotNullOrEmptyAttribute] } |
                Should -Not -BeNullOrEmpty
        }
    }

    Context 'ExpirationWarningDays Parameter' {

        It 'Sollte optional sein mit Standardwert 30' {
            $command = Get-Command $script:ScriptPath
            $param = $command.Parameters['ExpirationWarningDays']
            $param.Attributes | Where-Object { $_ -is [System.Management.Automation.ParameterAttribute] } |
                ForEach-Object { $_.Mandatory | Should -BeFalse }
        }

        It 'Sollte ValidateRange(1, 365) haben' {
            $command = Get-Command $script:ScriptPath
            $param = $command.Parameters['ExpirationWarningDays']
            $validateRange = $param.Attributes | Where-Object { $_ -is [System.Management.Automation.ValidateRangeAttribute] }
            $validateRange | Should -Not -BeNullOrEmpty
            $validateRange.MinRange | Should -Be 1
            $validateRange.MaxRange | Should -Be 365
        }
    }
}

Describe 'Get-TeamsWhereUserIsOwner Funktion' {

    BeforeAll {
        # Test-Daten
        $script:TestGroupId = [guid]::NewGuid()
        $script:TestUpn = 'test.user@domain.de'

        $script:MockTeam = [PSCustomObject]@{
            DisplayName = 'Test Team'
            GroupId     = $script:TestGroupId
        }

        $script:MockOwners = @(
            [PSCustomObject]@{ User = $script:TestUpn; Role = 'Owner' }
            [PSCustomObject]@{ User = 'other.owner@domain.de'; Role = 'Owner' }
        )

        $script:MockMembers = @(
            [PSCustomObject]@{ User = 'member1@domain.de'; Role = 'Member' }
            [PSCustomObject]@{ User = 'member2@domain.de'; Role = 'Member' }
        )

        $script:MockGuests = @(
            [PSCustomObject]@{ User = 'guest@external.de'; Role = 'Guest' }
        )
    }

    Context 'Wenn Benutzer Owner ist' {

        BeforeEach {
            Mock Get-CsOnlineUser { throw 'Nicht verbunden' }
            Mock Connect-MicrosoftTeams { }
            Mock Get-Team { $script:MockTeam }
            Mock Get-TeamUser {
                param($GroupId, $Role)
                switch ($Role) {
                    'Owner'  { $script:MockOwners }
                    'Member' { $script:MockMembers }
                    'Guest'  { $script:MockGuests }
                }
            }
            Mock Get-UnifiedGroup { $null }
        }

        It 'Sollte Team zurückgeben wenn UPN in Owner-Liste' {
            $result = Get-TeamsWhereUserIsOwner -Upn $script:TestUpn
            $result | Should -Not -BeNullOrEmpty
            $result.DisplayName | Should -Be 'Test Team'
        }

        It 'Sollte korrekte Mitglieder-Zusammenfassung erstellen' {
            $result = Get-TeamsWhereUserIsOwner -Upn $script:TestUpn
            $result.Mitglieder | Should -Be '5 gesamt (Owner: 2, Member: 2, Guest: 1)'
        }

        It 'Sollte Owner-Liste korrekt formatieren' {
            $result = Get-TeamsWhereUserIsOwner -Upn $script:TestUpn
            $result.Owner | Should -Match $script:TestUpn
            $result.Owner | Should -Match 'other.owner@domain.de'
        }

        It 'Sollte Ablaufdatum als "Nicht gesetzt" anzeigen wenn nicht vorhanden' {
            $result = Get-TeamsWhereUserIsOwner -Upn $script:TestUpn
            $result.Ablaufdatum | Should -Be 'Nicht gesetzt'
        }
    }

    Context 'Wenn Benutzer kein Owner ist' {

        BeforeEach {
            Mock Get-CsOnlineUser { throw 'Nicht verbunden' }
            Mock Connect-MicrosoftTeams { }
            Mock Get-Team { $script:MockTeam }
            Mock Get-TeamUser {
                param($GroupId, $Role)
                if ($Role -eq 'Owner') {
                    @([PSCustomObject]@{ User = 'other.owner@domain.de'; Role = 'Owner' })
                }
            }
        }

        It 'Sollte nichts zurückgeben' {
            $result = Get-TeamsWhereUserIsOwner -Upn 'nicht.owner@domain.de'
            $result | Should -BeNullOrEmpty
        }
    }

    Context 'Ablaufdatum-Warnungen' {

        BeforeEach {
            Mock Get-CsOnlineUser { throw 'Nicht verbunden' }
            Mock Connect-MicrosoftTeams { }
            Mock Get-Team { $script:MockTeam }
            Mock Get-TeamUser {
                param($GroupId, $Role)
                switch ($Role) {
                    'Owner'  { $script:MockOwners }
                    'Member' { @() }
                    'Guest'  { @() }
                }
            }
        }

        It 'Sollte Warnung anzeigen wenn Ablauf innerhalb Schwellwert' {
            $futureDate = (Get-Date).AddDays(15)
            Mock Get-UnifiedGroup { [PSCustomObject]@{ ExpirationTime = $futureDate } }

            $result = Get-TeamsWhereUserIsOwner -Upn $script:TestUpn -WarningDays 30
            $result.Ablaufdatum | Should -Match 'WARNUNG'
        }

        It 'Sollte kritische Warnung anzeigen wenn bereits abgelaufen' {
            $pastDate = (Get-Date).AddDays(-5)
            Mock Get-UnifiedGroup { [PSCustomObject]@{ ExpirationTime = $pastDate } }

            $result = Get-TeamsWhereUserIsOwner -Upn $script:TestUpn
            $result.Ablaufdatum | Should -Match 'KRITISCH'
        }

        It 'Sollte keine Warnung anzeigen wenn Ablauf außerhalb Schwellwert' {
            $futureDate = (Get-Date).AddDays(60)
            Mock Get-UnifiedGroup { [PSCustomObject]@{ ExpirationTime = $futureDate } }

            $result = Get-TeamsWhereUserIsOwner -Upn $script:TestUpn -WarningDays 30
            $result.Ablaufdatum | Should -Not -Match 'WARNUNG'
            $result.Ablaufdatum | Should -Not -Match 'KRITISCH'
        }
    }

    Context 'Verbindungsprüfung' {

        It 'Sollte Connect-MicrosoftTeams aufrufen wenn nicht verbunden' {
            Mock Get-CsOnlineUser { throw 'Nicht verbunden' }
            Mock Connect-MicrosoftTeams { }
            Mock Get-Team { }

            Get-TeamsWhereUserIsOwner -Upn $script:TestUpn

            Should -Invoke Connect-MicrosoftTeams -Times 1
        }

        It 'Sollte Connect-MicrosoftTeams nicht aufrufen wenn bereits verbunden' {
            Mock Get-CsOnlineUser { [PSCustomObject]@{ DisplayName = 'Test' } }
            Mock Connect-MicrosoftTeams { }
            Mock Get-Team { }

            Get-TeamsWhereUserIsOwner -Upn $script:TestUpn

            Should -Invoke Connect-MicrosoftTeams -Times 0
        }
    }
}

Describe 'Skript-Metadaten' {

    It 'Sollte #Requires -Modules MicrosoftTeams haben' {
        $content = Get-Content $script:ScriptPath -Raw
        $content | Should -Match '#Requires -Modules MicrosoftTeams'
    }

    It 'Sollte Comment-Based Help haben' {
        $content = Get-Content $script:ScriptPath -Raw
        $content | Should -Match '\.SYNOPSIS'
        $content | Should -Match '\.DESCRIPTION'
        $content | Should -Match '\.PARAMETER'
        $content | Should -Match '\.EXAMPLE'
    }
}
