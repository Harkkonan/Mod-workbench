param(
    [string]$Root = ""
)

$ErrorActionPreference = "Stop"

if ([string]::IsNullOrWhiteSpace($Root)) {
    $Root = (Resolve-Path (Join-Path $PSScriptRoot "..\..\..")).Path
} else {
    $Root = (Resolve-Path $Root).Path
}

$ModDir = Join-Path $Root "mods\WR_GalensOldContacts_v001"
$ReportsDir = Join-Path $ModDir "reports"
New-Item -ItemType Directory -Force $ReportsDir | Out-Null

$rg = Get-Command rg -ErrorAction SilentlyContinue
if (-not $rg) {
    throw "ripgrep (rg) was not found. Install rg or add a fallback script before running this search pack."
}

$common = @(
    "-n",
    "-i",
    "--hidden",
    "--glob", "!**/.git/**",
    "--glob", "!**/Saved/**",
    "--glob", "!mods/WR_GalensOldContacts_v001/reports/**"
)

function Write-Report {
    param(
        [string]$Name,
        [string[]]$RgArgs,
        [string[]]$Paths = @(".")
    )

    $outFile = Join-Path $ReportsDir $Name
    $commandText = "rg " + (($RgArgs + $Paths) -join " ")

    Push-Location $Root
    try {
        $lines = & rg @RgArgs @Paths 2>&1
        $exit = $LASTEXITCODE
    } finally {
        Pop-Location
    }

    $header = @(
        "# $Name",
        "# Generated: $((Get-Date).ToString("s"))",
        "# Root: $Root",
        "# Command: $commandText",
        "# ExitCode: $exit",
        ""
    )

    if ($exit -eq 1 -or -not $lines) {
        $body = @("NO MATCHES")
    } else {
        $body = $lines
    }

    $header + $body | Set-Content -Encoding UTF8 $outFile
}

function Write-SkippedReport {
    param(
        [string]$Name,
        [string]$Reason
    )

    $outFile = Join-Path $ReportsDir $Name
    @(
        "# $Name",
        "# Generated: $((Get-Date).ToString("s"))",
        "# Root: $Root",
        "",
        "SKIPPED: $Reason"
    ) | Set-Content -Encoding UTF8 $outFile
}

Write-Report -Name "00_market_start_broad_hits.txt" -RgArgs ($common + @("Galen|Tortuga|Smuggler|Smugglers|Reputation|Faction|Veteran|Insignia|Letter of Favor|Merchant Contract|Market|Provisioner|Buyer|Quest|Dialogue|TradeOutpost|CoinPiastre"))
Write-Report -Name "01_galen.txt" -RgArgs ($common + @("Galen|Doctor Galen|Dr\.?\s*Galen"))
Write-Report -Name "02_galen_quests.txt" -RgArgs ($common + @("I Need a Bigger Boat|Bigger Boat|Rescuing the Crew|Catastrophe.?s Aftermath|Bitter Pill|Is something troubling you"))
Write-Report -Name "03_dialogue_quest_reward.txt" -RgArgs ($common + @("Dialogue|Dialog|Conversation|Talk to Doctor Galen|Talk to Galen|Objective|QuestReward|Reward"))
Write-Report -Name "04_people_of_tortuga.txt" -RgArgs ($common + @("Tortuga|People of Tortuga|Charlie Sharpe|ResidentOfTortuga|Civilians|Refugee"))
Write-Report -Name "05_smugglers.txt" -RgArgs ($common + @("Smuggler|Smugglers|Port Royal|Smugglers of Port Royal|Marita|Marita Suarez"))
Write-Report -Name "06_buccaneers.txt" -RgArgs ($common + @("Buccaneer|Buccaneers|Rogue Buccaneers|Henri|Boucher|Glorious Hunters|Tanned Hides|Gunpowder"))
Write-Report -Name "07_brethren.txt" -RgArgs ($common + @("Brethren|Brethren of The Coast|Hornigold|Brig|Frigate|Ship Design"))
Write-Report -Name "08_reputation_system.txt" -RgArgs ($common + @("Reputation|Faction|Bounty Agent|FactionLevel|ReputationLevel|RequiredReputation|Favor Required|Rep\.? Level"))
Write-Report -Name "09_reputation_items.txt" -RgArgs ($common + @("Newhand|Deckhand|Veteran|Old Salt|Old Sat|Insignia|Letter of Favor|Favor"))
Write-Report -Name "10_letter_of_favor_slug_terms.txt" -RgArgs ($common + @("did_reputation_factionsign_01|FactionSign|Favor|Reputation Conversion|Reputation per Item"))
Write-Report -Name "11_merchant_contracts_vendors.txt" -RgArgs ($common + @("Merchant Contract|TradeContact|Trade Contact|Food|Natural Resources|Animal Products|Provisioner|Buyer|Seller|Vendor|Merchant"))
Write-Report -Name "12_public_database_slugs_not_paths.txt" -RgArgs ($common + @("did_misc_tradecontact_food|did_misc_tradecontact_resources|did_misc_tradecontact_animals|employee_trader_food|employee_trader_resources|employee_trader_animals"))
Write-Report -Name "13_market_tradeoutpost_permit.txt" -RgArgs ($common + @("Market|Marketplace|TradeOutpost|Trade Outpost|Outpost|Permit|License|Contract|Trade Goods Merchant"))
Write-Report -Name "14_coinpiastre_exact_asset_name.txt" -RgArgs @("-n", "-S", "--hidden", "--glob", "!**/.git/**", "--glob", "!**/Saved/**", "--glob", "!mods/WR_GalensOldContacts_v001/reports/**", "DA_DID_Misc_CoinPiastre_T02")
Write-Report -Name "15_coinpiastre_exact_path.txt" -RgArgs @("-n", "-S", "--hidden", "--glob", "!**/.git/**", "--glob", "!**/Saved/**", "--glob", "!mods/WR_GalensOldContacts_v001/reports/**", "/R5BusinessRules/InventoryItems/DefaultItems/Misc/DA_DID_Misc_CoinPiastre_T02")
Write-Report -Name "16_currency.txt" -RgArgs ($common + @("CoinPiastre|Piastre|Coin|Currency|Wallet|Money|Guinea|Silver Coin|Gold Coin"))

$dumpPaths = @()
if (Test-Path (Join-Path $Root "CXXHeaderDump")) {
    $dumpPaths += "CXXHeaderDump"
}
if (Test-Path (Join-Path $Root "UE4SS_ObjectDump.txt")) {
    $dumpPaths += "UE4SS_ObjectDump.txt"
}

if ($dumpPaths.Count -gt 0) {
    Write-Report -Name "17_cxx_objectdump_systems.txt" -RgArgs @("-n", "-i", "R5.*(Quest|Dialogue|Dialog|Conversation|Reputation|Faction|Inventory|Item|Currency|Wallet|Vendor|Shop|Market|Merchant|Trade|Outpost|Provisioner|Buyer|Reward)") -Paths $dumpPaths
    Write-Report -Name "18_cxx_possible_grant_hooks.txt" -RgArgs @("-n", "-i", "Server|Reward|Grant|AddItem|Give|Inventory|Reputation|Currency|Wallet|Quest|Complete|Claim") -Paths $dumpPaths
} else {
    Write-SkippedReport "17_cxx_objectdump_systems.txt" "No CXXHeaderDump directory or UE4SS_ObjectDump.txt file exists under $Root."
    Write-SkippedReport "18_cxx_possible_grant_hooks.txt" "No CXXHeaderDump directory or UE4SS_ObjectDump.txt file exists under $Root."
}

Write-Report -Name "19_json_asset_hits.txt" -RgArgs ($common + @("--glob", "*.json", "Galen|Tortuga|Smuggler|Smugglers|Reputation|Faction|Veteran|Insignia|Letter of Favor|Merchant Contract|Market|Provisioner|Buyer|Quest|Dialogue|TradeOutpost|CoinPiastre"))
Write-Report -Name "20_names_table_hits.txt" -RgArgs ($common + @("--glob", "*names*.json", "Galen|TradeContact|CoinPiastre|FactionSign|Provisioner|Buyer|Merchant|Quest|Dialogue|Reward"))
Write-Report -Name "21_property_schema_hints.txt" -RgArgs ($common + @("--glob", "*.json", '"DisplayName"|"Description"|"Rewards"|"Reward"|"RequiredItems"|"Vendor"|"Price"|"FactionLevel"|"Reputation"|"StackSize"'))
Write-Report -Name "22_public_quest_slugs_not_paths.txt" -RgArgs ($common + @("factionquest_residentoftortuga_core|mainquest_ineedbiggerboat_core|mainquest_rescueofprosoners|sidequest_aboutdoctorsandsecretsquest|factionquest_buccaneer_core|sidequest_huntingforahunter|factionquest_smugglers_core"))
Write-Report -Name "23_story_item_crossrefs.txt" -RgArgs ($common + @("Charlie Sharpe|Healing Herbs|Crate of Medicine|Jim Godart|Tanned Hides|Homemade Gunpowder|Henri"))

$index = @(
    "# Galen's Old Contacts Report Index",
    "",
    "Generated: $((Get-Date).ToString("s"))",
    "Root: $Root",
    ""
)

Get-ChildItem $ReportsDir -Filter "*.txt" |
    Where-Object { $_.Name -ne "REPORT_INDEX.txt" } |
    Sort-Object Name |
    ForEach-Object {
    $contentLines = Get-Content $_.FullName
    $hitLines = @($contentLines | Where-Object {
        $_ -and
        -not $_.StartsWith("#") -and
        $_ -ne "NO MATCHES" -and
        -not $_.StartsWith("SKIPPED:")
    })
    $status = if ($contentLines -contains "NO MATCHES") { "no matches" } elseif (($contentLines | Where-Object { $_.StartsWith("SKIPPED:") }).Count -gt 0) { "skipped" } else { "$($hitLines.Count) hit lines" }
    $index += ("- ``{0}``: {1}" -f $_.Name, $status)
}

$index | Set-Content -Encoding UTF8 (Join-Path $ReportsDir "REPORT_INDEX.txt")

Write-Host "Wrote reports to $ReportsDir"
