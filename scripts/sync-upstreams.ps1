<#
.SYNOPSIS
Syncs upstream remotes (with push disabled) across all KPX submodules and reports ahead/behind status.
#>
param(
    [switch]$FetchTags = $true
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot

$submodules = @(
    @{ Path = (Join-Path $root 'deps\kingpin');    Upstream = 'https://github.com/kp-community/Kingpin.git';  UpstreamBranch = 'main';   LocalBranch = 'joyeuse-ragdoll' },
    @{ Path = (Join-Path $root 'deps\kpded2');     Upstream = 'https://github.com/MonkeyHarris/kpded2.git';   UpstreamBranch = 'master'; LocalBranch = 'kpx' },
    @{ Path = (Join-Path $root 'deps\monkey-mod'); Upstream = 'https://github.com/MonkeyHarris/monkey-mod.git'; UpstreamBranch = 'master'; LocalBranch = 'kpx' }
)

foreach ($s in $submodules) {
    if (-not (Test-Path $s.Path)) {
        Write-Error "Missing submodule directory: $($s.Path). Run: git submodule update --init --recursive"
        exit 1
    }

    $remotes = git -C $s.Path remote
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    if ($remotes -contains 'upstream') {
        git -C $s.Path remote set-url upstream $s.Upstream
    } else {
        git -C $s.Path remote add upstream $s.Upstream
    }
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    git -C $s.Path remote set-url --push upstream no_push
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    if ($FetchTags) {
        git -C $s.Path fetch upstream --tags
    } else {
        git -C $s.Path fetch upstream
    }
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    $head = git -C $s.Path rev-parse --short HEAD
    $counts = git -C $s.Path rev-list --left-right --count "upstream/$($s.UpstreamBranch)...HEAD"
    $parts = ($counts -split '\s+') | Where-Object { $_ -ne '' }
    $behind = if ($parts.Count -ge 1) { $parts[0] } else { '?' }
    $ahead  = if ($parts.Count -ge 2) { $parts[1] } else { '?' }

    Write-Host ("[{0}] HEAD={1} vs upstream/{2}: behind={3}, ahead={4} (push=no_push)" -f `
        (Split-Path -Leaf $s.Path), $head, $s.UpstreamBranch, $behind, $ahead)
}
