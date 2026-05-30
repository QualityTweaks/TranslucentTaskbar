' Stops the TranslucentTaskbar loop and restores the default taskbar.
Dim sh, scriptDir
Set sh = CreateObject("WScript.Shell")
scriptDir = CreateObject("Scripting.FileSystemObject").GetParentFolderName(WScript.ScriptFullName)
sh.Run "powershell.exe -WindowStyle Hidden -ExecutionPolicy Bypass -NoProfile -File """ & scriptDir & "\RevertTaskbar.ps1""", 0, True
