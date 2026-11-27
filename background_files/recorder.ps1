# Hidden screen-recording engine. Launched by start_recording.vbs.
# Records the desktop with no visible window and stops cleanly when
# stop_recording.vbs signals the shared "stop" event, so the .mp4 is
# always finalised (valid moov atom) instead of being force-killed.
$ErrorActionPreference = 'SilentlyContinue'

$base   = $PSScriptRoot

# Prefer the bundled ffmpeg (so the USB works on PCs with nothing installed);
# otherwise fall back to an ffmpeg on PATH (e.g. installed via winget).
$ffmpeg = Join-Path $base 'bin\ffmpeg.exe'
if (-not (Test-Path $ffmpeg)) {
    $onPath = Get-Command ffmpeg -ErrorAction SilentlyContinue
    if ($onPath) { $ffmpeg = $onPath.Source } else { exit }
}

$recDir = Join-Path (Split-Path $base -Parent) 'recordings'
if (-not (Test-Path $recDir)) { New-Item -ItemType Directory -Path $recDir | Out-Null }

$stamp = Get-Date -Format 'yyyy-MM-dd_HH-mm-ss'
$out   = Join-Path $recDir "record_$stamp.mp4"

# Shared stop signal (set by stop_recording.vbs). Same user session => Local\.
$created = $false
$stop = New-Object System.Threading.EventWaitHandle(
    $false,
    [System.Threading.EventResetMode]::ManualReset,
    'Local\UsbScreenRecStop',
    [ref]$created)
$stop.Reset() | Out-Null

# Global key-state reader so we can detect Esc without any window or focus.
Add-Type @'
using System;
using System.Runtime.InteropServices;
public static class Kbd {
    [DllImport("user32.dll")] public static extern short GetAsyncKeyState(int vKey);
}
'@
$VK_CONTROL   = 0x11
$VK_ESCAPE    = 0x1B
$comboWasDown = $false

# Launch ffmpeg with a redirected stdin and no window at all.
$psi = New-Object System.Diagnostics.ProcessStartInfo
$psi.FileName               = $ffmpeg
$psi.Arguments              = '-y -f gdigrab -framerate 30 -draw_mouse 1 -i desktop -vf scale=ceil(iw/2)*2:ceil(ih/2)*2,format=yuv420p -movflags +faststart "' + $out + '"'
$psi.UseShellExecute        = $false
$psi.RedirectStandardInput  = $true
$psi.CreateNoWindow         = $true
$proc = [System.Diagnostics.Process]::Start($psi)

# Record until stopped (Ctrl+Esc, or stop_recording.vbs signals),
# or until ffmpeg exits on its own.
while (-not $proc.HasExited) {
    $stopNow = $false

    # Backup trigger: stop_recording.vbs still works.
    if ($stop.WaitOne(0)) { $stopNow = $true }

    # Primary trigger: Ctrl and Esc held together.
    $ctrlDown  = ([Kbd]::GetAsyncKeyState($VK_CONTROL) -band 0x8000) -ne 0
    $escDown   = ([Kbd]::GetAsyncKeyState($VK_ESCAPE)  -band 0x8000) -ne 0
    $comboDown = $ctrlDown -and $escDown
    if ($comboDown -and -not $comboWasDown) { $stopNow = $true }
    $comboWasDown = $comboDown

    if ($stopNow) {
        # Same as pressing "q" in the ffmpeg window: graceful finalise.
        try { $proc.StandardInput.Write('q'); $proc.StandardInput.Flush() } catch {}
        break
    }

    Start-Sleep -Milliseconds 40
}

# Give ffmpeg time to write the trailer; only force-kill as a last resort.
if (-not $proc.WaitForExit(10000)) { try { $proc.Kill() } catch {} }
$stop.Reset() | Out-Null
