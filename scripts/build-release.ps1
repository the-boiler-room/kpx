<#
.SYNOPSIS
Builds KPX client, renderer, launcher, and validation suite, runs offline tests, and packages Kingpin-Joyeuse-Tester.zip.
#>
param(
    [string]$KingpinDir = (Join-Path (Split-Path -Parent $PSScriptRoot) 'deps\kingpin'),
    [string]$OutDir = (Join-Path (Split-Path -Parent $PSScriptRoot) 'dist')
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path "$KingpinDir\build-opt.cmd")) {
    Write-Error "build-opt.cmd not found in $KingpinDir"
    exit 1
}

$verHeader = Get-Content "$KingpinDir\src\engine\qcommon\kpx_version.h" -Raw
if ($verHeader -match '#define\s+KPX_VERSION_STR\s+"([^"]+)"') {
    $version = $Matches[1]
} else {
    Write-Error "Could not parse KPX_VERSION_STR from kpx_version.h"
    exit 1
}
Write-Host "Building KPX v$version from $KingpinDir..."

cmd /c "`"$KingpinDir\build-opt.cmd`" ref_gl engine launcher ragdollmptest feattest retailsavetest timescaletest logtest kpxvertest updatertest"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$tests = @(
    "$KingpinDir\build-opt\validate\ragdoll_mp_test.exe",
    "$KingpinDir\build-opt\validate\feat_test.exe",
    "$KingpinDir\build-opt\validate\retailsave_test.exe",
    "$KingpinDir\build-opt\validate\timescale_test.exe",
    "$KingpinDir\build-opt\validate\kplog_test.exe",
    "$KingpinDir\build-opt\validate\kpxver_test.exe",
    "$KingpinDir\build-opt\validate\updater_test.exe"
)
foreach ($t in $tests) {
    Write-Host "Running $(Split-Path -Leaf $t)..."
    & $t
    if ($LASTEXITCODE -ne 0) {
        Write-Error "Test failed: $t"
        exit $LASTEXITCODE
    }
}

$stageDir = Join-Path $OutDir 'Kingpin-Joyeuse-Tester'
$zipPath  = Join-Path $OutDir 'Kingpin-Joyeuse-Tester.zip'
New-Item -ItemType Directory -Force -Path $stageDir | Out-Null

Copy-Item "$KingpinDir\build-opt\engine\kingpin.exe"     "$stageDir\kingpin_joyeuse.exe" -Force
Copy-Item "$KingpinDir\build-opt\ref_gl\ref_gl.dll"       "$stageDir\ref_joyeuse.dll" -Force
Copy-Item "$KingpinDir\build-opt\launcher\kp_launcher.exe" "$stageDir\joyeuse_launcher.exe" -Force

$gamex86 = "$KingpinDir\build-opt\game-ragdoll\gamex86_joyeuse.dll"
if (-not (Test-Path $gamex86)) { $gamex86 = "$KingpinDir\build\dist\Kingpin-Joyeuse-Tester\gamex86_joyeuse.dll" }
if (Test-Path $gamex86) {
    Copy-Item $gamex86 "$stageDir\gamex86_joyeuse.dll" -Force
}

$readme = "$KingpinDir\build\dist\Kingpin-Joyeuse-Tester\README-JOYEUSE.txt"
if (Test-Path $readme) {
    Copy-Item $readme "$stageDir\README-JOYEUSE.txt" -Force
}

if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
Compress-Archive -Path "$stageDir\*" -DestinationPath $zipPath -CompressionLevel Optimal -Force

$zipBytes = (Get-Item $zipPath).Length
$zipSha256 = (Get-FileHash $zipPath -Algorithm SHA256).Hash.ToLower()
Write-Host ("PACKAGE_READY version={0} bytes={1} sha256={2} path={3}" -f $version, $zipBytes, $zipSha256, $zipPath)
