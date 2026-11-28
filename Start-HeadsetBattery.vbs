Set shell = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
projectDirectory = fso.GetParentFolderName(WScript.ScriptFullName)
powerShell = shell.ExpandEnvironmentStrings("%SystemRoot%") & "\System32\WindowsPowerShell\v1.0\powershell.exe"
poller = projectDirectory & "\Get-HeadsetBattery.ps1"
shell.CurrentDirectory = projectDirectory
shell.Run """" & powerShell & """ -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File """ & poller & """", 0, False
