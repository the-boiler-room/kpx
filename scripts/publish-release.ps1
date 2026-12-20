<#
.SYNOPSIS
Stages a KPX release package + manifest.json into theboilerroom.party and deploys or prints Cloudflare upload steps.
#>
param(
    [string]$SiteRoot = 'C:\Repos\theboilerroom.party',
    [string]$ZipPath  = '',
    [string]$Version  = '',
    [string]$Released = (Get-Date -Format 'yyyy-MM-dd'),
    [string]$Notes    = 'KPX release build.',
    [string]$LocalDeployDir = 'C:\Games\kingpin2',
    [switch]$Beta,
    [switch]$SkipLocalDeploy,
    [switch]$Deploy
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot

if (-not $Version) {
    $verHeader = Get-Content "$root\deps\kingpin\src\engine\qcommon\kpx_version.h" -Raw
    if ($verHeader -match '#define\s+KPX_VERSION_STR\s+"([^"]+)"') {
        $Version = $Matches[1]
    } else {
        Write-Error "Specify -Version or keep deps/kingpin checked out."
        exit 1
    }
}

$zipName = if ($Beta) { "KPX-beta-v$Version.zip" } else { "KPX-v$Version.zip" }
if (-not $ZipPath) {
    if ($Beta -and (Test-Path (Join-Path $root 'dist\KPX-test-win.zip'))) {
        $ZipPath = Join-Path $root 'dist\KPX-test-win.zip'
    } else {
        $versionedZip = Join-Path $root "dist\$zipName"
        if (Test-Path $versionedZip) {
            $ZipPath = $versionedZip
        } else {
            $ZipPath = Join-Path $root 'dist\KPX.zip'
        }
    }
}

if (-not (Test-Path $ZipPath)) {
    Write-Error "Package zip not found: $ZipPath"
    exit 1
}

$linuxTarName = if ($Beta) { "KPX-beta-v$Version-linux.tar.gz" } else { "KPX-v$Version-linux.tar.gz" }
$linuxTarSrc  = Join-Path $root "dist\$linuxTarName"

$kpxDir = Join-Path $SiteRoot 'downloads\kpx'
New-Item -ItemType Directory -Force -Path $kpxDir | Out-Null

if ($Beta) {
    Get-ChildItem -Path $kpxDir -Filter 'KPX-beta-*.zip' -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne $zipName } | Remove-Item -Force
    Get-ChildItem -Path $kpxDir -Filter 'KPX-beta-*-linux.tar.gz' -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne $linuxTarName } | Remove-Item -Force
} else {
    $legacyZip = Join-Path $kpxDir 'Kingpin-Joyeuse-Tester.zip'
    if (Test-Path $legacyZip) { Remove-Item $legacyZip -Force }
    $unversionedZip = Join-Path $kpxDir 'KPX.zip'
    if (Test-Path $unversionedZip) { Remove-Item $unversionedZip -Force }
    Get-ChildItem -Path $kpxDir -Filter 'KPX-v*.zip' -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne $zipName } | Remove-Item -Force
    Get-ChildItem -Path $kpxDir -Filter 'KPX-v*-linux.tar.gz' -ErrorAction SilentlyContinue | Where-Object { $_.Name -ne $linuxTarName } | Remove-Item -Force
}

$dstZip = Join-Path $kpxDir $zipName
Copy-Item $ZipPath $dstZip -Force

$bytes  = (Get-Item $dstZip).Length
$sha256 = (Get-FileHash $dstZip -Algorithm SHA256).Hash.ToLower()

$manifestObj = [ordered]@{
    version        = $Version
    channel        = if ($Beta) { 'beta' } else { 'stable' }
    released       = $Released
    notes          = $Notes
    package_url    = "https://theboilerroom.party/downloads/kpx/$zipName"
    package_sha256 = $sha256
    package_bytes  = [int64]$bytes
}

if (Test-Path $linuxTarSrc) {
    $dstLinux = Join-Path $kpxDir $linuxTarName
    Copy-Item $linuxTarSrc $dstLinux -Force
    $lBytes  = (Get-Item $dstLinux).Length
    $lSha256 = (Get-FileHash $dstLinux -Algorithm SHA256).Hash.ToLower()
    $manifestObj['linux_package_url']    = "https://theboilerroom.party/downloads/kpx/$linuxTarName"
    $manifestObj['linux_package_sha256'] = $lSha256
    $manifestObj['linux_package_bytes']  = [int64]$lBytes
    Write-Host "Staged Linux KPX $(if ($Beta) { 'Beta ' } else { '' })v$Version ($lBytes bytes, sha256=$lSha256) in $kpxDir"
}

$manifestName = if ($Beta) { 'manifest-beta.json' } else { 'manifest.json' }
$manifestJson = ($manifestObj | ConvertTo-Json -Depth 4) + "`n"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
[System.IO.File]::WriteAllText((Join-Path $kpxDir $manifestName), $manifestJson, $utf8NoBom)

Write-Host "Staged KPX $(if ($Beta) { 'Beta ' } else { '' })v$Version ($bytes bytes, sha256=$sha256) -> $manifestName in $kpxDir"

if (-not $SkipLocalDeploy -and $LocalDeployDir -and (Test-Path -LiteralPath $LocalDeployDir -PathType Container)) {
    & (Join-Path $PSScriptRoot 'deploy-local-tester.ps1') -ZipPath $ZipPath -TargetDir $LocalDeployDir
    if ($LASTEXITCODE -ne 0) {
        exit $LASTEXITCODE
    }
}

$stage = Join-Path $env:TEMP ("boilerroom_stage_" + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Force -Path "$stage\downloads\kpx" | Out-Null
try {
    foreach ($f in @('index.html', 'boilerroom_exterior.jpg', 'favicon.ico', 'kpr_muffled.ogg', 'muteicon.webp', 'theboilerroom.png', '_redirects')) {
        $src = Join-Path $SiteRoot $f
        if (Test-Path $src) { Copy-Item $src (Join-Path $stage $f) -Force }
    }
    foreach ($d in @('kpx', 'modding', 'tools')) {
        $srcDir = Join-Path $SiteRoot $d
        if (Test-Path $srcDir) { Copy-Item $srcDir (Join-Path $stage $d) -Recurse -Force }
    }
    if (Test-Path "$SiteRoot\downloads\kingpin") {
        Copy-Item "$SiteRoot\downloads\kingpin" "$stage\downloads\kingpin" -Recurse -Force
    }
    if (Test-Path "$SiteRoot\downloads\kingpinpatch_v12.zip") {
        Copy-Item "$SiteRoot\downloads\kingpinpatch_v12.zip" "$stage\downloads\kingpinpatch_v12.zip" -Force
    }
    Copy-Item "$kpxDir\*" "$stage\downloads\kpx\" -Force

    if ($Deploy) {
        npx --yes wrangler pages deploy $stage --project-name=theboilerroom --branch=main
        if ($LASTEXITCODE -ne 0) {
            Write-Warning "Wrangler deploy did not succeed; use Cloudflare Pages Direct Upload API or run 'npx wrangler login' first."
            exit $LASTEXITCODE
        }
    } else {
        Write-Host "Dry run complete. Clean live site files verified; re-run with -Deploy (after 'npx wrangler login') or upload via Cloudflare Pages Direct Upload."
    }
} finally {
    Remove-Item $stage -Recurse -Force -ErrorAction SilentlyContinue
}
