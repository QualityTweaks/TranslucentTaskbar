#Requires -Version 5.1
# Restore the default taskbar background. Run this if you want to undo
# TranslucentTaskbar. Also stops the running loop if found.

# Kill the running loop (if any)
Get-CimInstance Win32_Process -Filter "Name = 'powershell.exe' OR Name = 'pwsh.exe'" |
    Where-Object { $_.CommandLine -match 'TranslucentTaskbar\.ps1' } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }

Add-Type @"
using System;
using System.Runtime.InteropServices;

public static class TBR {
    [StructLayout(LayoutKind.Sequential)]
    public struct AccentPolicy {
        public int AccentState;
        public int AccentFlags;
        public int GradientColor;
        public int AnimationId;
    }
    [StructLayout(LayoutKind.Sequential)]
    public struct WCAD {
        public int Attribute;
        public IntPtr Data;
        public int SizeOfData;
    }
    [DllImport("user32.dll")]
    public static extern int SetWindowCompositionAttribute(IntPtr hwnd, ref WCAD data);
    [DllImport("user32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    public static extern IntPtr FindWindow(string lpClassName, string lpWindowName);
    [DllImport("user32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    public static extern IntPtr FindWindowEx(IntPtr parent, IntPtr childAfter, string className, string windowName);
}
"@

function Reset-Accent {
    param([IntPtr]$Hwnd)
    if ($Hwnd -eq [IntPtr]::Zero) { return }
    $a = New-Object TBR+AccentPolicy
    $a.AccentState = 0   # disabled = restore default
    $size = [Runtime.InteropServices.Marshal]::SizeOf($a)
    $ptr  = [Runtime.InteropServices.Marshal]::AllocHGlobal($size)
    try {
        [Runtime.InteropServices.Marshal]::StructureToPtr($a, $ptr, $false)
        $d = New-Object TBR+WCAD
        $d.Attribute = 19; $d.SizeOfData = $size; $d.Data = $ptr
        [void][TBR]::SetWindowCompositionAttribute($Hwnd, [ref]$d)
    } finally { [Runtime.InteropServices.Marshal]::FreeHGlobal($ptr) }
}

Reset-Accent ([TBR]::FindWindow("Shell_TrayWnd", $null))
$h = [IntPtr]::Zero
while ($true) {
    $h = [TBR]::FindWindowEx([IntPtr]::Zero, $h, "Shell_SecondaryTrayWnd", $null)
    if ($h -eq [IntPtr]::Zero) { break }
    Reset-Accent $h
}

# Nudge Explorer to repaint the taskbar
Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue
Start-Sleep -Milliseconds 500
if (-not (Get-Process explorer -ErrorAction SilentlyContinue)) { Start-Process explorer }
Write-Host "Taskbar restored."
