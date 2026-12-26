# Syncs the active Horizon VR source worktree (horizon-vr-src) into the tracked
# overlay/ and patches/ folders in this root repository (Horizon-VR-Quest3).
$ErrorActionPreference = 'Stop'

$Root = Split-Path -Parent $PSScriptRoot
$Src = Join-Path $Root 'horizon-vr-src'
$OverlayVr = Join-Path $Root 'overlay\crates\horizon-vr'
$OverlayGameVr = Join-Path $Root 'overlay\horizon-client-vr\vr'
$PatchesDir = Join-Path $Root 'patches'

if (-not (Test-Path (Join-Path $Src '.git'))) {
    throw "horizon-vr-src git worktree not found at $Src"
}

New-Item -ItemType Directory -Force -Path (Split-Path -Parent $OverlayVr) | Out-Null
New-Item -ItemType Directory -Force -Path (Split-Path -Parent $OverlayGameVr) | Out-Null
New-Item -ItemType Directory -Force -Path $PatchesDir | Out-Null

# Mirror overlay directories cleanly (including dotfiles such as .game-area).
if (Test-Path $OverlayVr) { Remove-Item -Recurse -Force $OverlayVr }
if (Test-Path $OverlayGameVr) { Remove-Item -Recurse -Force $OverlayGameVr }
Copy-Item -Recurse -Force (Join-Path $Src 'crates\horizon-vr') $OverlayVr
Copy-Item -Recurse -Force (Join-Path $Src 'crates\horizon-client\src\game\vr') $OverlayGameVr

# Export patches as raw LF UTF-8 without BOM using cmd redirection (avoids PS 5.1 BOM/CRLF).
$hooksPatch = Join-Path $PatchesDir 'horizon-hooks.patch'
$customPatch = Join-Path $PatchesDir 'custom-over-vivecraft-v0.5.1.patch'

cmd /c "git -C ""$Src"" diff --binary upstream-horizon-base..HEAD -- . "":!crates/horizon-vr"" "":!crates/horizon-client/src/game/vr"" > ""$hooksPatch"""
if ($LASTEXITCODE -ne 0) { throw "Failed to export horizon-hooks.patch (exit $LASTEXITCODE)" }

cmd /c "git -C ""$Src"" diff vivecraft-v0.5.1-base..HEAD > ""$customPatch"""
if ($LASTEXITCODE -ne 0) { throw "Failed to export custom-over-vivecraft-v0.5.1.patch (exit $LASTEXITCODE)" }

$hooksLen = (Get-Item $hooksPatch).Length
$customLen = (Get-Item $customPatch).Length
$head = git -C $Src rev-parse --short HEAD
Write-Host "Synced horizon-vr-src ($head) -> overlay/ and patches/"
Write-Host "  horizon-hooks.patch:               $hooksLen bytes"
Write-Host "  custom-over-vivecraft-v0.5.1.patch: $customLen bytes"
