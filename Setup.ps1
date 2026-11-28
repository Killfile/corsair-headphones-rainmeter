$ErrorActionPreference = 'Stop'

$ProjectDirectory = $PSScriptRoot
$BinDirectory = Join-Path $ProjectDirectory 'bin'
$Executable = Join-Path $BinDirectory 'headsetcontrol-windows-x86_64.exe'

New-Item -ItemType Directory -Force -Path $BinDirectory | Out-Null

if (-not (Test-Path $Executable)) {
    if (-not (Get-Command gh -ErrorAction SilentlyContinue)) {
        throw 'GitHub CLI is required for automatic HeadsetControl download. Install gh, authenticate, and rerun this script.'
    }

    gh release download continuous --repo Sapd/HeadsetControl --pattern headsetcontrol-windows-x86_64.exe --dir $BinDirectory --clobber
}

if (-not (Test-Path $Executable)) {
    throw "HeadsetControl executable was not downloaded to $Executable"
}

& $Executable '-b' '-o' 'json'
& (Join-Path $ProjectDirectory 'Install-Startup.ps1')

Write-Output "Setup complete. The poller will start at Windows sign-in."
