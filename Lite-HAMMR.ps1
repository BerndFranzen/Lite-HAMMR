<#

    SWGOH Mod-HAMMR Lite Build 26-37 (c)2026 SuperSix/The REKoning

#>

<# 

Changes

- Main Meta reference changed from Top-100 Guilds to Kyber
- MMSCore suffix (T) added for Top-100 Guilds reference
- Major code cleanup and optimizations

Bugfixes

- 

#>

# CSS for output table form

param(
    [Parameter(Mandatory = $true)]
    [ValidateScript({
        if ($_ -match '^\d{9}$') { $true }
        else { throw "Please provide a valid allycode (e.g. 832123322)."}
    })]
    [string]$AllyCode
)

$header = @"
<style>

    h1 {
        font-family: Arial, Helvetica, sans-serif;
        color: #e68a00;
        font-size: 28px;
    }
    
    table {
		font-size: 12px;
		border: 0px; 
		font-family: Arial, Helvetica, sans-serif;
        width:100%
    } 
	
    td {
		padding: 4px;
		margin: 0px;
		border: 0;
	}
	
    th {
        background: #395870;
        background: linear-gradient(#49708f, #293f50);
        color: #fff;
        font-size: 11px;
        padding: 10px 15px;
        vertical-align: middle;   
	}

    tbody tr:nth-child(even) {
        background: #f0f0f2;
        vertical-align: middle;
    }

</style>

"@



function CheckPrerequisites() {

    Clear-Host
    Write-Host $VersionString -ForegroundColor Green -NoNewline
    Write-Host "",$PSEdition -ForegroundColor DarkGray  
    Write-Host 

    # Check if all prerequisites are met
    
    $ParseModule = Get-Module PSParseHTML -ListAvailable -ErrorAction SilentlyContinue
    If ($null -eq $ParseModule) { Install-Module -Name PSParseHTML -AllowClobber -Force }

}

function InvokeWebRequest($URL) {

    if ($PSEdition -eq "Core") {

        $Response = Invoke-WebRequest -Uri $URL -Headers $RequestHeader -HttpVersion "3.0" -ErrorAction SilentlyContinue

    } else {

        $Response = Invoke-WebRequest -Uri $URL -Headers $RequestHeader -ErrorAction SilentlyContinue -UseBasicParsing

    }

    
    if ($Response.StatusCode -ne 200) {
        Write-Host "Error: Unable to retrieve data from $URL. Status code: $($Response.StatusCode)" -ForegroundColor Red
        return $null
    }

    return $Response.Content | ConvertFrom-Json
}


function Write-HtmlOutput($Content,$TargetPath) {

    if ($Content) {

        $Content. `
            Replace("Transmitter","Transmitter</br>(Square)"). `
            Replace("Receiver","Receiver</br>(Arrow)"). `
            Replace("Processor","Processor</br>(Diamond)"). `
            Replace("Holo-Array","Holo-Array</br>(Triangle)"). `
            Replace("Data-Bus","Data-Bus</br>(Circle)"). `
            Replace("Multiplexer","Multiplexer</br>(Cross)"). `
            Replace("UNDERON","<u>"). `
            Replace("UNDEROFF","</u>"). `
            Replace("STRIKEON","<s>"). `
            Replace("STRIKEOFF","</s>"). `
            Replace("BOLD","<b>"). `
            Replace("<td>BGIVORY","<td style='background-color:ivory'>"). `
            Replace("<td>BGGREEN","<td style='background-color:lightgreen'>"). `
            Replace("<td>BGVIOLET","<td style='background-color:violet'>"). `
            Replace("<td>BGGOLD","<td style='background-color:gold'>"). `
            Replace("<td>BGBLUE","<td style='background-color:skyblue'>"). `
            Replace("<td>BGRED","<td style='background-color:lightcoral'>"). `
            Replace("<td>BLUE","<td style='color:blue'>"). `
            Replace("<td>GOLD","<td style='color:orange'>").`
            Replace("<td>RED","<td style='color:red'>") |`
            Out-File $TargetPath -Encoding unicode -ErrorAction SilentlyContinue

    }
}


# Define static data

$ModSetShort = ("","HE","OF","DE","SP","CC","CD","PO","TE")
$ModSetLong = ("","Health","Offense","Defense","Speed","Critical Chance","Critical Damage","Potency","Tenacity") 
$SlotNameList = ("","","Transmitter","Receiver","Processor","Holo-Array","Data-Bus","Multiplexer")
$ModMetaUrlList = ("https://swgoh.gg/stats/mod-meta-report/all/","https://swgoh.gg/stats/mod-meta-report/","https://swgoh.gg/stats/mod-meta-report/guilds_100_gp/")
$ModMetaModeList = ("Kyber","Top100","All")

$VersionString = "SWGOH Mod-HAMMR Lite Build 26-37 (c)2026 SuperSix/The REKoning"

if ($PSEdition -eq "Core") { 

    $RequestHeader = @{
        "cache-control"="no-cache"
        "x-gg-bot-access"="31a9a"
        "Accept-Encoding" = "gzip, deflate, br"
    }
} else {
    $RequestHeader = @{
        "cache-control"="no-cache"
        "x-gg-bot-access"="31a9a"
    }
}


# Load player data

Write-Host "Calculating statistics for " -foregroundcolor green -NoNewline

$RosterInfo = InvokeWebRequest ("http://swgoh.gg/api/player/" + $AllyCode)
Write-Host $RosterInfo.data.name, "" -foregroundcolor blue -NoNewline
Write-Host $RosterInfo.data.last_updated -ForegroundColor DarkGray

Write-Host "Loading support data" -ForegroundColor Green


$MetaHash = @{}

ForEach ($ModMetaUrl in $ModMetaUrlList) {

    if ($PSEdition -eq "Core") { 

        $RawMetaInfo = Optimize-HTML -Content (Invoke-WebRequest $ModMetaUrl -Headers $RequestHeader -HttpVersion "3.0").Content

    } else {    

        $Content = (Invoke-WebRequest $ModMetaUrl -Headers $RequestHeader -usebasicparsing).Content
        $RawMetaInfo = Optimize-HTML -Content $Content

    }

    $RawMetaInfo = $RawMetaInfo. `
        Replace('<div class="stat-mod-set-def-icon stat-mod-set-def-icon--is-maxed stat-mod-set-def-icon--set-1"','Health / <div class="'). `
        Replace('<div class="stat-mod-set-def-icon stat-mod-set-def-icon--is-maxed stat-mod-set-def-icon--set-2"','Offense / <div class="'). `
        Replace('<div class="stat-mod-set-def-icon stat-mod-set-def-icon--is-maxed stat-mod-set-def-icon--set-3"','Defense / <div class="'). `
        Replace('<div class="stat-mod-set-def-icon stat-mod-set-def-icon--is-maxed stat-mod-set-def-icon--set-4"','Speed / <div class="'). `
        Replace('<div class="stat-mod-set-def-icon stat-mod-set-def-icon--is-maxed stat-mod-set-def-icon--set-5"','Critical Chance / <div class="'). `
        Replace('<div class="stat-mod-set-def-icon stat-mod-set-def-icon--is-maxed stat-mod-set-def-icon--set-6"','Critical Damage / <div class="'). `
        Replace('<div class="stat-mod-set-def-icon stat-mod-set-def-icon--is-maxed stat-mod-set-def-icon--set-7"','Potency / <div class="'). `
        Replace('<div class="stat-mod-set-def-icon stat-mod-set-def-icon--is-maxed stat-mod-set-def-icon--set-8"','Tenacity / <div class="')

    $RawMetaList = (ConvertFrom-HtmlTable -Content $RawMetaInfo) | Where-Object {$_.Receiver -ne ""}
    $RawMetaList | Add-Member -Name "base_id" -MemberType NoteProperty -Value ""

    If ($ModMetaUrl -like "*/all/*") { 
        
        $RawMetaList | Add-Member -Name "Mode" -MemberType NoteProperty -Value "All"
        $MetaCharList = @()
               
    } elseif ($ModMetaUrl -like "*/guilds_100_gp/*") {
        
        $RawMetaList | Add-Member -Name "Mode" -MemberType NoteProperty -Value "Top100"
    
    } else {
        
        $RawMetaList | Add-Member -Name "Mode" -MemberType NoteProperty -Value "Kyber"
    
    }

    ForEach ($RawMetaObject in $RawMetaList) {

        if ($PSEdition -eq "Desktop") { 

            $SearchTarget = (($RosterInfo.units.data) | Where-Object {[Text.Encoding]::UTF8.GetString([Text.Encoding]::GetEncoding(1252).GetBytes($_.name)) -like $RawMetaObject.Character}).base_id

        } else {

            $SearchTarget = (($RosterInfo.units.data) | Where-Object {$_.name -like $RawMetaObject.Character}).base_id

        }

        if ($Searchtarget) {

            $RawMetaObject.base_id = $SearchTarget
            $RawMetaObject.Sets = $RawMetaObject.Sets.trim(" / ").Split([string[]]@(' / '),[System.StringSplitOptions]::None) | Where-Object {$_} | Sort-Object # $SetResults | Where-Object {$_}
            $RawMetaObject.Receiver = $RawMetaObject.Receiver.Split([string[]]@(' / '),[System.StringSplitOptions]::None) | Where-Object {$_} | Sort-Object
            $RawMetaObject.Multiplexer = $RawMetaObject.Multiplexer.Split([string[]]@(' / '),[System.StringSplitOptions]::None) | Where-Object {$_} | Sort-Object
            $RawMetaObject."Holo-Array" = $RawMetaObject."Holo-Array".Split([string[]]@(' / '),[System.StringSplitOptions]::None) | Where-Object {$_} | Sort-Object
            $RawMetaObject."Data-Bus" = $RawMetaObject."Data-Bus".Split([string[]]@(' / '),[System.StringSplitOptions]::None) | Where-Object {$_} | Sort-Object
            $RawMetaObjectV2 = @{}
            $RawMetaObjectV2[$RawMetaObject.Mode] = $RawMetaObject | Select-Object -ExcludeProperty Character,Mode,base_id
            $MetaHash[($RawMetaObject.base_id)] += $RawMetaObjectV2 

            $MetaCharList += $RawMetaObject.base_id

        }        
    }
}

$ModTeamObj=[ordered]@{Name="";"Power"=0;"Gear"="";"Speed"="";"MMScore"=0;"Mod-Sets"="";"Transmitter"="";"Receiver"="";"Processor"="";"Holo-Array"="";"Data-Bus"="";"Multiplexer"=""}

# Start player analysis


$ModRoster=@()
$ModList = $RosterInfo.mods | Where-Object {$_.level -eq 15 -and $_.Rarity -ge 5 -and $_.character -ne $null} 

$ModHash = @{}
    ForEach ($Mod in $ModList) {

        if (-not $ModHash.ContainsKey($Mod.character)) { 
            
            $ModHash[$Mod.character] = @{}
        
        } 

        $ModHash[$Mod.character][($Mod.Slot.ToString())] = $Mod

    }

$ModRosterInfo = $RosterInfo.Units.Data | Where-Object {($_.combat_type -eq 1) -and ($_.Level -ge 50) -and ($MetaCharList -contains $_.base_id)}

$ModTeam = New-Object PSObject -Property $ModTeamObj

ForEach ($Char in $ModRosterInfo) {


    if ($PSEdition -eq "Desktop") { 

        $ModTeam.Name = [Text.Encoding]::UTF8.GetString([Text.Encoding]::GetEncoding(1252).GetBytes($Char.name))

    } else {

        $ModTeam.Name = $Char.name

    }

    $ModTeam.Speed = "{0:0} ({1:0})" -f $Char.stats.5,$Char.stat_diffs.5 
    $ModTeam.Power = $Char.power

    if ($Char.relic_tier -gt 2) {
        
        $ModTeam.Gear = "R{0:00}" -f ($Char.relic_tier -2)

    } else {

        $ModTeam.Gear = "G{0:00}" -f ($Char.gear_level)
        
        if (($Char.gear | Where-Object {$_.is_obtained -eq $true}).count -gt 0) {
            
            $ModTeam.Gear = $ModTeam.Gear + "+" + ($Char.gear | Where-Object {$_.is_obtained -eq $true}).count
        
        }

    }

    $FinalMMScore = 0;
    $EquippedModsets = $Char.mod_set_ids
    $EquippedMods = $ModHash[$Char.base_id]

    ForEach($ModMetaMode in $ModMetaModeList) {

        if ($FinalMMScore -lt 100) {

            $MMScore = 0
            $RequiredMods = $MetaHash[$Char.base_id][$ModMetaMode]

            if ($RequiredMods) {

                $RequiredModSets = $RequiredMods.Sets

                $ModTeam."Mod-Sets" = $RequiredModSets -join " / "
                
                if (($RequiredModSets -contains "Offense" -and $EquippedModsets -contains 2) -or ($RequiredModSets -contains "Speed" -and $EquippedModsets -contains 4) -or ($RequiredModSets -contains "Critical Damage" -and $EquippedModsets -contains 6)) {$MMScore += 20}

                $MMScore += 10 * (($RequiredModSets | Where-Object {$_ -eq "Health"}).count,($EquippedModsets | Where-Object {$_ -eq 1}).Count | Measure-Object -Minimum).Minimum 
                $MMScore += 10 * (($RequiredModSets | Where-Object {$_ -eq "Defense"}).count,($EquippedModsets | Where-Object {$_ -eq 3}).Count | Measure-Object -Minimum).Minimum 
                $MMScore += 10 * (($RequiredModSets | Where-Object {$_ -eq "Critical Chance"}).count,($EquippedModsets | Where-Object {$_ -eq 5}).Count | Measure-Object -Minimum).Minimum 
                $MMScore += 10 * (($RequiredModSets | Where-Object {$_ -eq "Potency"}).count,($EquippedModsets | Where-Object {$_ -eq 7}).Count | Measure-Object -Minimum).Minimum 
                $MMScore += 10 * (($RequiredModSets | Where-Object {$_ -eq "Tenacity"}).count,($EquippedModsets | Where-Object {$_ -eq 8}).Count | Measure-Object -Minimum).Minimum 

                if ($MMScore -lt 30) {$ModTeam."Mod-Sets" = "RED" + $ModTeam."Mod-Sets"}
            
                ForEach ($Slot in (2..7)) {
                    
                    if ($EquippedMods) {

                        $SelectedMod = $EquippedMods[$Slot.ToString()]

                    } else {

                        $SelectedMod = $null
                    }

                    $SlotName=$SlotNameList[$Slot]
        
                    switch ($Slot) {
                        
                        2 { $RequiredPrimaries = "Offense" }
                        3 { $RequiredPrimaries = $RequiredMods."Receiver" }
                        4 { $RequiredPrimaries = "Defense" }
                        5 { $RequiredPrimaries = $RequiredMods."Holo-Array" }
                        6 { $RequiredPrimaries = $RequiredMods."Data-Bus" }
                        7 { $RequiredPrimaries = $RequiredMods."Multiplexer" }
            
                    }

                    if (($RequiredPrimaries -contains $SelectedMod.primary_stat.name) -and ($RequiredModSets -contains $ModSetLong[$SelectedMod.set])) {

                        $MMScore += 5 # Mod primary matches meta

                        if (($SelectedMod.primary_stat.stat_id -eq 5) -or ($SelectedMod.secondary_stats.stat_id -contains 5)) { 
                            
                            $MMScore += 5 # Mod has speed on it or is excluded via Need4Speed list

                            if ($SelectedMod.primary_stat.stat_id -eq 5) {
                            
                                $ModSpeed = ("{0:00}" -f [int]$SelectedMod.primary_stat.display_value)
                            
                            } elseif ($SelectedMod.secondary_stats.stat_id -contains 5) {
                                
                                $ModSpeed = ("{0:00} " -f [int]($SelectedMod.secondary_stats | Where-Object {$_.Stat_id -eq 5}).display_value) + " (" + ($SelectedMod.secondary_stats | Where-Object {$_.Stat_id -eq 5}).roll + ")"
                                
                            } else {

                                $ModSpeed = "00"

                            }

                            $ModTeam.($Slotname) = [string]($ModSpeed + " - " + $ModSetShort[$SelectedMod.set] + " - " +  $SelectedMod.primary_stat.name.Replace("Critical","Crit."))

                            $ModTeam.($Slotname) += ("+" * ($SelectedMod.secondary_stats.name | Where-Object {$_ -like $SelectedMod.primary_stat.name}).count )
                            $ModTeam.($Slotname) += ("*" * ($SelectedMod.secondary_stats.name | Where-Object {$RequiredModSets -contains $_ -and $_ -notlike "Speed"}).count )


                            if ($SelectedMod.rarity -gt 5) {$ModTeam.($Slotname) = "BOLD" + $ModTeam.($Slotname)}

                            if ($SelectedMod.tier -eq 1){ $ModTeam.($Slotname) = "BGIVORY" + $ModTeam.($Slotname) }
                            if ($SelectedMod.tier -eq 2){ $ModTeam.($Slotname) = "BGGREEN" + $ModTeam.($Slotname) }
                            if ($SelectedMod.tier -eq 3){ $ModTeam.($Slotname) = "BGBLUE" + $ModTeam.($Slotname) }
                            if ($SelectedMod.tier -eq 4){ $ModTeam.($Slotname) = "BGVIOLET" + $ModTeam.($Slotname) }
                            if ($SelectedMod.tier -eq 5){ $ModTeam.($Slotname) = "BGGOLD" + $ModTeam.($Slotname) }
                                            
                        } else {$ModTeam.($Slotname) = "RED" + ($RequiredPrimaries -join " / ").Replace("Critical","Crit.")} 
                    } else {$ModTeam.($Slotname) = "RED" + ($RequiredPrimaries -join " / ").Replace("Critical","Crit.")}

                }
                
                $ModTeam."Mod-Sets" = $ModTeam."Mod-Sets".Replace("Tenacity / Tenacity / Tenacity","Tenacity (x3)").Replace("Tenacity / Tenacity","Tenacity (x2)").Replace("Health / Health / Health","Health (x3)").Replace("Health / Health","Health (x2)").Replace("Defense / Defense / Defense","Defense (x3)")
                $ModTeam."Mod-Sets" = $ModTeam."Mod-Sets".Replace("Defense / Defense","Defense (x2)").Replace("Potency / Potency / Potency","Potency (x3)").Replace("Potency / Potency","Potency (x2)")
                $ModTeam."Mod-Sets" = $ModTeam."Mod-Sets".Replace("Critical Chance / Critical Chance / Critical Chance","Crit. Chance (x3)").Replace("Critical Chance / Critical Chance","Crit. Chance (x2)").Replace("Critical","Crit.")
                
                if ($MMScore -eq 90) {
                
                    $MMScore = 100 + ($EquippedMods.values | Where-Object {$_.rarity -gt 5}).count * 5

                        if ($MMScore -eq 130 -and ($EquippedMods.values | Where-Object {$_.rarity -gt 5 -and $_.tier -eq 5}).count -eq 6) {$MMScore = 150}

                } 

                $ModTeam.MMScore = $MMScore

                if ($ModMetaMode -like "Kyber") { 
                    
                    $FinalModTeam = ($ModTeam).psobject.copy()
                    $FinalMMScore = $MMScore

                } elseif ($ModMetaMode -like "Top100" -and $MMScore -gt $FinalMMScore ) {

                    $ModTeam.MMScore = [string]$ModTeam.MMScore + " (T)"
                    $FinalModTeam = ($ModTeam).psobject.copy()
                    $FinalMMScore = $MMScore                    
                    
                } elseif ($ModMetaMode -like "All" -and $MMScore -gt $FinalMMScore ) { 
                    $ModTeam.MMScore = [string]$ModTeam.MMScore + " (A)"
                    $FinalModTeam = ($ModTeam).psobject.copy()
                    $FinalMMScore = $MMScore
                }
            }
        }
    }
    
    if ($FinalMMscore -ge 130) {$FinalModTeam.MMScore = "BOLD" + $FinalModTeam.MMScore}

    $ModRoster = $ModRoster + $FinalModTeam

} # ForEach

$ModRoster = $ModRoster | Sort-Object @{Expression="Power"; Descending=$true},@{Expression="Name"; Descending=$false}

Write-HtmlOutput -content ($ModRoster | ConvertTo-Html -PreContent ("<H1> <Center>" + $Rosterinfo.data.name + "</H1>") -Head $header ) -TargetPath  ($RosterInfo.data.Name + ".htm" )
