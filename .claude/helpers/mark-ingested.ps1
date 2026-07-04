#Requires -Version 5.1
# mark-ingested.ps1  <relative-path>
# Adds a raw/ path (file or all files under a directory) to raw-manifest.json.
# Called by the LLM after completing an ingest operation.
# Usage: powershell -NoProfile -ExecutionPolicy Bypass -File mark-ingested.ps1 "raw/Delinea-Secret-Server"

param([Parameter(Mandatory)][string]$Target)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

$base     = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent   # helpers/ -> .claude/ -> project root
$manifest = Join-Path $base ".claude\raw-manifest.json"
$utf8NoBOM= New-Object System.Text.UTF8Encoding $false
$absTarget= Join-Path $base ($Target.Replace("/","\"))

if (-not (Test-Path $manifest)) {
    Write-Host "[mark-ingested] ERROR: manifest not found at $manifest"
    exit 1
}

$json = [System.Text.Encoding]::UTF8.GetString([System.IO.File]::ReadAllBytes($manifest))
$data = $json | ConvertFrom-Json

$existing = @{}
foreach ($p in $data.ingested_paths) { $existing[$p] = $true }
$added = 0

if (Test-Path $absTarget -PathType Container) {
    Get-ChildItem -Recurse $absTarget -File | ForEach-Object {
        $rel = $_.FullName.Substring($base.Length + 1).Replace("\","/")
        if (-not $existing.ContainsKey($rel)) { $existing[$rel] = $true; $added++ }
    }
} elseif (Test-Path $absTarget -PathType Leaf) {
    $rel = $absTarget.Substring($base.Length + 1).Replace("\","/")
    if (-not $existing.ContainsKey($rel)) { $existing[$rel] = $true; $added++ }
} else {
    Write-Host "[mark-ingested] ERROR: target not found: $absTarget"
    exit 1
}

$data | Add-Member -MemberType NoteProperty -Name ingested_paths -Value @($existing.Keys) -Force
$data | Add-Member -MemberType NoteProperty -Name last_scan      -Value (Get-Date -Format "yyyy-MM-ddTHH:mm:ssZ") -Force
[System.IO.File]::WriteAllText($manifest, ($data | ConvertTo-Json -Depth 5), $utf8NoBOM)

Write-Host "[mark-ingested] +$added path(s) added for: $Target (total: $($existing.Count))"
exit 0
