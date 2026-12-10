# SPDX-License-Identifier: GPL-3.0-or-later
# Build on Windows 10/11 x64 using R 4.5.0 + restored lockfile packages + Inno Setup.
# Creates a standalone, per-user .exe installation package. Does not download packages.
[CmdletBinding()]
param(
 [string]$SourceRoot = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..')).Path,
 [Parameter(Mandatory=$true)][string]$RHome,
 [Parameter(Mandatory=$true)][string]$ISCC,
 [string]$OutputDirectory = '',
 [switch]$AllowDirty
)
Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'
$SourceRoot = (Resolve-Path $SourceRoot).Path
$RHome = (Resolve-Path $RHome).Path
$ISCC = (Resolve-Path $ISCC).Path
if (-not $OutputDirectory) { $OutputDirectory = Join-Path $SourceRoot 'dist\windows' }
$scriptBin = Join-Path $RHome 'bin\Rscript.exe'
if (-not (Test-Path $scriptBin)) { throw "Rscript.exe not found: $scriptBin" }
if (-not (Test-Path (Join-Path $SourceRoot 'app\app.R'))) { throw 'Missing app/app.R' }
foreach ($f in @('VERSION','LICENSE','CITATION.cff','AUTHORS.md','renv.lock','app\www\logo.png','launchers\start_seeknsee.R')) {
 if(-not (Test-Path (Join-Path $SourceRoot $f))) { throw "Missing release input: $f" }
}
if ((Get-Content (Join-Path $SourceRoot 'VERSION') -Raw).Trim() -ne '0.2.5') { throw 'Unexpected software version' }
$git = Get-Command git -ErrorAction SilentlyContinue
if (-not $git) { throw 'Git is required to record source provenance' }
$gitsha = (& git -C $SourceRoot rev-parse HEAD).Trim()
if ($LASTEXITCODE -ne 0) { throw 'SourceRoot must be a Git checkout' }
if (-not $AllowDirty) {
 $changes = & git -C $SourceRoot status --porcelain
 if ($LASTEXITCODE -ne 0 -or -not [string]::IsNullOrWhiteSpace(($changes -join "`n"))) { throw 'Git checkout is not clean; commit reviewed source or use -AllowDirty for local diagnostics only' }
}

$Stage = Join-Path $OutputDirectory 'stage'
$Final = Join-Path $OutputDirectory 'release'
New-Item -ItemType Directory -Force -Path $OutputDirectory,$Final | Out-Null
if (Test-Path $Stage) { Remove-Item -Recurse -Force $Stage }
New-Item -ItemType Directory -Force -Path $Stage | Out-Null
$RDest = Join-Path $Stage 'runtime\R'
$LibDest = Join-Path $Stage 'runtime\library'
New-Item -ItemType Directory -Force -Path $RDest,$LibDest | Out-Null
Write-Host 'Copying validated R installation (this may be large)...'
Copy-Item -Path (Join-Path $RHome '*') -Destination $RDest -Recurse -Force

# Enumerate installed packages against the complete renv.lock, failing on version mismatch.
$common = Join-Path $SourceRoot 'packaging\installers\common'
$lock = Join-Path $SourceRoot 'renv.lock'
$pkgRows = & $scriptBin (Join-Path $common 'enumerate_locked_packages.R') $lock $RHome
if ($LASTEXITCODE -ne 0) { throw 'R package inventory does not match renv.lock' }
foreach ($row in $pkgRows) {
 if ([string]::IsNullOrWhiteSpace($row)) { continue }
 $parts = $row -split "`t", 3
 if ($parts.Count -ne 3) { throw "Unexpected package inventory row: $row" }
 $name=$parts[0]; $src=$parts[1]
 if (-not (Test-Path -LiteralPath $src -PathType Container)) { throw "Missing package directory: $src" }
 Copy-Item -LiteralPath $src -Destination (Join-Path $LibDest $name) -Recurse -Force
}

foreach ($path in @('app','docs','example-data','tests\scientific_regression','launchers')) {
 $src = Join-Path $SourceRoot $path
 if (Test-Path $src) {
  $dst = Join-Path $Stage $path
  New-Item -ItemType Directory -Force -Path $dst | Out-Null
  Copy-Item -Path (Join-Path $src '*') -Destination $dst -Recurse -Force
 }
}
foreach ($f in @('LICENSE','CITATION.cff','AUTHORS.md','VERSION','CHANGELOG.md','renv.lock')) {
 if (Test-Path (Join-Path $SourceRoot $f)) { Copy-Item (Join-Path $SourceRoot $f) $Stage }
}
Copy-Item (Join-Path $PSScriptRoot 'SeekNSee.cmd') (Join-Path $Stage 'SeekNSee.cmd')
Copy-Item (Join-Path $SourceRoot 'app\www\logo.png') (Join-Path $Stage 'seeknsee.png')

# Resize logo on Windows, then embed PNG data in valid ICO container.
Add-Type -AssemblyName System.Drawing
$original = [System.Drawing.Image]::FromFile((Join-Path $SourceRoot 'app\www\logo.png'))
try {
 $bitmap = New-Object System.Drawing.Bitmap(256,256)
 try {
  $g = [System.Drawing.Graphics]::FromImage($bitmap)
  try { $g.Clear([System.Drawing.Color]::Transparent); $g.InterpolationMode=[System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic; $g.DrawImage($original,0,0,256,256) }
  finally { $g.Dispose() }
  $bitmap.Save((Join-Path $Stage 'icon256.png'),[System.Drawing.Imaging.ImageFormat]::Png)
 } finally { $bitmap.Dispose() }
} finally { $original.Dispose() }
& (Join-Path $PSScriptRoot 'png_to_ico.ps1') -Png (Join-Path $Stage 'icon256.png') -Ico (Join-Path $Stage 'seeknsee.ico')
if ($LASTEXITCODE -and $LASTEXITCODE -ne 0) { throw 'Failed to convert icon' }

Set-Content -Path (Join-Path $Stage 'SOURCE_COMMIT.txt') -Value "$gitsha`n" -Encoding ASCII
& $scriptBin (Join-Path $common 'write_dependency_inventory.R') $lock (Join-Path $Stage 'THIRD_PARTY_PACKAGE_INVENTORY.tsv')
if ($LASTEXITCODE -ne 0) { throw 'Unable to generate dependency inventory' }
$envBackup = @{}
foreach($v in @('R_HOME','R_LIBS','R_LIBS_USER','R_LIBS_SITE','R_ENVIRON_USER','R_PROFILE_USER')) {
 $envBackup[$v] = [Environment]::GetEnvironmentVariable($v,'Process')
}
try {
 $env:R_HOME = $RDest
 $env:R_LIBS = $LibDest; $env:R_LIBS_USER = $LibDest; $env:R_LIBS_SITE = $LibDest
 $env:R_ENVIRON_USER = 'NUL'; $env:R_PROFILE_USER = 'NUL'
 & (Join-Path $RDest 'bin\Rscript.exe') (Join-Path $common 'verify_runtime.R') $lock $LibDest
 if ($LASTEXITCODE -ne 0) { throw 'Bundled runtime verification failed' }
 $oldLocation = Get-Location
 try {
  Set-Location $Stage
  foreach($test in @('tests/scientific_regression/test_baseline.R','tests/scientific_regression/test_edge_cases.R','tests/scientific_regression/compare_full_outputs.R')) {
   $testArgs = @($test)
   if ($test -like '*compare_full_outputs.R') { $testArgs += 'compare' }
   & (Join-Path $RDest 'bin\Rscript.exe') @testArgs
   if ($LASTEXITCODE -ne 0) { throw "Scientific regression failed: $test" }
  }
 } finally { Set-Location $oldLocation }
} finally {
 foreach($v in $envBackup.Keys) { [Environment]::SetEnvironmentVariable($v,$envBackup[$v],'Process') }
}

& $ISCC "/DStageDir=$Stage" "/DOutDir=$Final" (Join-Path $PSScriptRoot 'SeekNSee.iss')
if ($LASTEXITCODE -ne 0) { throw 'Inno Setup build failed' }
$exe = Join-Path $Final 'SeekNSee-0.2.5-Windows-x64-Setup.exe'
if (-not (Test-Path $exe)) { throw "Installer not found: $exe" }
$hash=(Get-FileHash -Algorithm SHA256 $exe).Hash.ToLowerInvariant()
"$hash  $(Split-Path $exe -Leaf)" | Set-Content -Encoding ASCII (Join-Path $Final 'SHA256SUMS.txt')
Write-Host "BUILT: $exe"
Write-Host "SHA256: $hash"
Write-Host 'NOT RELEASE-CLEARED: test install, application workflow, XLSX export, uninstall, and third-party notices on clean Windows x64.'
