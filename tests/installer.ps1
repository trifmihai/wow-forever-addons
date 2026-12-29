# Runs the installer against a pretend game folder.
$ErrorActionPreference = 'Stop'
$installer = Join-Path $PSScriptRoot '../tools/installer.ps1'
$shell = (Get-Process -Id $PID).Path
$root = Join-Path ([IO.Path]::GetTempPath()) ([Guid]::NewGuid())
$game = Join-Path $root 'World of Warcraft/_forever_'
$addons = Join-Path $game 'Interface/AddOns'
$ours = Join-Path $addons 'ForeverComfort'
$backups = Join-Path $root 'backups'
# The tests decide whether the game runs, so they also work while the real one is open.
$process = 'no-such-game'

function Invoke-Installer([string]$action, [string]$folder = (Split-Path $game -Parent)) {
    & $shell -NoProfile -ExecutionPolicy Bypass -File $installer -Action $action -Game $folder -BackupFolder $backups -GameProcess $process | Out-Host
    $LASTEXITCODE
}
function Assert([bool]$condition, [string]$message) {
    if (-not $condition) { throw "FAILED: $message" }
    Write-Host "ok - $message"
}

try {
    New-Item -ItemType Directory -Path (Join-Path $game 'WTF/Account'), (Join-Path $addons 'OneForAll') -Force | Out-Null
    Set-Content (Join-Path $game 'WTF/Config.wtf') 'SET test "1"'
    Set-Content (Join-Path $addons 'OneForAll/keep.lua') 'keep'

    Assert ((Invoke-Installer Install) -eq 0) 'installs'
    Assert (Test-Path (Join-Path $ours 'ForeverComfort.toc')) 'copies the add-on'
    Expand-Archive (Get-ChildItem $backups | Select-Object -First 1).FullName (Join-Path $root 'restored')
    Assert ((Get-Content (Join-Path $root 'restored/WTF/Config.wtf')) -eq 'SET test "1"') 'backup can be restored'

    Set-Content (Join-Path $ours 'old.lua') 'from an older version'
    Start-Sleep -Seconds 1
    Assert ((Invoke-Installer Install) -eq 0) 'installs again over itself'
    Assert (-not (Test-Path (Join-Path $ours 'old.lua'))) 'removes files left by an older version'

    $process = (Get-Process -Id $PID).ProcessName # this test plays the running game
    $toc = Join-Path $ours 'ForeverComfort.toc'
    $before = @(Get-ChildItem $backups).Count
    Set-Content $toc 'an older version'
    Assert ((Invoke-Installer Install) -eq 0) 'updates while the game runs'
    Assert ((Get-Content $toc -Raw) -match '## Version') 'replaces the older text'
    Assert (@(Get-ChildItem $backups).Count -eq $before) 'leaves the settings alone while the game runs'
    Set-Content $toc 'an older version'
    Set-Content (Join-Path $ours 'old.lua') 'from an older version'
    Assert ((Invoke-Installer Install) -eq 1) 'needs the game closed when files come or go'
    Assert ((Get-Content $toc) -eq 'an older version') 'and then changes nothing'
    Assert ((Invoke-Installer Uninstall) -eq 1) 'does not uninstall while the game runs'
    Assert (Test-Path $toc) 'and keeps the add-on'
    $process = 'no-such-game'

    $old = Join-Path $addons 'QualityOfLife'
    $saved = Join-Path $game 'WTF/Account/ONE/SavedVariables'
    $kept = Join-Path $game 'WTF/Account/TWO/SavedVariables'
    New-Item -ItemType Directory -Path $old, $saved, $kept | Out-Null
    Set-Content (Join-Path $old 'installed-by-wow-forever-addons.txt') 'ours'
    Set-Content (Join-Path $saved 'QualityOfLife.lua') '', 'QualityOfLifeDB = {', '["mapMovingOpacity"] = 20,', '}'
    Set-Content (Join-Path $kept 'QualityOfLife.lua') 'QualityOfLifeDB = { }'
    Set-Content (Join-Path $kept 'ForeverComfort.lua') 'newer'
    Start-Sleep -Seconds 1
    Assert ((Invoke-Installer Install) -eq 0) 'installs over the old name'
    $text = Get-Content (Join-Path $saved 'ForeverComfort.lua') -Raw
    Assert ($text -match '(?m)^ForeverComfortDB = \{' -and $text -match 'mapMovingOpacity"\] = 20') 'carries the settings over'
    Assert ((Get-Content (Join-Path $kept 'ForeverComfort.lua')) -eq 'newer') 'keeps newer settings'
    Assert (-not (Test-Path $old)) 'removes the old folder'

    New-Item -ItemType Directory -Path $old | Out-Null
    Start-Sleep -Seconds 1
    Assert ((Invoke-Installer Install) -eq 0) 'installs next to a stranger with the old name'
    Assert (Test-Path $old) 'leaves the stranger alone'

    Assert ((Invoke-Installer Uninstall) -eq 0) 'uninstalls'
    Assert (-not (Test-Path $ours)) 'removes the add-on'
    Assert (Test-Path (Join-Path $addons 'OneForAll/keep.lua')) 'leaves other add-ons alone'
    Assert (Test-Path (Join-Path $game 'WTF/Config.wtf')) 'leaves game settings alone'

    New-Item -ItemType Directory -Path $ours | Out-Null
    Set-Content (Join-Path $ours 'someone-else.lua') 'not ours'
    Assert ((Invoke-Installer Install) -eq 1) 'refuses to replace an add-on it did not install'
    Assert ((Invoke-Installer Uninstall) -eq 0) 'uninstall runs with nothing of ours'
    Assert (Test-Path (Join-Path $ours 'someone-else.lua')) 'keeps the other add-on'

    Assert ((Invoke-Installer Install (Join-Path $root 'nowhere')) -eq 1) 'stops when the game is not found'
} finally {
    Remove-Item $root -Recurse -Force -ErrorAction SilentlyContinue
}

# The last check expects the installer to fail, so its exit code must not become ours.
exit 0
