# Writes the winget manifest of a released MPC-HC-TC installer.
#
#   make_manifest.ps1 -Setup ..\..\bin\MPC-HC-TC.<version>.x64.exe [-Out <folder>] [-ReleaseDate yyyy-MM-dd]
#
# Use the very file that is attached to the release tc-<version>: the manifest has its hash.
# Check the result with "winget validate --manifest <folder>".
param(
    [Parameter(Mandatory = $true)][string]$Setup,
    [string]$Out,
    [string]$ReleaseDate = (Get-Date -Format 'yyyy-MM-dd')
)
$ErrorActionPreference = 'Stop'

$file = Get-Item -LiteralPath $Setup
if ($file.Name -notmatch '^MPC-HC-TC\.(\d+(\.\d+){2,3})\.x64\.exe$') { throw "Unexpected file name: $($file.Name)" }
$version = $Matches[1]
$id = 'SchwertKreuz.MPC-HC-TC'
$repo = 'https://github.com/SchwertKreuz/mpc-hc'
$tag = "tc-$version"
$hash = (Get-FileHash -LiteralPath $file.FullName -Algorithm SHA256).Hash
if (-not $Out) { $Out = Join-Path $file.DirectoryName "winget\$version" }
New-Item -ItemType Directory -Force $Out | Out-Null

# The product code is the AppId of the installer
$iss = Get-Content -LiteralPath (Join-Path $PSScriptRoot '..\mpc-hc-tc_setup.iss') -Encoding UTF8
$appId = ($iss | Select-String '^AppId\s*=\s*\{(\{[0-9A-F-]+\})').Matches[0].Groups[1].Value

function Save-Manifest([string]$Name, [string]$Type, [string]$Body) {
    $schema = "# yaml-language-server: `$schema=https://aka.ms/winget-manifest.$Type.1.10.0.schema.json"
    $text = "$schema`n`nPackageIdentifier: $id`nPackageVersion: $version`n$($Body.Trim())`nManifestType: $Type`nManifestVersion: 1.10.0`n"
    [IO.File]::WriteAllText((Join-Path (Resolve-Path -LiteralPath $Out).ProviderPath $Name), $text.Replace("`r`n", "`n"))
}

Save-Manifest "$id.yaml" 'version' 'DefaultLocale: en-US'

Save-Manifest "$id.installer.yaml" 'installer' @"
InstallerType: inno
Scope: machine
InstallModes:
- interactive
- silent
- silentWithProgress
UpgradeBehavior: install
ReleaseDate: $ReleaseDate
ElevationRequirement: elevatesSelf
Installers:
- Architecture: x64
  InstallerUrl: $repo/releases/download/$tag/$($file.Name)
  InstallerSha256: $hash
  ProductCode: '${appId}_is1'
"@

Save-Manifest "$id.locale.en-US.yaml" 'defaultLocale' @"
PackageLocale: en-US
Publisher: MPC-HC-TC
PublisherUrl: https://github.com/SchwertKreuz
PublisherSupportUrl: $repo/issues
Author: SchwertKreuz
PackageName: MPC-HC-TC
PackageUrl: $repo
License: GPL-3.0
LicenseUrl: $repo/blob/$tag/COPYING.txt
Copyright: Copyright 2002-2026 clsid2 and others; modified 2026 by SchwertKreuz
CopyrightUrl: $repo/blob/$tag/docs/Authors.txt
ShortDescription: Unofficial fork of the MPC-HC media player with a timecode display.
Description: |-
  MPC-HC-TC is an unofficial fork of MPC-HC. It is not affiliated with or endorsed by the MPC-HC project.
  It shows the position as timecode (HH:MM:SS:FF, drop-frame for 29.97 fps) that matches the frame on screen, and the frame rate with up to 3 decimals. It keeps its own settings and can be installed next to MPC-HC.
Moniker: mpc-hc-tc
Tags:
- fork
- media-player
- timecode
- video-player
ReleaseNotesUrl: $repo/releases/tag/$tag
"@

$ja = [Text.Encoding]::UTF8.GetString([IO.File]::ReadAllBytes((Join-Path $PSScriptRoot 'locale.ja-JP.txt')))
Save-Manifest "$id.locale.ja-JP.yaml" 'locale' $ja

Write-Output "$Out ($version, $hash)"
