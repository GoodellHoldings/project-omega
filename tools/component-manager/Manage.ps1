#requires -Version 5.1
# OMG-UTL-001 | Project Omega component manager
# Gregory Goodell (@eurowabbit) - project direction and requirements
# Implementation assistance - OpenAI ChatGPT
# License under review. See LICENSING.md.

# <!-- omega-credits -->
# OMG-UTL-001 | 0.1.0-alpha.1 | Prototype | Under review
# Gregory Goodell (@eurowabbit) - project direction and requirements
# <!-- /omega-credits -->
param([switch]$Validate)
& {
$ErrorActionPreference = 'Stop'
Set-StrictMode -Version 2
$base = (Get-Location).Path
$git = Join-Path $base '.git'
if (!(Test-Path -LiteralPath $git -PathType Container) -or
    !(Select-String -LiteralPath "$git/config" -Pattern 'github\.com[:/]GoodellHoldings/project-omega(?:\.git)?\s*$' -Quiet)) {
    throw 'Run from the root of the GoodellHoldings/project-omega clone.'
}
$utf = New-Object System.Text.UTF8Encoding($false,$true)
$store = "$git/omega-history"
$db = 'docs/components/registry.json'
$index = 'docs/components/README.md'
$mgr = 'tools/component-manager/Manage.ps1'
$groups = 'OPS ENV SEC SYS MED AUD ENG AI VCE ACC HW NET AUT UTL SUP DOC'.Split(' ')
$states = 'Concept Experimental Prototype Stable Retired'.Split(' ')
$ver = '^\d+\.\d+\.\d+(-[a-z0-9.-]+)?$'
function LocalPath($rel) {
    if ($rel -notmatch '^[a-z0-9_-]+(/[a-z0-9_-]+)*\.(md|json|yaml|ps1|py|js)$') { throw "Unsafe path $rel" }
    $p = $base
    foreach ($part in $rel.Split('/')) {
        $p = Join-Path $p $part
        if ((Test-Path -LiteralPath $p) -and (Get-Item -Force -LiteralPath $p | Where-Object { $_.LinkType -in @('SymbolicLink','Junction') })) {
            throw "Linked path detected at $p. Check OneDrive or junction settings."
        }
    }
    return $p
}
function Snapshot($rel) {
    $p = LocalPath $rel
    if (![IO.File]::Exists($p)) { return '-' }
    return [Convert]::ToBase64String([IO.File]::ReadAllBytes($p))
}
function ReadDoc($rel) {
    if (!$original.ContainsKey($rel)) { $original[$rel] = Snapshot $rel }
    if ($original[$rel] -eq '-') { throw "Missing $rel" }
    return $utf.GetString([Convert]::FromBase64String($original[$rel])).TrimStart([char]65279).Replace("`r`n","`n")
}
function Plan($rel,$text,[switch]$New) {
    if (!$original.ContainsKey($rel)) { $original[$rel] = Snapshot $rel }
    if ($New -and $original[$rel] -ne '-') { throw "Already exists: $rel" }
    $text = $text.Replace("`r`n","`n").TrimEnd() + "`n"
    if ($original[$rel] -ne '-') {
        $current=ReadDoc $rel
        if ($current.TrimEnd() -ceq $text.TrimEnd()) { return }
        $raw=$utf.GetString([Convert]::FromBase64String($original[$rel]))
        if ($raw.Contains("`r`n")) { $text=$text.Replace("`n","`r`n") }
        if ($raw.StartsWith([string][char]65279,[StringComparison]::Ordinal)) { $text=([string][char]65279)+$text }
    }
    $changes[$rel] = [Convert]::ToBase64String($utf.GetBytes($text))
}
function WriteSnapshot($rel,$data) {
    $p = LocalPath $rel
    if ($data -eq '-') { [IO.File]::Delete($p); return }
    $null = [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($p))
    $temp = "$p.$([guid]::NewGuid()).tmp"
    try {
        [IO.File]::WriteAllBytes($temp,[Convert]::FromBase64String($data))
        if ([IO.File]::Exists($p)) { [IO.File]::Replace($temp,$p,"$temp.bak") }
        else { [IO.File]::Move($temp,$p) }
    } finally {
        foreach ($f in @($temp,"$temp.bak")) { if ([IO.File]::Exists($f)) { [IO.File]::Delete($f) } }
    }
}
function CommitPlan($summary) {
    if (!$changes.Count) { Write-Host 'No changes needed.'; return }
    $rows = @(foreach ($file in $changes.Keys) {
        $action = 'Update'
        if ($original[$file] -eq '-') { $action = 'Create' }
        if ($changes[$file] -eq '-') { $action = 'Remove' }
        Write-Host "$action  $file"
        [pscustomobject]@{file=$file;before=$original[$file];after=$changes[$file]}
    })
    Write-Host "Suggested commit: $summary" -ForegroundColor Cyan
    if ((Read-Host 'Type APPLY to write these files, or Enter to cancel') -cne 'APPLY') { return }
    foreach ($file in $original.Keys) {
        if ((Snapshot $file) -cne $original[$file]) { throw "Changed during preview: $file" }
    }
    $null = [IO.Directory]::CreateDirectory($store)
    $backup = "$store/$(Get-Date -Format yyyyMMddHHmmssfffffff).json"
    [IO.File]::WriteAllText($backup,(ConvertTo-Json -InputObject $rows -Depth 6),$utf)
    $done = @()
    try {
        foreach ($r in $rows) {
            WriteSnapshot $r.file $r.after
            $done += $r
            if ((Snapshot $r.file) -cne $r.after) { throw "Verification failed for $($r.file)" }
        }
        [IO.File]::Move($backup,"$backup.done")
    } catch {
        foreach ($r in $done) { WriteSnapshot $r.file $r.before }
        throw
    }
    Write-Host "Verified $($rows.Count) files. Local backup in .git/omega-history. Review in GitHub Desktop." -ForegroundColor Green
}
function RestoreLast {
    $f = Get-ChildItem -LiteralPath $store -Filter '*.json.done' | Sort-Object Name -Descending | Select-Object -First 1
    if (!$f) { throw 'No completed backup.' }
    foreach ($r in (ConvertFrom-Json -InputObject ([IO.File]::ReadAllText($f.FullName)))) {
        if ((Snapshot $r.file) -cne $r.after) { throw "Restore blocked by later edits to $($r.file)" }
        $original[$r.file]=$r.after
        $changes[$r.file]=$r.before
    }
    CommitPlan "Undo latest manager operation $($f.Name)"
}
function Ask($prompt,$pattern='^[\p{L}\p{N} @.,()+&/_-]{1,120}$') {
    $v = (Read-Host $prompt).Trim()
    if ($v -notmatch $pattern) { throw "Invalid entry for $prompt" }
    return $v
}
function Entry($id,$name,$source,$author) {
    return [pscustomobject]@{id=$id;name=$name;version='0.1.0-alpha.1';status='Prototype';license='Under review';source=$source;dependencies=@();credits=@($author)}
}
function CheckRecords($records) {
    $seen=@{}
    foreach ($c in $records) {
        if ($c.id -cnotmatch '^OMG-([A-Z]+)-[0-9]{3}$' -or $groups -notcontains $c.id.Split('-')[1] -or $seen.ContainsKey($c.id)) { throw "Invalid or duplicate ID $($c.id)" }
        if ($c.version -notmatch $ver -or $states -cnotcontains $c.status -or !$c.name -or !$c.license -or !$c.credits.Count) { throw "Missing or invalid metadata for $($c.id)" }
        if ($seen.ContainsKey($c.source) -or $c.source -notmatch '^(dashboards|tools|scripts|automations|integrations|packages|hardware|blueprints|themes)/') { throw "Invalid or duplicate source $($c.source)" }
        $null=LocalPath $c.source
        $seen[$c.id]=$true
        $seen[$c.source]=$true
    }
    $resolved=@()
    while ($resolved.Count -lt $records.Count) {
        $n=$resolved.Count
        foreach ($c in $records) {
            if ($resolved -contains $c.id) { continue }
            $waiting=@($c.dependencies | Where-Object { $resolved -notcontains $_ })
            if (!$waiting.Count) { $resolved += $c.id }
        }
        if ($n -eq $resolved.Count) { throw 'Unknown or circular dependency.' }
    }
}
function Block($body,$tag,$content,$prefix='') {
    $start="$prefix<!-- omega-$tag -->"
    $end="$prefix<!-- /omega-$tag -->"
    $block="$start`n$content`n$end"
    $i=$body.IndexOf($start)
    $j=$body.IndexOf($end)
    if ($i -lt 0 -and $j -lt 0) { return $body.TrimEnd()+"`n`n"+$block+"`n" }
    if ($i -lt 0 -or $j -lt $i -or $body.LastIndexOf($start) -ne $i -or $body.LastIndexOf($end) -ne $j) { throw "Damaged block $tag" }
    return $body.Substring(0,$i)+$block+$body.Substring($j+$end.Length)
}
function RegisterFiles($records,$newId,$summary) {
    CheckRecords $records
    $table=@('### Registered components','','| ID | Component | Version | Status | License | Resources |','|---|---|---|---|---|---|')
    $people=@('## Component credits by ID','')
    foreach ($c in $records) {
        $id=$c.id
        $doc="docs/components/$id.md"
        $src=$c.source
        $dep=$c.dependencies -join ', '
        if (!$dep) { $dep='None registered' }
        $table+="| [$id]($id.md) | $($c.name) | $($c.version) | $($c.status) | $($c.license) | [Source](../../$src) / [Credits](../../CONTRIBUTORS.md) |"
        $people+="### [$id](docs/components/$id.md) - $($c.name)"
        $people+=''
        $meta=@('## Registry details','',"$($c.version) / $($c.status) / $($c.license)",'',"Component dependencies - $dep",'',"[Source](../../$src) / [Licensing](../../LICENSING.md)",'','### Contributor record','')
        $prefix='# '
        if ($src.EndsWith('.js')) { $prefix='// ' }
        $head=@("$prefix$id | $($c.version) | $($c.status) | $($c.license)")
        foreach ($credit in $c.credits) {
            $people+="- $credit"
            $meta+="- $credit"
            $head+="$prefix$credit"
        }
        $people+=''
        $fresh=$id -eq $newId
        if ($fresh) {
            $body="# $id - $($c.name)`n`n## Purpose`n`n$purpose`n`n## Installation and testing`n`nPending validation. Document requirements, configuration, accessibility, privacy, failure behavior and test results before deployment."
            $sourceText="$prefix$($c.name) | $doc`n"
            if ($src -eq $mgr) { $sourceText=ReadDoc $src }
        } else {
            $body=ReadDoc $doc
            $sourceText=ReadDoc $src
        }
        if ($src -eq 'dashboards/opsmain/opsmain.yaml' -and $sourceText.StartsWith('# Project Omega | OMG-OPS-001 | OPSMAIN | 0.1.0-alpha.1')) {
            $sourceText=$sourceText.Replace('# Project Omega | OMG-OPS-001 | OPSMAIN | 0.1.0-alpha.1','# Project Omega | OMG-OPS-001 | OPSMAIN | original prototype 0.1.0-alpha.1')
        }
        if ($src -eq $mgr) {
            # Utility attribution lives in the initial comment header.
            $boundary=$sourceText.IndexOf("`nparam(")
            if ($boundary -lt 0) { throw 'Manager source header missing.' }
            $header=Block $sourceText.Substring(0,$boundary) 'credits' ($head -join "`n") $prefix
            $sourceText=$header.TrimEnd()+$sourceText.Substring($boundary)
        } elseif ($sourceText.Contains("$prefix<!-- omega-credits -->")) {
            $sourceText=Block $sourceText 'credits' ($head -join "`n") $prefix
        } else {
            $sourceText=(Block '' 'credits' ($head -join "`n") $prefix).TrimStart()+$sourceText
        }
        Plan $src $sourceText -New:($fresh -and $src -ne $mgr)
        Plan $doc (Block $body 'metadata' ($meta -join "`n")) -New:$fresh
    }
    $idx=ReadDoc $index
    if (!$idx.Contains('<!-- omega-registry -->')) {
        $first=$idx.IndexOf('### Registered components')
        $last=$idx.IndexOf('### Component classification')
        if ($first -lt 0 -or $last -le $first) { throw 'Step 15 registry headings missing.' }
        $old=$idx.Substring($first,$last-$first)
        $expected=@'
### Registered components

| Component ID | Component | Version | Status | Licensing |
|---|---|---|---|---|
| [OMG-OPS-001](OMG-OPS-001.md) | Primary Operations Console | 0.1.0-alpha.1 | Prototype | Under review |

### Component resources

| Component ID | Source | Documentation | Credits |
|---|---|---|---|
| OMG-OPS-001 | [YAML](../../dashboards/opsmain/opsmain.yaml) | [Technical reference](OMG-OPS-001.md) | [Contributors](../../CONTRIBUTORS.md) |
'@
        if ($old.Trim() -cne $expected.Replace("`r`n","`n").Trim()) { throw 'Registry differs from Step 15. No write attempted.' }
        if ($old -match 'OMG-(?!OPS-001)[A-Z]+-\d+' -or !$old.Contains('OMG-OPS-001')) { throw 'Review pre-existing component rows first.' }
        $idx=$idx.Substring(0,$first)+"<!-- omega-registry -->`n<!-- /omega-registry -->`n`n"+$idx.Substring($last)
    }
    Plan $index (Block $idx 'registry' ($table -join "`n"))
    Plan 'CONTRIBUTORS.md' (Block (ReadDoc 'CONTRIBUTORS.md') 'contributors' ($people -join "`n").TrimEnd())
    if ($summary) { Plan $db (ConvertTo-Json -InputObject ([ordered]@{schema=1;components=$records}) -Depth 8) }
    $log=ReadDoc 'CHANGELOG.md'
    if ($summary) { Plan 'CHANGELOG.md' ($log.TrimEnd()+"`n`n- $(Get-Date -Format yyyy-MM-dd) - $summary") }
}
function RunMenu {
    $original=@{}
    $changes=[ordered]@{}
    $newId=''
    $summary=''
    $purpose=''
    $null=ReadDoc 'LICENSING.md'
    if ($Validate) { $op='9' }
    else {
        Write-Host "`nPROJECT OMEGA | OMG-UTL-001 | 0.1.0-alpha.1" -ForegroundColor Cyan
        Write-Host 'I Initialize    1 Register    2 Edit name/dependencies    3 Credit'
        Write-Host '4 Version       5 Status      6 License record            7 Retire'
        Write-Host '8 List          9 Validate    R Undo latest write         0 Exit'
        $op=(Read-Host 'Option').Trim().ToUpperInvariant()
    }
    if ($op -eq '0') { return 'exit' }
    if ($op -eq 'R') { RestoreLast; return }
    if ($op -eq 'I') {
        $null=ReadDoc 'dashboards/opsmain/entities.md'
        $null=ReadDoc 'tools/component-manager/README.md'
        $null=ReadDoc 'docs/components/OMG-OPS-001.md'
        if ((Snapshot $db) -ne '-') { throw 'Already initialized. Choose 9.' }
        $records=@(
            Entry 'OMG-OPS-001' 'Primary Operations Console' 'dashboards/opsmain/opsmain.yaml' 'Gregory Goodell (@eurowabbit) - original design and development'
            Entry 'OMG-UTL-001' 'Component Registration Utility' $mgr 'Gregory Goodell (@eurowabbit) - project direction and requirements'
        )
        $newId='OMG-UTL-001'
        $purpose='Manage component records, attribution and documentation from the repository root. See the [operator guide](../../tools/component-manager/README.md).'
        $summary='Initialize the component registry with OMG-OPS-001 and OMG-UTL-001'
    } else {
        $data=ConvertFrom-Json -InputObject (ReadDoc $db)
        if ($data.schema -ne 1) { throw 'Unsupported registry schema.' }
        $records=@($data.components)
        CheckRecords $records
        if ($op -eq '8') {
            $records | Format-Table id,name,version,status,license | Out-Host
            return
        }
        if ($op -ne '9') {
            RegisterFiles $records '' ''
            if ($changes.Count) { throw "Existing records differ. Review $($changes.Keys -join ', ') before editing." }
        }
        if ($op -eq '1') {
            Write-Host ($groups -join ' ')
            $group=(Ask 'Category' '^[a-z]{2,3}$').ToUpperInvariant()
            if ($groups -notcontains $group) { throw 'Unknown category.' }
            $number=1
            foreach ($item in $records) {
                if ($item.id -like "OMG-$group-*") { $number=[Math]::Max($number,1+[int]$item.id.Split('-')[2]) }
            }
            if ($number -gt 999) { throw 'Category full.' }
            $newId='OMG-{0}-{1:000}' -f $group,$number
            $name=Ask 'Component name'
            $purpose=Ask 'Purpose'
            $folder=Ask 'Parent (scripts, automations, dashboards, integrations, packages, hardware, blueprints, themes, tools)' '^(scripts|automations|dashboards|integrations|packages|hardware|blueprints|themes|tools)$'
            $ext=Ask 'Source extension (yaml, py, js, ps1)' '^(yaml|py|js|ps1)$'
            $author=Ask 'Original developer (preferred credit or Anonymous)'
            $slug=$newId.ToLowerInvariant()
            $c=Entry $newId $name "$($folder.ToLowerInvariant())/$slug/$slug.$($ext.ToLowerInvariant())" "$author - original development"
            $c.status='Concept'
            $records+= $c
            $summary="Register $newId - $name"
        } elseif ($op -ne '9') {
            if ($op -notmatch '^[2-7]$') { throw 'Choose a listed option.' }
            $id=(Ask 'Component ID').ToUpperInvariant()
            $match=@($records | Where-Object { $_.id -eq $id })
            if ($match.Count -ne 1) { throw 'Unknown ID.' }
            $c=$match[0]
            if ($c.status -eq 'Retired' -and $op -ne '3') { throw 'Retired IDs are reserved.' }
            switch ($op) {
                '2' { $c.name=Ask "Name (currently $($c.name))"; $summary="Update $id - $($c.name)" }
                '3' {
                    $who=Ask 'Preferred name or Anonymous'
                    $role=Ask 'Contribution'
                    $credit="$who - $role ($($c.version))"
                    if ($c.credits -contains $credit) { throw 'Credit already recorded.' }
                    $c.credits=@($c.credits)+$credit
                    $summary="Credit $id - $credit"
                }
                '4' { $c.version=Ask 'Version, e.g. 0.1.0-alpha.2' $ver; $summary="Record $id version $($c.version)" }
                '5' {
                    $state=Ask 'Concept, Experimental, Prototype or Stable'
                    $c.status=$states | Where-Object { $_ -eq $state }
                    if (!$c.status -or $state -eq 'Retired') { throw 'Use a listed status.' }
                    $summary="Set $id status to $($c.status)"
                }
                '6' { $c.license=Ask 'License label only (does not grant rights)'; $summary="Record $id license label - $($c.license)" }
                '7' {
                    foreach ($other in $records) {
                        if ($other.status -ne 'Retired' -and $other.dependencies -contains $id) { throw "In use by $($other.id)" }
                    }
                    $c.status='Retired'
                    $summary="Retire $id and retain its ID"
                }
            }
        }
        if ($op -in @('1','2')) {
            $raw=(Read-Host 'Dependency IDs separated by commas, none to clear, Enter to keep').Trim()
            if ($raw -eq 'none') { $c.dependencies=@() }
            elseif ($raw) { $c.dependencies=@($raw.ToUpperInvariant() -split '\s*,\s*' | Select-Object -Unique) }
            foreach ($d in $c.dependencies) {
                if (!($records | Where-Object { $_.id -eq $d -and $_.status -ne 'Retired' })) { throw "Unknown or retired dependency $d" }
            }
            $summary+=" (dependencies: $($c.dependencies -join ', '))"
        }
    }
    RegisterFiles $records $newId $summary
    if ($op -eq '9') {
        if ($changes.Count) { throw "Registry discrepancies: $($changes.Keys -join ', ')" }
        Write-Host "PASS - $($records.Count) components. IDs, dependency graph and generated records agree." -ForegroundColor Green
        return
    }
    $records | Format-Table id,name,version,status,license | Out-Host
    CommitPlan $summary
}
if ($Validate) { RunMenu; return }
while ($true) {
    try { if ((RunMenu) -eq 'exit') { break } }
    catch { Write-Host $_.Exception.Message -ForegroundColor Yellow }
}
}
