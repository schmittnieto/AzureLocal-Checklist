<#
.SYNOPSIS
    Builds the embeddable Azure Local project checklist from the template and the item data.

.DESCRIPTION
    Reads src/checklist-items.json, validates every item against the schema described in the README
    (unique IDs, known categories, phases, priorities, owners and scope conditions, HTTPS sources
    with the MVP tracking ID on Microsoft Learn and other eligible Microsoft hosts,
    optional steps and definition of done, dependencies that exist, sit in the same or an earlier
    phase and form no cycle),
    then injects the data into src/checklist.template.html and writes Checklist/azurelocal-checklist.html.

    The output is one self-contained HTML file. Its styles are scoped to #alcl-root, every element ID
    starts with alcl- and the file is wrapped in Liquid raw tags, so it can be used as a Jekyll include as is.

    Runs in Windows PowerShell 5.1 and PowerShell 7.

.PARAMETER ValidateOnly
    Validates the item data and reports the counts without writing the output file.

.EXAMPLE
    .\Build-Checklist.ps1

    Validates the data and writes Checklist/azurelocal-checklist.html.

.EXAMPLE
    .\Build-Checklist.ps1 -ValidateOnly

    Validates the data only.
#>
[CmdletBinding()]
param(
    [switch]$ValidateOnly
)

Set-StrictMode -Version 2.0
$ErrorActionPreference = 'Stop'

$dataPath = Join-Path -Path $PSScriptRoot -ChildPath 'src\checklist-items.json'
$templatePath = Join-Path -Path $PSScriptRoot -ChildPath 'src\checklist.template.html'
$outputDir = Join-Path -Path $PSScriptRoot -ChildPath 'Checklist'
$outputPath = Join-Path -Path $outputDir -ChildPath 'azurelocal-checklist.html'

$utf8 = New-Object -TypeName System.Text.UTF8Encoding -ArgumentList $false
$json = [System.IO.File]::ReadAllText($dataPath, $utf8)
$data = $json | ConvertFrom-Json

$allowedWhen = @{
    deploy     = @('hci', 'rack', 'san', 'disagg', 'disc', 'multirack', 'sff', 'm365')
    start      = @('new', 'migrate', 'upgrade')
    source     = @('vmware', 'hyperv', 'physical')
    nodes      = @('1', '2', '3plus')
    storagenet = @('switched', 'switchless')
    identity   = @('ad', 'local')
    outbound   = @('direct', 'proxy')
    flags      = @('arcgw', 'pe', 'privpath', 'sdn', 'smp', 'arm', 'gpu', 'cvm')
    wl         = @('arcvm', 'aks', 'avd', 'sql', 'aio', 'foundry')
}

$categories = @($data.categories | ForEach-Object -Process { $_.key })
$phases = @($data.labels.phase.PSObject.Properties | ForEach-Object -Process { $_.Name })
$priorities = @($data.labels.sev.PSObject.Properties | ForEach-Object -Process { $_.Name })
$owners = @($data.labels.owner.PSObject.Properties | ForEach-Object -Process { $_.Name })

$errors = New-Object -TypeName System.Collections.Generic.List[string]
$dashPattern = '[' + [char]0x2013 + [char]0x2014 + ']'
$seen = @{}

# Links to these Microsoft hosts carry the MVP tracking ID, before any anchor.
$mvpHostPattern = '^https://(learn|azure|techcommunity|devblogs|mvp)\.microsoft\.com/'
$mvpTagPattern = '^[^#]*[?&]wt\.mc_id=MVP_579217(&|#|$)'

function Test-Condition {
    param(
        [Parameter(Mandatory = $true)] [string]$ItemId,
        [Parameter(Mandatory = $true)] [string]$Field,
        $Condition
    )
    if ($null -eq $Condition) { return }
    foreach ($property in $Condition.PSObject.Properties) {
        if (-not $allowedWhen.ContainsKey($property.Name)) {
            $errors.Add("${ItemId}: unknown key '$($property.Name)' in $Field")
            continue
        }
        foreach ($value in @($property.Value)) {
            if ($allowedWhen[$property.Name] -notcontains [string]$value) {
                $errors.Add("${ItemId}: unknown value '$value' for $Field.$($property.Name)")
            }
        }
    }
}

foreach ($item in $data.items) {
    $id = [string]$item.id
    if ($id -notmatch '^[A-Z][A-Z0-9]{1,4}-\d{3}$') { $errors.Add("Invalid ID '$id'") }
    if ($seen.ContainsKey($id)) { $errors.Add("Duplicate ID '$id'") } else { $seen[$id] = $true }
    if ($categories -notcontains $item.cat) { $errors.Add("${id}: unknown category '$($item.cat)'") }
    if ($phases -notcontains $item.phase) { $errors.Add("${id}: unknown phase '$($item.phase)'") }
    if ($priorities -notcontains $item.sev) { $errors.Add("${id}: unknown priority '$($item.sev)'") }
    if ($owners -notcontains $item.owner) { $errors.Add("${id}: unknown owner '$($item.owner)'") }
    if ([string]::IsNullOrWhiteSpace($item.title)) { $errors.Add("${id}: empty title") }
    if ($item.title -match $dashPattern -or $item.detail -match $dashPattern) { $errors.Add("${id}: contains an en or em dash") }
    $sources = @($item.src)
    if ($sources.Count -eq 0) { $errors.Add("${id}: no source") }
    foreach ($source in $sources) {
        if ([string]$source -notmatch '^https://[a-z0-9.-]+\.[a-z]{2,}(/|$)') { $errors.Add("${id}: invalid source '$source'") }
        elseif ([string]$source -match $mvpHostPattern -and [string]$source -notmatch $mvpTagPattern) { $errors.Add("${id}: source without the MVP tag '$source'") }
    }
    $names = $item.PSObject.Properties.Name
    if ($names -contains 'steps') {
        $steps = @($item.steps)
        if ($steps.Count -eq 0) { $errors.Add("${id}: steps is empty") }
        foreach ($step in $steps) {
            if ([string]::IsNullOrWhiteSpace([string]$step)) { $errors.Add("${id}: empty step") }
            elseif ([string]$step -match $dashPattern) { $errors.Add("${id}: a step contains an en or em dash") }
        }
    }
    if ($names -contains 'dod') {
        if ([string]::IsNullOrWhiteSpace([string]$item.dod)) { $errors.Add("${id}: empty dod") }
        elseif ([string]$item.dod -match $dashPattern) { $errors.Add("${id}: dod contains an en or em dash") }
    }
    if ($item.PSObject.Properties.Name -contains 'when') { Test-Condition -ItemId $id -Field 'when' -Condition $item.when }
    if ($item.PSObject.Properties.Name -contains 'unless') { Test-Condition -ItemId $id -Field 'unless' -Condition $item.unless }
}

# Dependencies: "after" lists IDs that must exist, can't point to the item itself or to a later phase
# and can't form a cycle.
$afterMap = @{}
$phaseOf = @{}
foreach ($item in $data.items) { $phaseOf[[string]$item.id] = [string]$item.phase }
foreach ($item in $data.items) {
    if ($item.PSObject.Properties.Name -notcontains 'after') { continue }
    $id = [string]$item.id
    $afterMap[$id] = @($item.after | ForEach-Object -Process { [string]$_ })
    foreach ($dependency in $afterMap[$id]) {
        if ($dependency -eq $id) { $errors.Add("${id}: depends on itself") }
        elseif (-not $seen.ContainsKey($dependency)) { $errors.Add("${id}: depends on unknown item '$dependency'") }
        elseif ($phases.IndexOf([string]$phaseOf[$dependency]) -gt $phases.IndexOf([string]$item.phase)) {
            $errors.Add("${id}: depends on '$dependency' from the later phase '$($phaseOf[$dependency])'")
        }
    }
}
$visitState = @{}
function Test-Cycle {
    param([Parameter(Mandatory = $true)] [string]$ItemId, [string[]]$Path = @())
    if ($visitState[$ItemId] -eq 2) { return }
    if ($visitState[$ItemId] -eq 1) {
        $loop = @($Path[([array]::IndexOf($Path, $ItemId))..($Path.Count - 1)]) + $ItemId
        $message = 'Dependency cycle: ' + ($loop -join ' > ')
        if (-not $errors.Contains($message)) { $errors.Add($message) }
        return
    }
    $visitState[$ItemId] = 1
    if ($afterMap.ContainsKey($ItemId)) {
        foreach ($dependency in $afterMap[$ItemId]) {
            if ($seen.ContainsKey($dependency)) { Test-Cycle -ItemId $dependency -Path ($Path + $ItemId) }
        }
    }
    $visitState[$ItemId] = 2
}
foreach ($key in @($afterMap.Keys)) { Test-Cycle -ItemId $key }

if ($errors.Count -gt 0) {
    $errors | ForEach-Object -Process { Write-Warning -Message $_ }
    throw "Validation failed with $($errors.Count) error(s)."
}

$summary = $data.items | Group-Object -Property cat | Sort-Object -Property { $categories.IndexOf($_.Name) } |
    Select-Object -Property @{ Name = 'Category'; Expression = { $_.Name } }, Count
$summary | Format-Table -AutoSize | Out-String
Write-Output ('{0} items valid.' -f @($data.items).Count)

if ($ValidateOnly) { return }

# Compact JSON and escape every '<' so the data can't close the script element it lives in.
$escapedLessThan = [string][char]92 + 'u003c'
$compact = ($data | ConvertTo-Json -Depth 10 -Compress).Replace([string][char]60, $escapedLessThan)
$template = [System.IO.File]::ReadAllText($templatePath, $utf8)
if (-not $template.Contains('__ALCL_DATA__')) { throw 'The template has no __ALCL_DATA__ placeholder.' }
$html = $template.Replace('__ALCL_DATA__', $compact).Replace("`r`n", "`n")

if (-not (Test-Path -Path $outputDir)) { New-Item -ItemType Directory -Path $outputDir | Out-Null }
[System.IO.File]::WriteAllText($outputPath, $html, $utf8)
Write-Output ('Wrote {0} ({1:N0} KB).' -f $outputPath, ((Get-Item -Path $outputPath).Length / 1KB))
