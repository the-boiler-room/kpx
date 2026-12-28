<#
.SYNOPSIS
Builds KPX client, renderer, launcher, and validation suite, runs offline tests, and packages KPX-v<version>.zip.
#>
param(
    [string]$KingpinDir = (Join-Path (Split-Path -Parent $PSScriptRoot) 'deps\kingpin'),
    [string]$RagdollDir = (Join-Path (Split-Path -Parent $PSScriptRoot) 'deps\ragdoll'),
    [string]$SdkDir = '',
    [string]$OutDir = (Join-Path (Split-Path -Parent $PSScriptRoot) 'dist')
)

$ErrorActionPreference = 'Stop'

if (-not (Test-Path "$KingpinDir\build-opt.cmd")) {
    Write-Error "build-opt.cmd not found in $KingpinDir"
    exit 1
}
if (-not (Test-Path "$RagdollDir\build.cmd")) {
    Write-Error "build.cmd not found in $RagdollDir"
    exit 1
}

if ([string]::IsNullOrWhiteSpace($SdkDir) -and -not (Test-Path "$KingpinDir\build-opt\game\sdk\game.def")) {
    if ($env:KP_SDK_DIR -and (Test-Path "$env:KP_SDK_DIR\game.def")) {
        $SdkDir = $env:KP_SDK_DIR
    } elseif (Test-Path 'C:\Repos\kingpin_decomp-stevecarratt\build-opt\game\sdk\game.def') {
        $SdkDir = 'C:\Repos\kingpin_decomp-stevecarratt\build-opt\game\sdk'
    }
}
$sdkArg = if (-not [string]::IsNullOrWhiteSpace($SdkDir)) { " `"SDKDIR=$SdkDir`"" } else { '' }
$navLibPath = Join-Path (Split-Path -Parent $PSScriptRoot) 'deps\monkey-mod\navlib\navlib.lib'
$navArg = if (Test-Path $navLibPath) { " `"NAVLIB=$navLibPath`"" } else { '' }

$verHeader = Get-Content "$KingpinDir\src\engine\qcommon\kpx_version.h" -Raw
if ($verHeader -match '#define\s+KPX_VERSION_STR\s+"([^"]+)"') {
    $version = $Matches[1]
} else {
    Write-Error "Could not parse KPX_VERSION_STR from kpx_version.h"
    exit 1
}
Write-Host "Building KPX v$version from $KingpinDir and Ragdoll from $RagdollDir..."

cmd /c "`"$KingpinDir\build-opt.cmd`" ref_gl engine launcher game_ragdoll timescaletest animtest logtest crashtest sndsettest sndfxtest kpxmenutest painskintest modbindstest modswitchtest entcolortest vrtest phystest wnormtest bspxtest casingtest srvlisttest dlschedtest xdltest httpdltest retailsavetest feattest qbsptest kpxnettest kpxvertest updatertest hudvotetest balancetest `"RAGDOLL_DIR=$RagdollDir`"$sdkArg$navArg"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

cmd /c "`"$RagdollDir\build.cmd`" all"
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$tests = @(
    "$KingpinDir\build-opt\timescaletest\timescale_test.exe",
    "$KingpinDir\build-opt\animtest\anim_test.exe",
    "$KingpinDir\build-opt\logtest\kplog_test.exe",
    "$KingpinDir\build-opt\crashtest\crash_test.exe",
    "$KingpinDir\build-opt\sndsettest\sndset_test.exe",
    "$KingpinDir\build-opt\sndfxtest\sndfx_test.exe",
    "$KingpinDir\build-opt\kpxmenutest\kpxmenu_test.exe",
    "$KingpinDir\build-opt\painskintest\painskin_test.exe",
    "$KingpinDir\build-opt\modbindstest\modbinds_test.exe",
    "$KingpinDir\build-opt\modswitchtest\modswitch_test.exe",
    "$KingpinDir\build-opt\entcolortest\entcolor_test.exe",
    "$KingpinDir\build-opt\vrtest\vr_test.exe",
    "$KingpinDir\build-opt\phystest\phys_test.exe",
    "$KingpinDir\build-opt\wnormtest\wnorm_test.exe",
    "$KingpinDir\build-opt\bspxtest\bspx_test.exe",
    "$KingpinDir\build-opt\casingtest\casing_test.exe",
    "$KingpinDir\build-opt\srvlisttest\srvlist_test.exe",
    "$KingpinDir\build-opt\dlschedtest\dlsched_test.exe",
    "$KingpinDir\build-opt\xdltest\xdl_test.exe",
    "$KingpinDir\build-opt\httpdltest\httpdl_test.exe",
    "$KingpinDir\build-opt\retailsavetest\retailsave_test.exe",
    "$KingpinDir\build-opt\feattest\feat_test.exe",
    "$KingpinDir\build-opt\qbsptest\qbsp_test.exe",
    "$KingpinDir\build-opt\kpxnettest\kpxnet_test.exe",
    "$KingpinDir\build-opt\kpxvertest\kpxver_test.exe",
    "$KingpinDir\build-opt\hudvotetest\hudvote_test.exe",
    "$KingpinDir\build-opt\balancetest\balance_test.exe",
    "$RagdollDir\build-opt\ragdoll_plugin_test.exe",
    "$RagdollDir\build-opt\ragdoll_mp_test.exe"
)
foreach ($t in $tests) {
    Write-Host "Running $(Split-Path -Leaf $t)..."
    $cwd = if ($t.StartsWith($RagdollDir, [System.StringComparison]::OrdinalIgnoreCase)) { $RagdollDir } else { $KingpinDir }
    Push-Location $cwd
    try {
        & $t
        $rc = $LASTEXITCODE
    } finally {
        Pop-Location
    }
    if ($rc -ne 0) {
        Write-Error "Test failed: $t"
        exit $rc
    }
}

Write-Host "Running updater_test.exe against mock HTTP manifest..."
$updaterExe = "$KingpinDir\build-opt\updatertest\updater_test.exe"
$vParts = ($version -split '-')[0].Split('.')
$nextVer = "{0}.{1}.{2}" -f $vParts[0], $vParts[1], ([int]$vParts[2] + 1)
$mockPy = @"
import http.server, io, json, hashlib, subprocess, sys, threading, zipfile

buf = io.BytesIO()
with zipfile.ZipFile(buf, 'w', zipfile.ZIP_DEFLATED) as zf:
    zf.writestr('kingpin_kpx.exe', b'NEW_GAME_032')
    zf.writestr('ref_kpx.dll', b'NEW_REF_032')
    zf.writestr('kpx_launcher.exe', b'NEW_LAUNCHER_032')
zbytes = buf.getvalue()
zsha = hashlib.sha256(zbytes).hexdigest()

class Handler(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        if self.path == '/KPX.zip':
            self.send_response(200)
            self.send_header('Content-Type', 'application/zip')
            self.send_header('Content-Length', str(len(zbytes)))
            self.end_headers()
            self.wfile.write(zbytes)
        elif self.path == '/manifest.json':
            port = self.server.server_address[1]
            etag = f'"mock-{sys.argv[2]}"'
            if self.headers.get('If-None-Match') == etag:
                self.send_response(304)
                self.send_header('ETag', etag)
                self.end_headers()
                return
            body = json.dumps({
                'version': sys.argv[2],
                'released': '2026-12-10',
                'notes': 'Mock test release',
                'package_url': f'http://127.0.0.1:{port}/KPX.zip',
                'package_sha256': zsha,
                'package_bytes': len(zbytes),
            }).encode('utf-8')
            self.send_response(200)
            self.send_header('ETag', etag)
            self.send_header('Content-Type', 'application/json')
            self.send_header('Content-Length', str(len(body)))
            self.end_headers()
            self.wfile.write(body)
        else:
            self.send_response(404)
            self.end_headers()
    def log_message(self, *args):
        pass

httpd = http.server.ThreadingHTTPServer(('127.0.0.1', 0), Handler)
httpd.timeout = 0.05
port = httpd.server_address[1]
stop_ev = threading.Event()
def serve_loop():
    while not stop_ev.is_set():
        httpd.handle_request()
t = threading.Thread(target=serve_loop)
t.start()
rc = subprocess.call([sys.argv[1], f'http://127.0.0.1:{port}/manifest.json'])
stop_ev.set()
t.join(timeout=5)
httpd.server_close()
sys.exit(rc)
"@
$mockPy | python - $updaterExe $nextVer
if ($LASTEXITCODE -ne 0) {
    Write-Error "Test failed: $updaterExe"
    exit $LASTEXITCODE
}

$stageDir = Join-Path $OutDir 'KPX'
$zipName  = "KPX-v$version.zip"
$zipPath  = Join-Path $OutDir $zipName
if (Test-Path $stageDir) { Remove-Item $stageDir -Recurse -Force }
New-Item -ItemType Directory -Force -Path $stageDir | Out-Null

Copy-Item "$KingpinDir\build-opt\engine\kingpin.exe"     "$stageDir\kingpin_kpx.exe" -Force
Copy-Item "$KingpinDir\build-opt\ref_gl\ref_gl.dll"       "$stageDir\ref_kpx.dll" -Force
Copy-Item "$RagdollDir\build-opt\ragdoll.dll"             "$stageDir\ragdoll.dll" -Force
Copy-Item "$KingpinDir\build-opt\launcher\kp_launcher.exe" "$stageDir\kpx_launcher.exe" -Force

$gamex86 = "$KingpinDir\build-opt\game-ragdoll\gamex86_kpx.dll"
if (Test-Path $gamex86) {
    Copy-Item $gamex86 "$stageDir\gamex86_kpx.dll" -Force
}

$crashAssetsDir = Join-Path (Split-Path -Parent $PSScriptRoot) 'deps\crash\build-kpx\crash_kpx_assets'
foreach ($pakName in @('kpx_crash_stock_arms.pak', 'kpx_crash_gman.pak')) {
    $pakSrc = Join-Path $crashAssetsDir $pakName
    if (Test-Path $pakSrc) {
        Copy-Item $pakSrc "$stageDir\$pakName" -Force
    }
}

$readme = Join-Path (Split-Path -Parent $PSScriptRoot) 'README-KPX.txt'
if (Test-Path $readme) {
    Copy-Item $readme "$stageDir\README-KPX.txt" -Force
}

Write-Host "Verifying staged ragdoll.dll against ABI..."
Push-Location $RagdollDir
try {
    & "$RagdollDir\build-opt\ragdoll_plugin_test.exe" "$stageDir\ragdoll.dll"
    $stagedRagdollRc = $LASTEXITCODE
} finally {
    Pop-Location
}
if ($stagedRagdollRc -ne 0) {
    Write-Error "Staged ragdoll.dll verification failed"
    exit $stagedRagdollRc
}

if (Test-Path $zipPath) { Remove-Item $zipPath -Force }
Compress-Archive -Path "$stageDir\*" -DestinationPath $zipPath -CompressionLevel Optimal -Force

$zipBytes = (Get-Item $zipPath).Length
$zipSha256 = (Get-FileHash $zipPath -Algorithm SHA256).Hash.ToLower()
Write-Host ("PACKAGE_READY version={0} bytes={1} sha256={2} path={3}" -f $version, $zipBytes, $zipSha256, $zipPath)

# Build and package native Linux x86_64 KPX release archive (KPX-v<version>-linux.tar.gz)
$linuxScript = Join-Path $KingpinDir 'src\launcher\build-linux.sh'
if ((Test-Path $linuxScript) -and (Get-Command wsl -ErrorAction SilentlyContinue)) {
    Write-Host "Building native Linux x86_64 launcher via WSL..."
    $wslRoot = '/mnt/' + $KingpinDir.Substring(0, 1).ToLower() + $KingpinDir.Substring(2).Replace('\', '/')
    wsl -d Ubuntu -- bash -lc "bash '$wslRoot/src/launcher/build-linux.sh' && python3 '$wslRoot/tools/validate/linux_launcher_test.py' '$wslRoot/build-linux/kpx_launcher'"
    if ($LASTEXITCODE -ne 0) {
        Write-Error "Linux launcher build or test failed"
        exit $LASTEXITCODE
    }

    $linuxBin = Join-Path $KingpinDir 'build-linux\kpx_launcher'
    $linuxIcon = Join-Path $KingpinDir 'src\launcher\kpx_launcher.png'
    $linuxReadme = Join-Path (Split-Path -Parent $PSScriptRoot) 'README-KPX-Linux.txt'
    $linuxTarName = "KPX-v$version-linux.tar.gz"
    $linuxTarPath = Join-Path $OutDir $linuxTarName

    $tarPy = @'
import io, os, sys, tarfile
from pathlib import Path

out_tar = Path(sys.argv[1])
stage = Path(sys.argv[2])
linux_bin = Path(sys.argv[3])
linux_icon = Path(sys.argv[4])
linux_readme = Path(sys.argv[5])
version = sys.argv[6]

desktop = (
    "[Desktop Entry]\n"
    "Type=Application\n"
    f"Name=KPX Launcher (v{version})\n"
    "Comment=Kingpin Extended (KPX) Multi-Mod Launcher\n"
    "Exec=sh -c '\"$(dirname \"$1\")/kpx_launcher\"' _ %k\n"
    "Icon=kpx_launcher\n"
    "Categories=Game;ActionGame;\n"
    "Terminal=false\n"
).encode("utf-8")

if out_tar.exists():
    out_tar.unlink()

with tarfile.open(out_tar, "w:gz") as tf:
    def add_file(src: Path, arcname: str, mode: int):
        data = src.read_bytes()
        ti = tarfile.TarInfo(arcname)
        ti.size = len(data)
        ti.mode = mode
        ti.mtime = int(src.stat().st_mtime)
        tf.addfile(ti, io.BytesIO(data))

    add_file(linux_bin, "kpx_launcher", 0o755)
    for fn in ("kingpin_kpx.exe", "ref_kpx.dll", "ragdoll.dll", "gamex86_kpx.dll", "kpx_crash_stock_arms.pak", "kpx_crash_gman.pak", "README-KPX.txt"):
        p = stage / fn
        if p.is_file():
            add_file(p, fn, 0o644)
    if linux_readme.is_file():
        add_file(linux_readme, "README-KPX-Linux.txt", 0o644)
    if linux_icon.is_file():
        add_file(linux_icon, "kpx_launcher.png", 0o644)
    ti = tarfile.TarInfo("kpx_launcher.desktop")
    ti.size = len(desktop)
    ti.mode = 0o755
    tf.addfile(ti, io.BytesIO(desktop))
'@
    $tarPy | python - $linuxTarPath $stageDir $linuxBin $linuxIcon $linuxReadme $version
    if ($LASTEXITCODE -ne 0) {
        Write-Error "Failed packaging $linuxTarName"
        exit $LASTEXITCODE
    }
    $ltBytes = (Get-Item $linuxTarPath).Length
    $ltSha256 = (Get-FileHash $linuxTarPath -Algorithm SHA256).Hash.ToLower()
    Write-Host ("LINUX_PACKAGE_READY version={0} bytes={1} sha256={2} path={3}" -f $version, $ltBytes, $ltSha256, $linuxTarPath)
}
