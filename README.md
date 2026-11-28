# Corsair Headphones for Rainmeter

A Windows integration that reads a Corsair wireless headset's battery and charging state through [HeadsetControl](https://github.com/Sapd/HeadsetControl) and displays it in Rainmeter.

It does not require direct access to iCUE internals. iCUE may remain running normally.

## What it shows

- Current battery percentage as a Rainmeter bar
- `N/A` when the headset is powered off or unavailable
- `Charging` while the headset reports a charging state
- Polling every 2 seconds
- Rainmeter file refresh every 5 seconds

## Requirements

- Windows
- [Rainmeter](https://www.rainmeter.net/)
- A supported Corsair headset/dongle (tested with CORSAIR VOID ELITE Wireless)
- [Git](https://git-scm.com/) or a downloaded ZIP of this repository
- Internet access for the first HeadsetControl download
- Optional: [GitHub CLI](https://cli.github.com/) for `Setup.ps1`

## 1. Clone or download

Clone the repository into a convenient location:

```powershell
git clone https://github.com/Killfile/corsair-headphones-rainmeter.git
cd corsair-headphones-rainmeter
```

The scripts do not require an administrator-level installation.

## 2. Install HeadsetControl

You can use the included setup script if GitHub CLI is installed:

```powershell
powershell -ExecutionPolicy Bypass -File .\Setup.ps1
```

Alternatively, download `headsetcontrol-windows-x86_64.exe` from the HeadsetControl [continuous release](https://github.com/Sapd/HeadsetControl/releases/tag/continuous) and place it here:

```text
bin\headsetcontrol-windows-x86_64.exe
```

Verify that HeadsetControl detects the headset:

```powershell
.\bin\headsetcontrol-windows-x86_64.exe -b -o json
```

The `battery.status` field should be `BATTERY_AVAILABLE`, `BATTERY_CHARGING`, or `BATTERY_UNAVAILABLE`.

## 3. Start the poller

For a hidden background launch:

```powershell
wscript.exe .\Start-HeadsetBattery.vbs
```

The poller writes:

- `data\battery_percent.txt`: `0` to `100` for the bar
- `data\battery_status.txt`: percentage text, `Charging`, or `N/A`

To stop it, end the hidden poller process with Task Manager or run:

```powershell
Get-CimInstance Win32_Process |
  Where-Object { $_.Name -match 'powershell|wscript' -and $_.CommandLine -match 'Get-HeadsetBattery|Start-HeadsetBattery' } |
  ForEach-Object { Stop-Process -Id $_.ProcessId -Force }
```

## 4. Install it at Windows Startup

Run:

```powershell
powershell -ExecutionPolicy Bypass -File .\Install-Startup.ps1
```

This creates a shortcut in your per-user Windows Startup folder. It will launch the hidden poller at the next sign-in. No machine-wide service or administrator access is used.

To remove it:

```powershell
powershell -ExecutionPolicy Bypass -File .\Uninstall-Startup.ps1
```

## 5. Install the Rainmeter skin

1. Clone or copy this repository outside of the `OneDrive\Documents\Rainmeter` folder if preferred.
2. Copy `Rainmeter\Headphones` to:
   ```text
   %USERPROFILE%\Documents\Rainmeter\Skins\illustro\Headphones
   ```
   For OneDrive-backed Documents, use:
   ```text
   %USERPROFILE%\OneDrive\Documents\Rainmeter\Skins\illustro\Headphones
   ```
3. Open the `Headphones` config from Rainmeter's Manage window.

### Configure the repository path

The checked-in skin defaults to this poller location:

```text
D:/Python/Headphones
```

If you cloned the repository elsewhere, edit these two variables near the top of `Headphones.ini`:

```ini
BatteryPercentUrl=file:///D:/Python/Headphones/data/battery_percent.txt
BatteryStatusUrl=file:///D:/Python/Headphones/data/battery_status.txt
```

Use a forward-slash path and URL-encode spaces if the clone path contains spaces. For example:

```ini
BatteryPercentUrl=file:///C:/Users/Example/Documents/corsair-headphones-rainmeter/data/battery_percent.txt
```

Alternatively, keep the repository at `D:\Python\Headphones` and avoid path changes.

## 6. Updating

Pull repository changes:

```powershell
git pull
```

Refresh the Rainmeter skin after changing `Headphones.ini`:

```powershell
& "$env:ProgramFiles\Rainmeter\Rainmeter.exe" '!ActivateConfig' 'illustro\Headphones' 'Headphones.ini'
& "$env:ProgramFiles\Rainmeter\Rainmeter.exe" '!Refresh' 'illustro\Headphones' 'Headphones.ini'
```

After updating HeadsetControl manually, replace `bin\headsetcontrol-windows-x86_64.exe` and restart the poller.

## Troubleshooting

### The headset is detected as unavailable

- Confirm iCUE can see the headset.
- Turn the headset on and ensure the wireless dongle is connected.
- Run `headsetcontrol-windows-x86_64.exe -b -o json` directly and inspect `battery.status`.
- Disconnecting iCUE is not required; iCUE and HeadsetControl can use the dongle together.

### Rainmeter shows stale or incorrect data

- Confirm `data\battery_percent.txt` contains `0` to `100` or the expected value.
- Confirm `data\battery_status.txt` contains `Charging`, `N/A`, or a percentage.
- Confirm the `file:///` URLs in `Headphones.ini` match the repository location.
- Refresh the Rainmeter skin.

### Multiple pollers are running

Stop existing poller processes using the stop command above, then launch `Start-HeadsetBattery.vbs` once.

## Project layout

```text
Get-HeadsetBattery.ps1  - 2-second polling loop
Start-HeadsetBattery.vbs - hidden Windows launcher
Install-Startup.ps1       - creates the per-user Startup shortcut
Uninstall-Startup.ps1     - removes the per-user Startup shortcut
Setup.ps1                 - downloads HeadsetControl and installs Startup
bin\                     - HeadsetControl executable
data\                    - generated runtime files; excluded from Git
Rainmeter\               - copy of the Rainmeter skin
```

## Credits

- Battery access: [HeadsetControl](https://github.com/Sapd/HeadsetControl), GPL-3.0
- Dashboard: [Rainmeter](https://www.rainmeter.net/)
