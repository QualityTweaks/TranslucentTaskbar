#Requires -Version 5.1
# Adds a shortcut to Start-Translucent.vbs in the user's Startup folder so
# the taskbar becomes translucent every time you log in.
# Run Uninstall-Startup.ps1 to remove it.

$here    = Split-Path -Parent $MyInvocation.MyCommand.Path
$target  = Join-Path $here 'Start-Translucent.vbs'
$startup = [Environment]::GetFolderPath('Startup')
$lnk     = Join-Path $startup 'TranslucentTaskbar.lnk'

$sh = New-Object -ComObject WScript.Shell
$s  = $sh.CreateShortcut($lnk)
$s.TargetPath       = $target
$s.WorkingDirectory = $here
$s.WindowStyle      = 7   # minimized
$s.Description      = 'TranslucentTaskbar - clear taskbar on login'
$s.Save()

Write-Host "Installed: $lnk"
Write-Host "Will run on next login. To start now: double-click Start-Translucent.vbs"
