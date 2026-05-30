#Requires -Version 5.1
# TranslucentTaskbar - clears the Windows taskbar background using the same
# Win32 composition API that TranslucentTB uses. No admin, no MS Store.

Add-Type @"
using System;
using System.Runtime.InteropServices;

public static class TB {
    [StructLayout(LayoutKind.Sequential)]
    public struct AccentPolicy {
        public int AccentState;
        public int AccentFlags;
        public int GradientColor;
        public int AnimationId;
    }

    [StructLayout(LayoutKind.Sequential)]
    public struct WindowCompositionAttributeData {
        public int Attribute;
        public IntPtr Data;
        public int SizeOfData;
    }

    [DllImport("user32.dll")]
    public static extern int SetWindowCompositionAttribute(IntPtr hwnd, ref WindowCompositionAttributeData data);

    [DllImport("user32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    public static extern IntPtr FindWindow(string lpClassName, string lpWindowName);

    [DllImport("user32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    public static extern IntPtr FindWindowEx(IntPtr parent, IntPtr childAfter, string className, string windowName);
}
"@

# AccentState values:
#   0 = disabled (default)            1 = solid gradient (no blur, with color)
#   2 = transparent gradient (clear)  3 = blur behind
#   4 = acrylic blur                  5 = invalid / hide
$ACCENT_STATE_CLEAR = 2
$WCA_ACCENT_POLICY  = 19
# GradientColor is AABBGGRR; alpha 0x00 = fully transparent
$COLOR = 0x00000000

function Apply-Accent {
    param([IntPtr]$Hwnd)
    if ($Hwnd -eq [IntPtr]::Zero) { return }

    $accent = New-Object TB+AccentPolicy
    $accent.AccentState   = $ACCENT_STATE_CLEAR
    $accent.AccentFlags   = 2
    $accent.GradientColor = $COLOR
    $accent.AnimationId   = 0

    $size = [System.Runtime.InteropServices.Marshal]::SizeOf($accent)
    $ptr  = [System.Runtime.InteropServices.Marshal]::AllocHGlobal($size)
    try {
        [System.Runtime.InteropServices.Marshal]::StructureToPtr($accent, $ptr, $false)

        $data = New-Object TB+WindowCompositionAttributeData
        $data.Attribute  = $WCA_ACCENT_POLICY
        $data.SizeOfData = $size
        $data.Data       = $ptr

        [void][TB]::SetWindowCompositionAttribute($Hwnd, [ref]$data)
    } finally {
        [System.Runtime.InteropServices.Marshal]::FreeHGlobal($ptr)
    }
}

function Apply-All {
    # Primary taskbar
    $primary = [TB]::FindWindow("Shell_TrayWnd", $null)
    Apply-Accent -Hwnd $primary

    # Secondary taskbars on additional monitors
    $h = [IntPtr]::Zero
    while ($true) {
        $h = [TB]::FindWindowEx([IntPtr]::Zero, $h, "Shell_SecondaryTrayWnd", $null)
        if ($h -eq [IntPtr]::Zero) { break }
        Apply-Accent -Hwnd $h
    }
}

# Explorer reapplies its own background on focus/theme/start-menu events, so we
# refresh on a short interval. ~500ms is the sweet spot TranslucentTB uses.
while ($true) {
    try { Apply-All } catch { }
    Start-Sleep -Milliseconds 500
}
