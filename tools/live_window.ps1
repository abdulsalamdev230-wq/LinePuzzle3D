param(
    [Parameter(Mandatory = $true)][string]$Action,
    [int]$X = 0,
    [int]$Y = 0,
    [int]$X2 = 0,
    [int]$Y2 = 0,
    [string]$Out = "",
    [string]$Title = "Line Puzzle 3D"
)

Add-Type -AssemblyName System.Drawing
Add-Type @'
using System;
using System.Runtime.InteropServices;
public class LiveWin {
    [StructLayout(LayoutKind.Sequential)] public struct RECT { public int Left, Top, Right, Bottom; }
    [StructLayout(LayoutKind.Sequential)] public struct POINT { public int X, Y; }
    [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr h, out RECT r);
    [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr h, ref POINT p);
    [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
    [DllImport("user32.dll")] public static extern bool SetProcessDpiAwarenessContext(IntPtr ctx);
    [DllImport("user32.dll")] public static extern bool SetWindowPos(IntPtr h, IntPtr after, int x, int y, int cx, int cy, uint flags);
    [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int cmd);
    [DllImport("user32.dll")] public static extern bool BringWindowToTop(IntPtr h);
    [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
    [DllImport("user32.dll")] public static extern void mouse_event(uint flags, uint dx, uint dy, uint data, UIntPtr extra);
    [DllImport("user32.dll")] public static extern IntPtr WindowFromPoint(POINT p);
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern void SwitchToThisWindow(IntPtr h, bool altTab);
    public delegate bool EnumWindowsProc(IntPtr hWnd, IntPtr lParam);
    [DllImport("user32.dll")] public static extern bool EnumWindows(EnumWindowsProc cb, IntPtr lp);
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr h, out uint pid);
    [DllImport("user32.dll")] public static extern bool IsWindowVisible(IntPtr h);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern int GetWindowText(IntPtr h, System.Text.StringBuilder sb, int max);
}
'@

[void][LiveWin]::SetProcessDpiAwarenessContext([IntPtr](-4))

# Discover the game window by enumerating top-level windows owned by Godot processes.
# MainWindowTitle is unreliable for Godot windows, so match by owning PID and title.
$global:livePids = [System.Collections.Generic.List[int]]::new()
Get-Process | Where-Object { $_.ProcessName -like "Godot*" } | ForEach-Object { $global:livePids.Add($_.Id) }
$global:liveTitle = $Title
$global:liveFound = [IntPtr]::Zero
$global:liveTitleText = ""
$cb = [LiveWin+EnumWindowsProc]{
    param($wh, $lp)
    if (-not [LiveWin]::IsWindowVisible($wh)) { return $true }
    $owner = [uint32]0
    [void][LiveWin]::GetWindowThreadProcessId($wh, [ref]$owner)
    if (-not $global:livePids.Contains([int]$owner)) { return $true }
    $sb = New-Object System.Text.StringBuilder 512
    [void][LiveWin]::GetWindowText($wh, $sb, 512)
    $text = $sb.ToString()
    if ($text -notlike "*$global:liveTitle*") { return $true }
    $r0 = New-Object LiveWin+RECT
    if (-not [LiveWin]::GetClientRect($wh, [ref]$r0)) { return $true }
    if (($r0.Right - $r0.Left) -lt 100 -or ($r0.Bottom - $r0.Top) -lt 100) { return $true }
    $global:liveFound = $wh
    $global:liveTitleText = $text
    return $false
}
[void][LiveWin]::EnumWindows($cb, [IntPtr]::Zero)
$h = $global:liveFound
if ($h -eq [IntPtr]::Zero) {
    Write-Output ("NO WINDOW (godot pids: " + ($global:livePids -join ",") + ")")
    exit 2
}

$rc = New-Object LiveWin+RECT
[void][LiveWin]::GetClientRect($h, [ref]$rc)
$cw = $rc.Right - $rc.Left
$ch = $rc.Bottom - $rc.Top
$origin = New-Object LiveWin+POINT
[void][LiveWin]::ClientToScreen($h, [ref]$origin)

function Move-To([int]$cx, [int]$cy) {
    [void][LiveWin]::SetCursorPos($origin.X + $cx, $origin.Y + $cy)
}

# True when the window under a screen point belongs to one of the game processes.
function Test-GameAt([int]$sx, [int]$sy) {
    $pt = New-Object LiveWin+POINT
    $pt.X = $sx
    $pt.Y = $sy
    $under = [LiveWin]::WindowFromPoint($pt)
    if ($under -eq [IntPtr]::Zero) { return $false }
    $owner = [uint32]0
    [void][LiveWin]::GetWindowThreadProcessId($under, [ref]$owner)
    return $global:livePids.Contains([int]$owner)
}

# Raise the game window and confirm it is really the window under the given client point.
# Without this guard a click can land on whatever unrelated app happens to be on top.
function Assert-GameOnTop([int]$cx, [int]$cy) {
    $sx = $origin.X + $cx
    $sy = $origin.Y + $cy
    for ($try = 0; $try -lt 4; $try++) {
        [void][LiveWin]::ShowWindow($h, 9)
        [void][LiveWin]::SetWindowPos($h, [IntPtr](-1), 0, 0, 0, 0, 0x0001 -bor 0x0002 -bor 0x0040)
        [void][LiveWin]::BringWindowToTop($h)
        [LiveWin]::SwitchToThisWindow($h, $true)
        [void][LiveWin]::SetForegroundWindow($h)
        Start-Sleep -Milliseconds 300
        if (Test-GameAt $sx $sy) { return $true }
    }
    return $false
}

switch ($Action) {
    "info" {
        Write-Output ("title=" + $global:liveTitleText + " client=" + $cw + "x" + $ch + " origin=" + $origin.X + "," + $origin.Y)
    }
    "shot" {
        if (-not $Out) { $Out = "tests/artifacts/live_window.png" }
        if (-not (Assert-GameOnTop ([int]($cw / 2)) ([int]($ch / 2)))) {
            Write-Output "COVERED: game window is behind another window, refusing to capture"
            exit 3
        }
        $bmp = New-Object System.Drawing.Bitmap $cw, $ch
        $g = [System.Drawing.Graphics]::FromImage($bmp)
        $g.CopyFromScreen($origin.X, $origin.Y, 0, 0, $bmp.Size)
        $bmp.Save((Join-Path (Get-Location) $Out))
        Write-Output ("saved " + $Out + " " + $cw + "x" + $ch)
    }
    "click" {
        if (-not (Assert-GameOnTop $X $Y)) {
            Write-Output ("COVERED at " + $X + "," + $Y + ": refusing to click another window")
            exit 3
        }
        Move-To $X $Y
        Start-Sleep -Milliseconds 120
        [LiveWin]::mouse_event(0x0002, 0, 0, 0, [UIntPtr]::Zero)
        Start-Sleep -Milliseconds 90
        [LiveWin]::mouse_event(0x0004, 0, 0, 0, [UIntPtr]::Zero)
        Write-Output ("clicked " + $X + "," + $Y)
    }
    "drag" {
        if (-not (Assert-GameOnTop $X $Y)) {
            Write-Output ("COVERED at " + $X + "," + $Y + ": refusing to drag another window")
            exit 3
        }
        Move-To $X $Y
        Start-Sleep -Milliseconds 100
        [LiveWin]::mouse_event(0x0002, 0, 0, 0, [UIntPtr]::Zero)
        $steps = 24
        for ($i = 1; $i -le $steps; $i++) {
            $cx = [int]($X + ($X2 - $X) * $i / $steps)
            $cy = [int]($Y + ($Y2 - $Y) * $i / $steps)
            Move-To $cx $cy
            Start-Sleep -Milliseconds 22
        }
        Start-Sleep -Milliseconds 80
        [LiveWin]::mouse_event(0x0004, 0, 0, 0, [UIntPtr]::Zero)
        Write-Output ("dragged " + $X + "," + $Y + " -> " + $X2 + "," + $Y2)
    }
    "press" {
        if (-not (Assert-GameOnTop $X $Y)) {
            Write-Output ("COVERED at " + $X + "," + $Y + ": refusing to press another window")
            exit 3
        }
        Move-To $X $Y
        Start-Sleep -Milliseconds 100
        [LiveWin]::mouse_event(0x0002, 0, 0, 0, [UIntPtr]::Zero)
        Start-Sleep -Milliseconds 400
        [LiveWin]::mouse_event(0x0004, 0, 0, 0, [UIntPtr]::Zero)
        Write-Output ("pressed " + $X + "," + $Y)
    }
    default { Write-Output "unknown action"; exit 2 }
}
