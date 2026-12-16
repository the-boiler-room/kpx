<#
.SYNOPSIS
Installs/updates KPX tester files in a local Kingpin install from a tester zip without touching stock binaries or config files.
#>
param(
    [string]$ZipPath = '',
    [string]$TargetDir = 'C:\Games\kingpin2'
)

$ErrorActionPreference = 'Stop'

if (-not $ZipPath) {
    $root = Split-Path -Parent $PSScriptRoot
    $verHeaderPath = Join-Path $root 'deps\kingpin\src\engine\qcommon\kpx_version.h'
    if (Test-Path -LiteralPath $verHeaderPath) {
        $verHeader = Get-Content -LiteralPath $verHeaderPath -Raw
        if ($verHeader -match '#define\s+KPX_VERSION_STR\s+"([^"]+)"') {
            $candidate = Join-Path $root ("dist\KPX-v{0}.zip" -f $Matches[1])
            if (Test-Path -LiteralPath $candidate -PathType Leaf) {
                $ZipPath = $candidate
            }
        }
    }
    if (-not $ZipPath) {
        $latest = Get-ChildItem -Path (Join-Path $root 'dist') -Filter 'KPX-v*.zip' -ErrorAction SilentlyContinue |
            Sort-Object LastWriteTime -Descending | Select-Object -First 1
        if ($latest) {
            $ZipPath = $latest.FullName
        } else {
            $ZipPath = Join-Path $root 'dist\KPX.zip'
        }
    }
}

if (-not (Test-Path -LiteralPath $ZipPath -PathType Leaf)) {
    Write-Error "Tester zip not found: $ZipPath"
    exit 1
}
if (-not (Test-Path -LiteralPath $TargetDir -PathType Container)) {
    Write-Error "Target directory not found: $TargetDir"
    exit 1
}

Add-Type -AssemblyName System.IO.Compression.FileSystem

$allowedFiles = @(
    'kingpin_kpx.exe',
    'ref_kpx.dll',
    'ragdoll.dll',
    'kpx_launcher.exe',
    'gamex86_kpx.dll',
    'kpx_crash_hypov8.pak',
    'kpx_crash_arms.pak',
    'kpx_crash_stock_arms.pak',
    'kpx_crash_gman.pak',
    'README-KPX.txt'
)

$sha = [System.Security.Cryptography.SHA256]::Create()
$updated = New-Object System.Collections.Generic.List[object]
$skipped = New-Object System.Collections.Generic.List[string]

$zip = [System.IO.Compression.ZipFile]::OpenRead((Resolve-Path -LiteralPath $ZipPath).Path)
try {
    foreach ($entry in $zip.Entries) {
        if ($entry.FullName.EndsWith('/') -or $entry.FullName.EndsWith('\') -or [string]::IsNullOrEmpty($entry.Name)) {
            continue
        }

        $rel = ($entry.FullName -replace '/', '\').TrimStart('\')
        if ([System.IO.Path]::IsPathRooted($rel) -or (($rel -split '\\') -contains '..')) {
            throw "Unsafe zip entry path: $($entry.FullName)"
        }

        $dst = Join-Path $TargetDir $rel
        if (-not ($allowedFiles -icontains $rel)) {
            $skipped.Add($rel)
            continue
        }

        $ms = New-Object System.IO.MemoryStream
        $stream = $entry.Open()
        try {
            $stream.CopyTo($ms)
        } finally {
            $stream.Dispose()
        }
        $bytes = $ms.ToArray()
        $ms.Dispose()

        $expectedHash = ([System.BitConverter]::ToString($sha.ComputeHash($bytes))).Replace('-', '').ToLowerInvariant()

        if ($entry.Name -ieq 'kpx_launcher.exe') {
            $runningLauncher = Get-Process -Name 'kpx_launcher' -ErrorAction SilentlyContinue | Where-Object {
                $_.Path -and ($_.Path -ieq $dst)
            }
            if ($runningLauncher) {
                Write-Warning "Skipping '$rel' while kpx_launcher.exe is running from $TargetDir (close it or let its built-in updater self-update cleanly)."
                $skipped.Add("$rel (running)")
                continue
            }
        }

        try {
            [System.IO.File]::WriteAllBytes($dst, $bytes)
        } catch {
            if ($entry.Name -ieq 'kpx_launcher.exe') {
                Write-Warning "Skipping '$rel' because it is locked by a running launcher process."
                $skipped.Add("$rel (locked)")
                continue
            } else {
                throw "Failed updating '$dst' (close running game/processes and retry): $($_.Exception.Message)"
            }
        }

        $actualHash = (Get-FileHash -LiteralPath $dst -Algorithm SHA256).Hash.ToLowerInvariant()
        if ($actualHash -ne $expectedHash) {
            throw "SHA-256 verification failed for '$dst': expected $expectedHash, got $actualHash"
        }

        $updated.Add([pscustomobject]@{
            File   = $rel
            Bytes  = $bytes.Length
            Sha256 = $actualHash
        })
    }
} finally {
    $zip.Dispose()
    $sha.Dispose()
}

Write-Host "Updated $($updated.Count) existing tester file(s) in $TargetDir from ${ZipPath}:"
foreach ($item in $updated) {
    Write-Host ("  {0,-22} {1,9} bytes  sha256={2}" -f $item.File, $item.Bytes, $item.Sha256)
}
if ($skipped.Count -gt 0) {
    Write-Host ("Skipped {0} zip entry(s) not previously present: {1}" -f $skipped.Count, ($skipped -join ', '))
}
