$ErrorActionPreference = 'Stop'

$ProjectDirectory = $PSScriptRoot
$Launcher = Join-Path $ProjectDirectory 'Start-HeadsetBattery.vbs'
$StartupDirectory = [Environment]::GetFolderPath('Startup')
$ShortcutPath = Join-Path $StartupDirectory 'Corsair Headset Battery for Rainmeter.lnk'

if (-not (Test-Path $Launcher)) {
    throw "Launcher not found: $Launcher"
}

$shell = New-Object -ComObject WScript.Shell
$shortcut = $shell.CreateShortcut($ShortcutPath)
$shortcut.TargetPath = $env:SystemRoot + '\System32\wscript.exe'
$shortcut.Arguments = '"' + $Launcher + '"'
$shortcut.WorkingDirectory = $ProjectDirectory
$shortcut.Description = 'Starts the Corsair headset battery poller for Rainmeter'
$shortcut.Save()

Write-Output "Installed startup shortcut: $ShortcutPath"
