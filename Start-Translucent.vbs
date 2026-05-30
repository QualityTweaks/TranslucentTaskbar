' Launches TranslucentTaskbar.ps1 hidden (no console window).
' Double-click this file to start; use Stop-Translucent.vbs to stop.
Dim sh, scriptDir
Set sh = CreateObject("WScript.Shell")
scriptDir = CreateObject("Scripting.FileSystemObject").GetParentFolderName(WScript.ScriptFullName)
sh.Run "powershell.exe -WindowStyle Hidden -ExecutionPolicy Bypass -NoProfile -File """ & scriptDir & "\TranslucentTaskbar.ps1""", 0, False
