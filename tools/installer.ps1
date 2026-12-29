# Copies the add-ons in this repository into WoW Forever, or removes them.
# It only touches add-on folders that it created itself.
param(
    [Parameter(Mandatory)][ValidateSet('Install', 'Uninstall')][string]$Action,
    [string]$Game,
    [string]$BackupFolder,
    [string]$GameProcess = 'Wow*'
)

$ErrorActionPreference = 'Stop'
$marker = 'installed-by-wow-forever-addons.txt'
$source = Join-Path (Split-Path $PSScriptRoot -Parent) 'addons'
# Old folder name = new folder name.
$renamed = @{ QualityOfLife = 'ForeverComfort' }

function Get-ForeverFolder([string]$folder) {
    if (-not $folder -or -not (Test-Path -LiteralPath $folder -PathType Container)) { return }
    $item = Get-Item -LiteralPath $folder
    if ($item.Name -like '_forever*_') { return $item.FullName }
    Get-ChildItem -LiteralPath $item.FullName -Directory -Filter '_forever*_' | ForEach-Object FullName
}

function Find-Game {
    $places = @()
    foreach ($key in 'HKLM:\SOFTWARE\WOW6432Node', 'HKLM:\SOFTWARE') {
        $entry = Get-ItemProperty "$key\Blizzard Entertainment\World of Warcraft*" -ErrorAction SilentlyContinue
        # InstallPath can name one game version, so its parent folder is searched too.
        $entry | Where-Object InstallPath | ForEach-Object { $places += $_.InstallPath; $places += Split-Path $_.InstallPath.TrimEnd('\') -Parent }
    }
    foreach ($drive in Get-PSDrive -PSProvider FileSystem) {
        foreach ($path in 'Program Files (x86)\World of Warcraft', 'Program Files\World of Warcraft', 'World of Warcraft', 'Games\World of Warcraft') {
            $places += Join-Path $drive.Root $path
        }
    }
    $places | ForEach-Object { Get-ForeverFolder $_ } | Sort-Object -Unique
}

function Select-Game {
    $found = @(if ($Game) { Get-ForeverFolder $Game } else { Find-Game })
    if ($found.Count -eq 0 -and -not $Game) {
        $typed = Read-Host 'WoW Forever was not found. Paste the path of your World of Warcraft folder'
        $found = @(Get-ForeverFolder $typed.Trim('" '))
    }
    if ($found.Count -eq 0) { throw 'There is no WoW Forever folder there. Its name starts with _forever.' }
    if ($found.Count -eq 1) { return $found[0] }

    Write-Host 'More than one WoW Forever was found:'
    for ($i = 0; $i -lt $found.Count; $i++) { Write-Host "  $($i + 1). $($found[$i])" }
    $choice = 0
    if (-not [int]::TryParse((Read-Host 'Type the number to use'), [ref]$choice) -or $choice -lt 1 -or $choice -gt $found.Count) {
        throw 'That is not one of the numbers.'
    }
    $found[$choice - 1]
}

function Test-GameRunning { [bool](Get-Process -Name $GameProcess -ErrorAction SilentlyContinue) }

function Get-FileList([string]$folder) {
    $root = (Get-Item -LiteralPath $folder).FullName.TrimEnd('\', '/')
    $names = Get-ChildItem -LiteralPath $root -Recurse -File -Force | Where-Object Name -ne $marker |
        ForEach-Object { $_.FullName.Substring($root.Length + 1) }
    ($names | Sort-Object) -join '|'
}

function Backup-Settings([string]$gameFolder) {
    $settings = Join-Path $gameFolder 'WTF'
    if (-not (Test-Path -LiteralPath $settings)) { Write-Host 'No game settings to back up yet.'; return }
    $folder = $BackupFolder
    if (-not $folder) { $folder = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'WoW Forever Backups' }
    New-Item -ItemType Directory -Path $folder -Force | Out-Null
    $name = '{0}-{1:yyyy-MM-dd-HHmmss}.zip' -f (Split-Path $gameFolder -Leaf).Trim('_'), (Get-Date)
    $file = Join-Path $folder $name
    Compress-Archive -LiteralPath $settings -DestinationPath $file
    Write-Host "Settings backed up to $file"
}

function Test-Ours([string]$folder) { Test-Path -LiteralPath (Join-Path $folder $marker) }

# The game names each settings file after the add-on's folder and each table after the add-on.
function Move-RenamedAddOn([string]$gameFolder, [string]$old, [string]$new) {
    $oldFolder = Join-Path $gameFolder "Interface/AddOns/$old"
    if (-not (Test-Ours $oldFolder)) { return }
    $files = Join-Path $gameFolder "WTF/Account/*/SavedVariables/$old.lua"
    foreach ($file in @(Get-ChildItem -Path $files -ErrorAction SilentlyContinue)) {
        $target = Join-Path $file.DirectoryName "$new.lua"
        if (Test-Path -LiteralPath $target) { continue }
        $text = [IO.File]::ReadAllText($file.FullName) -replace "(?m)^${old}DB\b", "${new}DB"
        [IO.File]::WriteAllText($target, $text)
        Write-Host "Moved your $old settings to $new"
    }
    Remove-Item -LiteralPath $oldFolder -Recurse -Force
    Write-Host "Removed the old $old folder"
}

function Install-AddOns([string]$gameFolder) {
    $target = Join-Path $gameFolder 'Interface/AddOns'
    $addons = @(Get-ChildItem -LiteralPath $source -Directory)
    foreach ($addon in $addons) {
        $place = Join-Path $target $addon.Name
        if ((Test-Path -LiteralPath $place) -and -not (Test-Ours $place)) {
            throw "Another add-on already uses the folder $place. Nothing was installed."
        }
    }

    Backup-Settings $gameFolder
    New-Item -ItemType Directory -Path $target -Force | Out-Null
    foreach ($addon in $addons) {
        $place = Join-Path $target $addon.Name
        if (Test-Path -LiteralPath $place) { Remove-Item -LiteralPath $place -Recurse -Force }
        # The marker goes in first, so a copy that is cut short can be installed again.
        New-Item -ItemType Directory -Path $place | Out-Null
        Set-Content -LiteralPath (Join-Path $place $marker) 'Uninstall.cmd removes this folder.'
        Get-ChildItem -LiteralPath $addon.FullName -Force | Copy-Item -Destination $place -Recurse
        Write-Host "Installed $($addon.Name)"
    }
    foreach ($old in $renamed.Keys) { Move-RenamedAddOn $gameFolder $old $renamed[$old] }
    Write-Host 'Done. Start the game and type /comfort in chat.'
}

# The game reads add-on files only when it starts or reloads, so their text can change while it runs. New or
# removed files need a restart, and the game writes its settings when it closes, so neither is touched here.
function Update-AddOns([string]$gameFolder) {
    $target = Join-Path $gameFolder 'Interface/AddOns'
    $addons = @(Get-ChildItem -LiteralPath $source -Directory)
    $old = @($renamed.Keys | Where-Object { Test-Ours (Join-Path $target $_) })
    $different = @($addons | Where-Object {
        $place = Join-Path $target $_.Name
        -not (Test-Ours $place) -or (Get-FileList $place) -ne (Get-FileList $_.FullName)
    })
    if ($old.Count -or $different.Count) { throw 'World of Warcraft is running, and this update needs it closed. Close it and try again.' }
    foreach ($addon in $addons) {
        foreach ($name in (Get-FileList $addon.FullName) -split '\|') {
            $from, $to = (Join-Path $addon.FullName $name), (Join-Path $target "$($addon.Name)/$name")
            # Files that did not change are left alone, because the game may be holding them open.
            if ((Get-FileHash -LiteralPath $from).Hash -ne (Get-FileHash -LiteralPath $to).Hash) { Copy-Item -LiteralPath $from -Destination $to -Force }
        }
        Write-Host "Updated $($addon.Name)"
    }
    Write-Host 'Done. Type /reload in the game to use the new version.'
}

function Uninstall-AddOns([string]$gameFolder) {
    $target = Join-Path $gameFolder 'Interface/AddOns'
    $ours = @()
    if (Test-Path -LiteralPath $target) {
        $ours = @(Get-ChildItem -LiteralPath $target -Directory | Where-Object { Test-Ours $_.FullName })
    }
    foreach ($addon in $ours) {
        Remove-Item -LiteralPath $addon.FullName -Recurse -Force
        Write-Host "Removed $($addon.Name)"
    }
    if ($ours.Count -eq 0) { Write-Host 'Nothing to remove.' }
}

try {
    $running = Test-GameRunning
    if ($running -and $Action -eq 'Uninstall') { throw 'World of Warcraft is running. Close it and try again.' }
    $gameFolder = Select-Game
    Write-Host "Game: $gameFolder"
    if ($Action -eq 'Uninstall') { Uninstall-AddOns $gameFolder }
    elseif ($running) { Update-AddOns $gameFolder }
    else { Install-AddOns $gameFolder }
} catch {
    Write-Host "Stopped: $($_.Exception.Message)" -ForegroundColor Red
    exit 1
}
