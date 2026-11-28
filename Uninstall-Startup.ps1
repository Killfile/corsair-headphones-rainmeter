$ErrorActionPreference = 'Stop'

$StartupDirectory = [Environment]::GetFolderPath('Startup')
$ShortcutPath = Join-Path $StartupDirectory 'Corsair Headset Battery for Rainmeter.lnk'

if (Test-Path $ShortcutPath) {
    Remove-Item -LiteralPath $ShortcutPath -Force
    Write-Output "Removed startup shortcut: $ShortcutPath"
}
else {
    Write-Output "Startup shortcut was not present: $ShortcutPath"
}
