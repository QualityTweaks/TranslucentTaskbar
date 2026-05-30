#Requires -Version 5.1
$lnk = Join-Path ([Environment]::GetFolderPath('Startup')) 'TranslucentTaskbar.lnk'
if (Test-Path $lnk) {
    Remove-Item $lnk -Force
    Write-Host "Removed: $lnk"
} else {
    Write-Host "Not installed (no shortcut at $lnk)"
}
