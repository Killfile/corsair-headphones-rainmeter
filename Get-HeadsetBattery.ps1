param(
    [int]$IntervalSeconds = 2
)

$ErrorActionPreference = 'Stop'
$Executable = Join-Path $PSScriptRoot 'bin\headsetcontrol-windows-x86_64.exe'
$DataDirectory = Join-Path $PSScriptRoot 'data'
$PercentFile = Join-Path $DataDirectory 'battery_percent.txt'
$StatusFile = Join-Path $DataDirectory 'battery_status.txt'

New-Item -ItemType Directory -Force -Path $DataDirectory | Out-Null

function Write-BatteryFiles {
    param([string]$Percent, [string]$Status)

    [System.IO.File]::WriteAllText($PercentFile, $Percent, [System.Text.UTF8Encoding]::new($false))
    [System.IO.File]::WriteAllText($StatusFile, $Status, [System.Text.UTF8Encoding]::new($false))
}

while ($true) {
    try {
        $raw = & $Executable '-b' '-o' 'json' 2>&1
        if ($LASTEXITCODE -ne 0) {
            throw "HeadsetControl exited with code $LASTEXITCODE"
        }

        $result = $raw | ConvertFrom-Json
        $device = $result.devices | Where-Object { $_.status -eq 'success' } | Select-Object -First 1

        if ($null -eq $device -or $null -eq $device.battery.level) {
            throw 'Battery data was not returned'
        }

        $batteryStatus = [string]$device.battery.status
        if ($batteryStatus -ne 'BATTERY_AVAILABLE' -and $batteryStatus -ne 'BATTERY_CHARGING') {
            throw 'Battery data is unavailable'
        }

        $level = [int]$device.battery.level
        if ($level -lt 0 -or $level -gt 100) {
            throw 'Battery level is outside the valid range'
        }

        if ($batteryStatus -eq 'BATTERY_CHARGING') {
            Write-BatteryFiles -Percent $level.ToString() -Status 'Charging'
        }
        else {
            Write-BatteryFiles -Percent $level.ToString() -Status ('{0}% ' -f $level).Trim()
        }
    }
    catch {
        Write-BatteryFiles -Percent '0' -Status 'N/A'
    }

    Start-Sleep -Seconds $IntervalSeconds
}
