#Requires -Version 5.1
# scan-raw.ps1
# Scans raw/ for files not yet recorded in raw-manifest.json.
# Outputs a structured block read by the LLM via the UserPromptSubmit hook.
# Run: powershell -NoProfile -ExecutionPolicy Bypass -File scan-raw.ps1

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$base     = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent   # helpers/ -> .claude/ -> project root
$rawDir   = Join-Path $base "raw"
$manifest = Join-Path $base ".claude\raw-manifest.json"
$utf8     = [System.Text.Encoding]::UTF8

# --- Load manifest (explicit UTF-8 to avoid PS5.1 Windows-1252 mis-decoding) ---
$ingested = @()
if (Test-Path $manifest) {
    try {
        $json    = $utf8.GetString([System.IO.File]::ReadAllBytes($manifest))
        $data    = $json | ConvertFrom-Json
        $ingested = $data.ingested_paths
    } catch {
        Write-Host "[scan-raw] WARNING: could not parse manifest: $_"
    }
}
# Hashtable for O(1) lookup; avoids PS5.1 HashSet[string] constructor overload ambiguity
$ingestedSet = @{}
foreach ($p in $ingested) { $ingestedSet[$p] = $true }

# --- Scan raw/ -----------------------------------------------------------
$exclude = @("assets")   # sub-directories to skip entirely
$pending = @()

$allFiles = Get-ChildItem -Recurse $rawDir -File -ErrorAction SilentlyContinue |
    Where-Object {
        $seg = $_.FullName.Substring($base.Length + 1).Replace("\","/").Split("/")
        -not ($seg | Where-Object { $exclude -contains $_ })
    }

foreach ($f in $allFiles) {
    $rel = $f.FullName.Substring($base.Length + 1).Replace("\","/")
    if (-not $ingestedSet.ContainsKey($rel)) {
        $pending += [PSCustomObject]@{
            path     = $rel
            size_kb  = [math]::Round($f.Length / 1KB, 1)
            modified = $f.LastWriteTime.ToString("yyyy-MM-dd")
        }
    }
}

# --- Update last_scan timestamp (explicit UTF-8, no BOM) -----------------
if (Test-Path $manifest) {
    try {
        $json = $utf8.GetString([System.IO.File]::ReadAllBytes($manifest))
        $obj  = $json | ConvertFrom-Json
        $obj | Add-Member -MemberType NoteProperty -Name last_scan `
            -Value (Get-Date -Format "yyyy-MM-ddTHH:mm:ssZ") -Force
        $updated = $obj | ConvertTo-Json -Depth 5
        [System.IO.File]::WriteAllText($manifest, $updated, (New-Object System.Text.UTF8Encoding $false))
    } catch { <# non-fatal; scan still proceeds #> }
}

# --- Output --------------------------------------------------------------
if ($pending.Count -eq 0) {
    Write-Host "[raw-scan] All raw/ files are ingested. Wiki is up to date."
    exit 0
}

# Group by top-level directory for readability
$grouped = $pending | Group-Object { ($_.path -split "/")[1] }

Write-Host ""
Write-Host "+--------------------------------------------------------------+"
Write-Host ("| RAW INGEST QUEUE -- " + $pending.Count + " file(s) awaiting ingest" + (" " * [math]::Max(0, 40 - $pending.Count.ToString().Length)) + "|")
Write-Host "+--------------------------------------------------------------+"
foreach ($grp in $grouped | Sort-Object Name) {
    $label = "  [DIR] " + $grp.Name + " (" + $grp.Count + " file" + $(if($grp.Count -ne 1){"s"}else{""}) + ")"
    Write-Host ("| " + $label + (" " * [math]::Max(0, 61 - $label.Length)) + "|")
    foreach ($item in $grp.Group) {
        $fname = ($item.path -split "/")[-1]
        $short = if ($fname.Length -gt 52) { $fname.Substring(0,49) + "..." } else { $fname }
        Write-Host ("|     " + $short + (" " * [math]::Max(0, 57 - $short.Length)) + "|")
    }
}
Write-Host "+--------------------------------------------------------------+"
Write-Host "| ACTION: Announce queue. Offer to ingest. Do not auto-ingest |"
Write-Host "+--------------------------------------------------------------+"
Write-Host ""

exit 0
