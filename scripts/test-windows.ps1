# Checks the bucket on Windows, as its users meet it, on a runner of GitHub, since it installs Scoop and changes the user: first the tests of Scoop for a bucket, on every manifest; then FFplayx installed by Scoop from this checkout with the FFmpeg that it suggests, which must start, play a file for a while and say no error, be offered in Open with once installed, through the folder `current` of Scoop, still after an update, and leave nothing behind once uninstalled.
#
# usage: test-windows.ps1 <checkout of ScoopInstaller/Scoop>
param([Parameter(Mandatory)] [String] $ScoopCore)
$ErrorActionPreference = 'Stop'
$bucket = (Resolve-Path "$PSScriptRoot/..").Path
$work = New-Item -ItemType Directory -Force -Path (Join-Path ([IO.Path]::GetTempPath()) 'scoop-bucket-test')
function Fail([String] $Text) { Write-Host "::error::$Text"; exit 1 }

# The tests of Scoop, on every manifest rather than those that a commit of CI changed.
Install-Module Pester -MinimumVersion 5.2.0 -Force -Scope CurrentUser -SkipPublisherCheck
Install-Module BuildHelpers -MinimumVersion 2.0.1 -Force -Scope CurrentUser
$env:SCOOP_HOME = (Resolve-Path $ScoopCore).Path
$ci, $env:CI = $env:CI, $null
$config = New-PesterConfiguration -Hashtable @{
    Run = @{ Path = "$bucket/Scoop-Bucket.Tests.ps1"; PassThru = $true }
    Output = @{ Verbosity = 'Detailed' }
}
$result = Invoke-Pester -Configuration $config
$env:CI = $ci
if ($result.FailedCount -gt 0) { Fail "$($result.FailedCount) tests of Scoop failed" }

# Scoop, which an administrator, as on a runner, installs only with -RunAsAdmin.
Invoke-Expression "& {$(Invoke-RestMethod get.scoop.sh)} -RunAsAdmin"
$env:PATH = "$env:USERPROFILE\scoop\shims;$env:PATH"
# As a file:/// URL, since Scoop takes a bucket only by a URL of Git, not by a path of Windows.
scoop bucket add ciuzhienki ([Uri]$bucket).AbsoluteUri
if ($LASTEXITCODE) { Fail 'scoop bucket add failed' }
scoop install ciuzhienki/ffmpeg-shared-9 ciuzhienki/ffplayx
if ($LASTEXITCODE) { Fail 'scoop install failed' }
$env:FFMPEG_DIR = [Environment]::GetEnvironmentVariable('FFMPEG_DIR', 'User')
$version = (Get-Content "$bucket/bucket/ffplayx.json" -Raw | ConvertFrom-Json).version
$said = ffplayx --version
if ($said -ne "ffplayx $($version -replace '-\d+$')") { Fail "ffplayx --version says $said, not $version" }

# A start with a file, with the FFmpeg of the bucket.
$tone = Join-Path $work 'tone.wav'
& (Join-Path (scoop prefix ffmpeg-shared-9) 'bin\ffmpeg.exe') -nostdin -hide_banner -loglevel error -y -f lavfi -i 'sine=f=440:d=60' $tone
$stderr = Join-Path $work 'stderr.txt'
$player = Start-Process (Join-Path (scoop prefix ffplayx) 'ffplayx.exe') -ArgumentList '--', "`"$tone`"" -RedirectStandardError $stderr -PassThru
Start-Sleep -Seconds 20
if ($player.HasExited) { Fail "ffplayx ended within 20 seconds: $(Get-Content $stderr -Raw)" }
if (Select-String -Path $stderr -Pattern '^E ffplayx' -Quiet) { Fail "ffplayx says $(Get-Content $stderr -Raw)" }
Stop-Process -Id $player.Id -Force

# Offered by the install, through `current`, and still after an update, whose uninstaller leaves it; the uninstall takes it back.
function Test-Offered([String] $After) {
    $key = 'HKCU:\Software\Classes\FFplayx.File\shell\open\command'
    if (!(Test-Path $key)) { Fail "after $After, Open with does not offer FFplayx" }
    $command = (Get-ItemProperty $key).'(default)'
    if ($command -notmatch '\\apps\\ffplayx\\current\\ffplayx\.exe" -- "%1"$') { Fail "after $After, FFplayx.File opens with $command, not through current" }
}
Test-Offered 'the install'
scoop update ffplayx --force
if ($LASTEXITCODE) { Fail 'scoop update failed' }
Test-Offered 'an update'
scoop uninstall ffplayx ffmpeg-shared-9
if ($LASTEXITCODE) { Fail 'scoop uninstall failed' }
if (Test-Path 'HKCU:\Software\Classes\FFplayx.File') { Fail 'the uninstall leaves FFplayx in Open with' }
if (Get-Command ffplayx -ErrorAction SilentlyContinue) { Fail 'the uninstall leaves the shim of ffplayx' }
Write-Host "FFplayx $version installs, plays, registers, and uninstalls with Scoop"
