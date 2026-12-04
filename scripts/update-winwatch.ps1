#requires -Version 7.0
[CmdletBinding()]
param([string]$Manifest = (Join-Path $PSScriptRoot '../bucket/winwatch.json'))

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$downloads = 'https://winwatch.app/downloads'
$publisher = 'Mevise Software Solutions, LLC'
$web = @{ MaximumRedirection = 0; TimeoutSec = 120; UserAgent = 'WinWatch' }

function Assert-Signature([string]$Path) {
    $signature = Get-AuthenticodeSignature -LiteralPath $Path
    if ($signature.Status -ne 'Valid' -or $signature.SignatureType -ne 'Authenticode' -or
        !$signature.TimeStamperCertificate -or $signature.SignerCertificate.GetNameInfo('SimpleName', $false) -cne $publisher) {
        throw "Expected a valid, timestamped Authenticode signature from $publisher on $Path. Status: $($signature.Status)."
    }
}

$temp = Join-Path ([IO.Path]::GetTempPath()) ('winwatch-scoop-' + [guid]::NewGuid().ToString('N'))
$feed = Join-Path $temp 'latest.ps1'
$name = 'MeviseWinWatch-standalone.exe'
$exe = Join-Path $temp $name
[void][IO.Directory]::CreateDirectory($temp)
try {
    Invoke-WebRequest @web -Uri "$downloads/latest.ps1" -OutFile $feed
    Assert-Signature $feed
    $line = Get-Content -LiteralPath $feed -TotalCount 1
    if ($line -notmatch '^# (\{.*\})$') { throw 'The signed feed does not start with a release record.' }
    $release = $Matches[1] | ConvertFrom-Json
    if ($release.Version -cnotmatch '^\d+\.\d+\.\d+$') { throw 'The signed feed has no valid release version.' }
    $version = [version]$release.Version
    $url = "$downloads/v$version/$name"
    $assets = @($release.Assets | Where-Object Name -CEQ $name)
    if ($assets.Count -ne 1 -or $assets[0].Url -cne $url -or $assets[0].Sha256 -notmatch '^[a-f0-9]{64}$') {
        throw 'The signed feed has no valid standalone asset.'
    }
    $digest = $assets[0].Sha256.ToLowerInvariant()
    $scoopUrl = "$url#/MeviseWinWatch.exe"

    $package = Get-Content -LiteralPath $Manifest -Raw | ConvertFrom-Json
    $current = [version]$package.version
    $asset = $package.architecture.'64bit'
    if ($current -gt $version) { throw "The Scoop bucket already offers the newer WinWatch $current." }
    if ($current -eq $version) {
        if ($asset.url -cne $scoopUrl -or $asset.hash -ne $digest) {
            throw "The Scoop bucket has a different download for WinWatch $version."
        }
        Write-Host "The Scoop bucket already offers WinWatch $version."
        return
    }

    Invoke-WebRequest @web -Uri $url -OutFile $exe
    if ((Get-FileHash -LiteralPath $exe -Algorithm SHA256).Hash -ne $digest) {
        throw "The public standalone download differs from the signed WinWatch $version digest."
    }
    Assert-Signature $exe

    $package.version = "$version"
    $asset.url = $scoopUrl
    $asset.hash = $digest
    $json = $package | ConvertTo-Json -Depth 10
    Set-Content -LiteralPath $Manifest -Value $json -Encoding utf8NoBOM
    Write-Host "Prepared the Scoop manifest for signed WinWatch $version."
} finally {
    [IO.File]::Delete($exe)
    [IO.File]::Delete($feed)
    [IO.Directory]::Delete($temp)
}
