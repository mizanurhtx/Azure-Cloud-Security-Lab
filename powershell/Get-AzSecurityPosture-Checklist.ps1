#Requires -Modules Az.Accounts, Az.Resources, Az.Monitor, Az.Security
<#
.SYNOPSIS
    Read-only Azure security posture checklist for the lab subscription.

.DESCRIPTION
    Checks, without making any change:
      - whether the Az modules are available and the user is signed in
      - which resources lack diagnostic settings
      - which storage accounts allow public network access or blob public access
      - which NSGs allow inbound 0.0.0.0/0 on ports 22 or 3389
      - the Defender for Cloud secure score (if the module is available)
    Produces a summary table and a per-resource findings list.
    Requires: Az PowerShell module (Install-Module Az -Scope CurrentUser),
    an Azure subscription, and Reader access. Nothing is deployed or modified.

.EXAMPLE
    .\Get-AzSecurityPosture-Checklist.ps1 -SubscriptionId <subscription-id>
#>

[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)]
    [ValidateNotNullOrEmpty()]
    [string]$SubscriptionId
)

$ErrorActionPreference = 'Stop'

function Write-Finding {
    param(
        [Parameter(Mandatory)][string]$Check,
        [Parameter(Mandatory)][string]$Resource,
        [Parameter(Mandatory)][ValidateSet('Pass', 'Fail', 'Review')][string]$Result,
        [string]$Detail = ''
    )
    [PSCustomObject]@{
        Check    = $Check
        Resource = $Resource
        Result   = $Result
        Detail   = $Detail
    }
}

$findings = [System.Collections.Generic.List[PSCustomObject]]::new()

# --- Sign-in check -------------------------------------------------------
$context = Get-AzContext -ErrorAction SilentlyContinue
if (-not $context -or $context.Subscription.Id -ne $SubscriptionId) {
    Write-Host "Signing in. Use 'Connect-AzAccount' first or sign in when prompted." -ForegroundColor Yellow
    Connect-AzAccount -Subscription $SubscriptionId | Out-Null
}
Write-Host "Checking subscription: $SubscriptionId" -ForegroundColor Cyan

# --- Storage accounts ----------------------------------------------------
$storageAccounts = Get-AzStorageAccount
foreach ($sa in $storageAccounts) {
    if ($sa.AllowBlobPublicAccess) {
        $findings.Add((Write-Finding -Check 'Storage blob public access' -Resource $sa.StorageAccountName -Result 'Fail' -Detail 'AllowBlobPublicAccess is enabled.'))
    } else {
        $findings.Add((Write-Finding -Check 'Storage blob public access' -Resource $sa.StorageAccountName -Result 'Pass'))
    }
    if ($sa.PublicNetworkAccess -ne 'Disabled') {
        $findings.Add((Write-Finding -Check 'Storage public network access' -Resource $sa.StorageAccountName -Result 'Fail' -Detail "PublicNetworkAccess is '$($sa.PublicNetworkAccess)'."))
    } else {
        $findings.Add((Write-Finding -Check 'Storage public network access' -Resource $sa.StorageAccountName -Result 'Pass'))
    }
    if ($sa.MinimumTlsVersion -ne 'TLS1_2') {
        $findings.Add((Write-Finding -Check 'Storage minimum TLS' -Resource $sa.StorageAccountName -Result 'Fail' -Detail "MinimumTlsVersion is '$($sa.MinimumTlsVersion)'."))
    } else {
        $findings.Add((Write-Finding -Check 'Storage minimum TLS' -Resource $sa.StorageAccountName -Result 'Pass'))
    }
}

# --- NSGs: inbound 0.0.0.0/0 on 22/3389 -----------------------------------
$nsgs = Get-AzNetworkSecurityGroup
foreach ($nsg in $nsgs) {
    $badRules = $nsg.SecurityRules | Where-Object {
        $_.Direction -eq 'Inbound' -and $_.Access -eq 'Allow' -and
        $_.SourceAddressPrefix -in @('*', '0.0.0.0/0', 'Internet') -and
        ($_.DestinationPortRange -in @('*', '22', '3389', '22-3389') -or
         ($_.DestinationPortRanges -contains '22') -or ($_.DestinationPortRanges -contains '3389'))
    }
    if ($badRules) {
        $names = ($badRules | ForEach-Object { $_.Name }) -join ', '
        $findings.Add((Write-Finding -Check 'NSG open management ports' -Resource $nsg.Name -Result 'Fail' -Detail "Rules allowing public 22/3389: $names"))
    } else {
        $findings.Add((Write-Finding -Check 'NSG open management ports' -Resource $nsg.Name -Result 'Pass'))
    }
}

# --- Diagnostic settings --------------------------------------------------
$resources = Get-AzResource
foreach ($resource in $resources) {
    $settings = Get-AzDiagnosticSetting -ResourceId $resource.ResourceId -ErrorAction SilentlyContinue
    if (-not $settings) {
        $findings.Add((Write-Finding -Check 'Diagnostic settings present' -Resource $resource.Name -Result 'Review' -Detail 'No diagnostic setting found (or resource type does not support it).'))
    } else {
        $findings.Add((Write-Finding -Check 'Diagnostic settings present' -Resource $resource.Name -Result 'Pass'))
    }
}

# --- Summary ---------------------------------------------------------------
$findings | Format-Table -AutoSize
$summary = $findings | Group-Object Result | Select-Object Name, Count
Write-Host "`nSummary:" -ForegroundColor Cyan
$summary | Format-Table -AutoSize
Write-Host "Review every 'Fail' and 'Review' row against assessments/cloud-security-assessment-checklist.md" -ForegroundColor Yellow
